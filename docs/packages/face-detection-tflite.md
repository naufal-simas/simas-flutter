# face_detection_tflite v6.10.1 Usage Guide

Face detection and facial landmark library based on Google MediaPipe & LiteRT/TensorFlow Lite, running fully offline. Used for live KYC face verification.

> **Implementation reference file:**
> - `lib/features/kyc/presentation/pages/kyc_face_page.dart`

## 1. Detector Initialization & Lifecycle
```dart
FaceDetector? _faceDetector;

Future<void> _initFaceDetector() async {
  try {
    _faceDetector = await FaceDetector.create(
      model: FaceDetectionModel.frontCamera, // Optimized for the selfie/front camera
      minFaceSize: 0.3,                      // Minimum face fraction of the frame
    );
  } catch (e) {
    debugPrint('FaceDetector init error: $e');
  }
}

@override
void dispose() {
  _faceDetector?.dispose(); // REQUIRED: Free the native model resources
  super.dispose();
}
```

## 2. Image Analysis Configuration in Camerawesome
Limit the FPS so model processing doesn't overload the UI thread:
```dart
CameraAwesomeBuilder.awesome(
  sensorConfig: SensorConfig.single(
    sensor: Sensor.position(SensorPosition.front),
    aspectRatio: CameraAspectRatios.ratio_1_1,
  ),
  imageAnalysisConfig: AnalysisConfig(
    androidOptions: const AndroidAnalysisOptions.nv21(width: 640),
    cupertinoOptions: CupertinoAnalysisOptions.bgra8888(),
    autoStart: true,
    maxFramesPerSecond: 10, // 10 FPS is enough for KYC and saves CPU
  ),
  onImageForAnalysis: (image) => _analyzeImage(image),
  ...
)
```

## 3. `AnalysisImage` Stream Conversion & Face Detection
Use Camerawesome's built-in `.when()` extension to convert frames to `JpegImage` universally:
```dart
Future<void> _analyzeImage(AnalysisImage analysisImage) async {
  if (_faceDetector == null) return;
  JpegImage? jpegImage;

  try {
    await analysisImage.when(
      nv21: (nv) async => jpegImage = await nv.toJpeg(),
      bgra8888: (bgra) async => jpegImage = await bgra.toJpeg(),
      yuv420: (yuv) async => jpegImage = await yuv.toJpeg(),
      jpeg: (jpeg) => jpegImage = jpeg,
    );

    if (jpegImage == null) return;

    final faces = await _faceDetector!.detectFacesFromBytes(
      jpegImage!.bytes,
      mode: FaceDetectionMode.full, // Full mode for mesh, contours, head pose, and liveness
    );

    if (!mounted) return;
    setState(() {
      _faces = faces;
      _lastAnalysisImage = analysisImage;
    });
  } catch (e) {
    debugPrint('Face detection error: $e');
  }
}
```

## 4. Sensor-to-Preview Coordinate Transformation
Smartphone front cameras have a 90° sensor rotation and mirroring.
1. **Basic conversion via `AnalysisPreview`**:
   ```dart
   final topLeft = preview.convertFromImage(Offset(box.topLeft.x, box.topLeft.y), analysisImage);
   final bottomRight = preview.convertFromImage(Offset(box.bottomRight.x, box.bottomRight.y), analysisImage);
   final rawFaceRect = Rect.fromLTRB(topLeft.dx, topLeft.dy, bottomRight.dx, bottomRight.dy);
   ```
2. **90° CCW Rotation Correction + Horizontal Flip (Required for the Front Camera)**:
   ```dart
   Rect _rotate90CCWThenFlipHRect(Rect faceRect, Rect previewRect, double leftPadding) {
     return Rect.fromLTRB(
       previewRect.center.dx - (faceRect.bottomRight.dy - previewRect.center.dy) + leftPadding,
       previewRect.center.dy - (faceRect.bottomRight.dx - previewRect.center.dx),
       previewRect.center.dx - (faceRect.topLeft.dy - previewRect.center.dy) + leftPadding,
       previewRect.center.dy - (faceRect.topLeft.dx - previewRect.center.dx),
     );
   }

   Point _rotate90CCWThenFlipHPoint(Point point, Offset pivot, double? leftPadding) {
     return Point(
       pivot.dx - (point.y - pivot.dy) + (leftPadding ?? 0),
       pivot.dy - (point.x - pivot.dx),
       point.z,
     );
   }
   ```

## 5. KYC Face Criteria & Validation (`kyc_face_page.dart`)
- **Exactly 1 Face**: `faces.length == 1` (reject if 0 or > 1).
- **Face Inside the Cutout Frame**:
  All 4 corners of `faceRect` (topLeft, topRight, bottomLeft, bottomRight) and the face contour points (`face.getContour(FaceContourType.face)`) must lie within the circle/oval bounds (`cutoutBounds.contains(...)`).
- **Head Euler Angles (Head Facing Straight Ahead)**:
  - `face.headEulerAngleX`: Up-down tilt (pitch).
  - `face.headEulerAngleY`: Turning left-right (yaw).
  - `face.headEulerAngleZ`: In-plane tilt (roll).
- **Liveness & Expression Detection**:
  - `face.smilingProbability`: Smile probability (0.0 - 1.0).
  - `face.leftEyeOpenProbability` & `face.rightEyeOpenProbability`: Open-eye/blink detection.
  - `face.mesh`: 468-point 3D mesh (example depth Z validation: `face.mesh?[1].z`).
