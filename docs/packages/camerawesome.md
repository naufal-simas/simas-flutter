# camerawesome v2.5.0 Usage Guide

Flutter camera plugin used for KTP scanning and KYC face verification. This project uses `CameraAwesomeBuilder.awesome` with custom builder slots.

> **Implementation reference files:**
> - `lib/features/kyc/presentation/pages/scan_ktp_page.dart` (Scan KTP + Auto-Crop)
> - `lib/features/kyc/presentation/pages/kyc_face_page.dart` (Face Detection Real-time)

## Setup & Permissions
- **Android (`android/app/src/main/AndroidManifest.xml`)**:
  ```xml
  <uses-permission android:name="android.permission.CAMERA" />
  <uses-feature android:name="android.hardware.camera" android:required="true" />
  ```
- **iOS (`ios/Runner/Info.plist`)**:
  ```xml
  <key>NSCameraUsageDescription</key>
  <string>This app requires camera access to capture images and perform face detection.</string>
  ```

## 1. Re-active Permission & Clean Re-initialization Pattern
The camera needs a reactive permission listener and a retry mechanism in case permission was denied:
```dart
StreamSubscription<bool>? _permissionSubscription;
bool _cameraPermissionDenied = false;
int _cameraBuilderVersion = 0;

@override
void initState() {
  super.initState();
  // Listen for camera permission changes
  _permissionSubscription = CamerawesomePlugin.listenPermissionResult()?.listen((granted) {
    if (!mounted) return;
    setState(() => _cameraPermissionDenied = !granted);
  });
}

// Request again when the user taps the retry button
Future<void> _requestCameraPermissionAgain() async {
  await CamerawesomePlugin.stop();
  if (!mounted) return;
  setState(() {
    _cameraPermissionDenied = false;
    _cameraBuilderVersion++; // Increment version to trigger a clean rebuild
  });
}

@override
void dispose() {
  _permissionSubscription?.cancel();
  super.dispose();
}
```

Wrap `CameraAwesomeBuilder` in a `KeyedSubtree`:
```dart
KeyedSubtree(
  key: ValueKey(_cameraBuilderVersion),
  child: CameraAwesomeBuilder.awesome( ... ),
)
```

## 2. Standard `CameraAwesomeBuilder.awesome` Configuration
Use builder slots to customize the UI without building camera controls from scratch:

```dart
CameraAwesomeBuilder.awesome(
  sensorConfig: SensorConfig.single(
    sensor: Sensor.position(SensorPosition.back), // or SensorPosition.front
    aspectRatio: CameraAspectRatios.ratio_4_3,     // or ratio_1_1
  ),
  previewFit: CameraPreviewFit.contain,
  previewAlignment: Alignment.topCenter,
  onPreviewScaleBuilder: (state) => OnPreviewScale(onScale: (scale) => 1.0), // Lock 1.0x scale
  topActionsBuilder: (state) => AwesomeTopActions(
    state: state,
    children: [BackButton(color: Colors.white)],
  ),
  middleContentBuilder: (state) => const SizedBox.shrink(),
  bottomActionsBuilder: (state) => Padding(
    padding: const EdgeInsets.only(bottom: 50, left: 32, right: 32),
    child: Column(
      children: [
        AwesomeCaptureButton(state: state),
      ],
    ),
  ),
  previewDecoratorBuilder: (state, preview) {
    // preview is an AnalysisPreview (provides nativePreviewSize, scale, convertFromImage)
    return CustomPaint(painter: ...);
  },
  saveConfig: SaveConfig.photo(
    pathBuilder: (sensors) async {
      final appSupportDir = await getApplicationSupportDirectory();
      final targetDir = await Directory('${appSupportDir.path}/simas').create(recursive: true);
      return SingleCaptureRequest(
        '${targetDir.path}/simas_ktp_${DateTime.now().microsecondsSinceEpoch}.jpg',
        sensors.first,
      );
    },
  ),
  onMediaCaptureEvent: (capture) {
    if (capture.status == MediaCaptureStatus.success && capture.isPicture) {
      capture.captureRequest.when(
        single: (request) {
          final path = request.file?.path;
          if (path != null) {
            // Process the photo (e.g. crop the KTP)
          }
        },
        multiple: (_) {},
      );
    }
  },
)
```

## 3. KTP Auto-Cropping Pattern (`scan_ktp_page.dart`)
1. **Crop region calculation in `CustomPainter` (`previewDecoratorBuilder`)**:
   Compute `cameraRect` from `preview.nativePreviewSize * preview.scale` and the alignment. Compute the KTP ratio (`1.586`), then normalize the crop coordinates (0.0 - 1.0) relative to `cameraRect`:
   ```dart
   final frameWidth = math.min(cameraRect.width * 0.9, cameraRect.height * 1.586 * 0.9);
   final frameHeight = frameWidth / 1.586;
   final frameRect = Rect.fromCenter(center: cameraRect.center, width: frameWidth, height: frameHeight);

   // Normalize the crop region (0.0 - 1.0)
   final normalizedCropRegion = Rect.fromLTRB(
     (frameRect.left - cameraRect.left) / cameraRect.width,
     (frameRect.top - cameraRect.top) / cameraRect.height,
     (frameRect.right - cameraRect.left) / cameraRect.width,
     (frameRect.bottom - cameraRect.top) / cameraRect.height,
   );
   ```
2. **Executing the crop with the `image` package**:
   ```dart
   final file = File(path);
   final decoded = img.decodeImage(await file.readAsBytes());
   if (decoded == null) return;

   // REQUIRED: Normalize EXIF rotation from the camera sensor
   final source = img.bakeOrientation(decoded);

   // Handle orientation differences between the screen preview and the sensor
   final previewIsLandscape = previewSize.width > previewSize.height;
   final sourceIsLandscape = source.width > source.height;
   final axesAreRotated = previewIsLandscape != sourceIsLandscape;

   final sourceCropRegion = axesAreRotated
       ? Rect.fromLTRB(cropRegion.top, 1 - cropRegion.right, cropRegion.bottom, 1 - cropRegion.left)
       : cropRegion;
   final cropAspectRatio = axesAreRotated ? 1 / 1.586 : 1.586;

   // Compute pixel bounds with safe clamping
   final requestedWidth = sourceCropRegion.width * source.width;
   final maxWidthForAspect = source.height * cropAspectRatio;
   final cropWidth = math.min(math.min(requestedWidth, maxWidthForAspect), source.width.toDouble());
   final cropHeight = math.min(cropWidth / cropAspectRatio, source.height.toDouble());

   final left = (sourceCropRegion.center.dx * source.width - cropWidth / 2).clamp(0.0, source.width - cropWidth).round();
   final top = (sourceCropRegion.center.dy * source.height - cropHeight / 2).clamp(0.0, source.height - cropHeight).round();

   var cropped = img.copyCrop(
     source,
     x: left,
     y: top,
     width: cropWidth.round().clamp(1, source.width - left),
     height: cropHeight.round().clamp(1, source.height - top),
   );

   if (axesAreRotated) {
     cropped = img.copyRotate(cropped, angle: previewIsLandscape ? 90 : -90);
   }

   final encoded = Uint8List.fromList(img.encodeJpg(cropped, quality: 100));
   await permanentFile.writeAsBytes(encoded);
   await file.delete(); // Delete the temporary file that hasn't been cropped
   ```
