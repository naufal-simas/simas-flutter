import 'dart:async';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:face_detection_tflite/face_detection_tflite.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/widgets/custom_app_bar.dart';
import 'package:simas_mobile/features/kyc/presentation/widgets/ring_ornament.dart';

class KycFacePage extends ConsumerStatefulWidget {
  const KycFacePage({super.key, this.ornament});

  /// Konfigurasi ornamen ring di sekeliling cutout wajah.
  ///
  /// Nanti bisa dipakai untuk membimbing user menengok ke arah tertentu,
  /// mis. dengan [RingOrnamentConfig.highlight] pada sisi atas.
  final RingOrnamentConfig? ornament;

  @override
  ConsumerState<KycFacePage> createState() => _KycFacePageState();
}

class _KycFacePageState extends ConsumerState<KycFacePage> {
  final Alignment _previewAlignment = Alignment.topCenter;

  StreamSubscription<bool>? _permissionSubscription;
  bool _cameraPermissionDenied = false;
  int _cameraBuilderVersion = 0;

  FaceDetector? _faceDetector;
  List<Face> _faces = [];
  AnalysisImage? _lastAnalysisImage;

  /// Ornamen di sekeliling cutout.
  ///
  /// Diambil dari argumen [KycFacePage.ornament], dan nanti bisa disorot per
  /// arah (panduan liveness) lewat [RingOrnamentConfig.highlight].
  RingOrnamentConfig get _ornamentConfig =>
      widget.ornament ?? const RingOrnamentConfig();

  @override
  void initState() {
    super.initState();
    _permissionSubscription = CamerawesomePlugin.listenPermissionResult()
        ?.listen((granted) {
          if (!mounted) return;
          setState(() => _cameraPermissionDenied = !granted);
        });
    _initFaceDetector();
  }

  Future<void> _initFaceDetector() async {
    try {
      _faceDetector = await FaceDetector.create(
        model: FaceDetectionModel.frontCamera,
        minFaceSize: 0.3,
      );
      debugPrint('FaceDetector initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize FaceDetector: $e');
    }
  }

  @override
  void dispose() {
    _faceDetector?.dispose();
    _permissionSubscription?.cancel();
    super.dispose();
  }

  Future<void> _requestCameraPermissionAgain() async {
    await CamerawesomePlugin.stop();
    if (!mounted) return;

    setState(() {
      _cameraPermissionDenied = false;
      _cameraBuilderVersion++;
    });
  }

  Future<void> _analyzeImage(AnalysisImage analysisImage) async {
    if (_faceDetector == null) return;

    JpegImage? jpegImage;

    try {
      await analysisImage.when(
        nv21: (nv21Image) async {
          jpegImage = await nv21Image.toJpeg();
        },
        bgra8888: (bgraImage) async {
          jpegImage = await bgraImage.toJpeg();
        },
        yuv420: (yuv420Image) async {
          jpegImage = await yuv420Image.toJpeg();
        },
        jpeg: (jpegImageParam) {
          jpegImage = jpegImageParam;
        },
      );

      if (jpegImage == null) {
        debugPrint('Failed to convert image');
        return;
      }

      final faces = await _faceDetector!.detectFacesFromBytes(
        jpegImage!.bytes,
        mode: FaceDetectionMode.full,
      );

      if (!mounted) return;

      setState(() {
        _faces = faces;
        _lastAnalysisImage = analysisImage;
      });

      if (faces.length == 1) {
        final face = faces.first;
        debugPrint('Nilai Z: ${face.mesh?[1].z}');

        // Debug: Print bounding box info
        final box = face.boundingBox;
        debugPrint(
          'BoundingBox - topLeft: (${box.topLeft.x}, ${box.topLeft.y}), '
          'bottomRight: (${box.bottomRight.x}, ${box.bottomRight.y}), '
          'width: ${box.width}, height: ${box.height}',
        );
        debugPrint(
          'Image size - width: ${jpegImage!.width}, height: ${jpegImage!.height}',
        );
      }
    } catch (e) {
      debugPrint('Face detection error: $e');
    }
  }

  /// Konversi face bounding box dari image coordinates ke preview coordinates
  Rect _convertFaceBoundingBoxToPreview(
    Face face,
    AnalysisPreview preview,
    AnalysisImage analysisImage,
  ) {
    final box = face.boundingBox;

    // Konversi 4 corners dari image pixels ke preview coordinates
    final topLeft = preview.convertFromImage(
      Offset(box.topLeft.x, box.topLeft.y),
      analysisImage,
    );
    final bottomRight = preview.convertFromImage(
      Offset(box.bottomRight.x, box.bottomRight.y),
      analysisImage,
    );

    return Rect.fromLTRB(
      topLeft.dx,
      topLeft.dy,
      bottomRight.dx,
      bottomRight.dy,
    );
  }

  Point _convertPointToPreview(
    Point point,
    AnalysisPreview preview,
    AnalysisImage analysisImage,
  ) {
    final coor = preview.convertFromImage(
      Offset(point.x, point.y),
      analysisImage,
    );

    return Point(coor.dx, coor.dy, point.z);
  }

  @override
  Widget build(BuildContext context) {
    final previewTopPadding =
        MediaQuery.paddingOf(context).top + kToolbarHeight;

    return Scaffold(
      body: Stack(
        children: [
          KeyedSubtree(
            key: ValueKey(_cameraBuilderVersion),
            child: CameraAwesomeBuilder.awesome(
              sensorConfig: SensorConfig.single(
                sensor: Sensor.position(SensorPosition.front),
                aspectRatio: CameraAspectRatios.ratio_1_1,
              ),
              topActionsBuilder: (state) {
                return const SizedBox.shrink();
              },
              middleContentBuilder: (state) {
                return const SizedBox.shrink();
              },
              bottomActionsBuilder: (state) {
                return const SizedBox.shrink();
              },
              previewPadding: EdgeInsets.only(top: previewTopPadding),
              saveConfig: SaveConfig.photo(),
              previewAlignment: _previewAlignment,
              previewFit: CameraPreviewFit.contain,
              onPreviewScaleBuilder: (state) {
                return OnPreviewScale(
                  onScale: (scale) {
                    return 1.0;
                  },
                );
              },
              imageAnalysisConfig: AnalysisConfig(
                androidOptions: const AndroidAnalysisOptions.nv21(width: 640),
                autoStart: true,
                cupertinoOptions: CupertinoAnalysisOptions.bgra8888(),
                maxFramesPerSecond: 5,
              ),
              onImageForAnalysis: (image) => _analyzeImage(image),
              previewDecoratorBuilder: (state, preview) {
                // Hitung face bounding box dalam preview coordinates
                Rect? faceRectInPreview;
                List<Point>? faceContourInPreview;

                if (_faces.length == 1 && _lastAnalysisImage != null) {
                  faceRectInPreview = _convertFaceBoundingBoxToPreview(
                    _faces.first,
                    preview,
                    _lastAnalysisImage!,
                  );

                  final List<Point>? faceContour = _faces.first.getContour(
                    FaceContourType.face,
                  );

                  if (faceContour != null) {
                    faceContourInPreview = [
                      _convertPointToPreview(
                        faceContour[0],
                        preview,
                        _lastAnalysisImage!,
                      ),
                      _convertPointToPreview(
                        faceContour[3],
                        preview,
                        _lastAnalysisImage!,
                      ),
                      _convertPointToPreview(
                        faceContour[18],
                        preview,
                        _lastAnalysisImage!,
                      ),
                      _convertPointToPreview(
                        faceContour[33],
                        preview,
                        _lastAnalysisImage!,
                      ),
                    ];
                  } else {
                    faceContourInPreview = null;
                  }
                }

                return _FaceScanOverlay(
                  preview: preview,
                  alignment: _previewAlignment,
                  topPadding: previewTopPadding - 5,
                  faces: _faces,
                  analysisImage: _lastAnalysisImage,
                  faceRectInPreview: faceRectInPreview,
                  faceContourInPreview: faceContourInPreview,
                  ornament: _ornamentConfig,
                );
              },
            ),
          ),
          if (_cameraPermissionDenied)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.5),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Izin kamera diperlukan untuk memindai KTP.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _requestCameraPermissionAgain,
                          child: const Text('Izinkan kamera'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Widget yang membuat overlay dengan circular cutout untuk face scanning
class _FaceScanOverlay extends StatelessWidget {
  final AnalysisPreview preview;
  final Alignment alignment;
  final double topPadding;
  final List<Face> faces;
  final AnalysisImage? analysisImage;
  final Rect? faceRectInPreview;
  final List<Point>? faceContourInPreview;
  final RingOrnamentConfig? ornament;

  const _FaceScanOverlay({
    required this.preview,
    required this.alignment,
    required this.topPadding,
    required this.faces,
    this.analysisImage,
    this.faceRectInPreview,
    this.faceContourInPreview,
    this.ornament,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Hitung posisi dan ukuran camera preview berdasarkan alignment
        final previewRect = _calculatePreviewRect(
          preview: preview,
          alignment: alignment,
          containerSize: constraints.biggest,
          topPadding: topPadding,
        );

        // Radius circular cutout (sesuaikan dengan ukuran wajah yang diharapkan)
        final cutoutRadius = previewRect.width * 0.37;
        final cutoutBounds = Rect.fromCircle(
          center: previewRect.center,
          radius: cutoutRadius,
        );

        // Rotasi koordinat contour wajah (oval) sebelum digambar
        List<Point>? rotatedContour;

        if (faceContourInPreview != null) {
          rotatedContour = faceContourInPreview!
              .map(
                (point) => _rotate90CCWThenFlipHPoint(
                  point,
                  previewRect.center,
                  topPadding,
                ),
              )
              .toList();
        }

        // Validasi wajah
        final isValidFaceCount = faces.length == 1;
        final face = isValidFaceCount ? faces.first : null;
        final faceInsideCircle =
            isValidFaceCount && analysisImage != null && rotatedContour != null
            ? _isFaceInsideCircle(
                _rotate90CCWThenFlipHRect(
                  faceRectInPreview!,
                  previewRect,
                  topPadding,
                ),
                rotatedContour,
                cutoutBounds,
              )
            : false;

        return Stack(
          children: [
            // Overlay dengan circular hole
            Positioned.fill(
              child: CustomPaint(
                painter: _CircleCutoutPainter(
                  cutoutCenter: previewRect.center,
                  cutoutRadius: cutoutRadius,
                  overlayColor: Colors.white,
                ),
              ),
            ),
            // Ornamen di sekitar lingkaran (arc + garis radial keluar).
            // Diletakkan setelah overlay agar tergambar di atasnya.
            if (ornament != null)
              Positioned.fill(
                child: CustomPaint(
                  painter: RingOrnamentPainter(
                    center: previewRect.center,
                    radius: cutoutRadius,
                    config: ornament!.highlight(OrnamentSide.top, color: Colors.red),
                  ),
                ),
              ),
            // Face bounding box overlay
            if (faceRectInPreview != null)
              Positioned.fill(
                child: CustomPaint(
                  painter: _FaceBoundingBoxPainter(
                    faceRect: _rotate90CCWThenFlipHRect(
                      faceRectInPreview!,
                      previewRect,
                      topPadding,
                    ),
                    isInsideCircle: faceInsideCircle,
                  ),
                ),
              ),
            Positioned(
              top: cutoutBounds.top - 80,
              left: 0,
              right: 0,
              child: Text(
                'Verifikasi Wajah Orang Tua',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Positioned(
              top: cutoutBounds.bottom + 35,
              left: 0,
              right: 0,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppColors.gray),
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Text(
                      'Sedang memproses...',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.textGray,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: cutoutBounds.bottom + 70,
              left: 0,
              right: 0,
              child: Text(
                isValidFaceCount
                    ? 'Terdeteksi 1 wajah'
                    : 'Harus terdeteksi satu wajah',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isValidFaceCount ? Colors.green : Colors.red,
                ),
              ),
            ),
            Positioned(
              top: cutoutBounds.bottom + 100,
              left: 0,
              right: 0,
              child: Text(
                faceInsideCircle
                    ? 'Wajah di dalam frame'
                    : 'Wajah diluar frame',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: faceInsideCircle ? Colors.green : Colors.red,
                ),
              ),
            ),
            Positioned(
              top: cutoutBounds.bottom + 130,
              left: 0,
              right: 0,
              child: Text(
                face != null
                    ? 'X: ${face.headEulerAngleX?.toStringAsFixed(2)} | Y: ${face.headEulerAngleY?.toStringAsFixed(2)} | Z: ${face.headEulerAngleZ?.toStringAsFixed(2)}'
                    : '-',
                textAlign: TextAlign.center,
              ),
            ),
            Positioned(
              top: cutoutBounds.bottom + 160,
              left: 0,
              right: 0,
              child: Text(
                face != null
                    ? 'Face Proximity: ${face.mesh?[1].z?.toStringAsFixed(2)}'
                    : '-',
                textAlign: TextAlign.center,
              ),
            ),
            Positioned(
              top: cutoutBounds.bottom + 190,
              left: 0,
              right: 0,
              child: Text(
                face != null
                    ? 'Smile: ${face.smilingProbability?.toStringAsFixed(2)}\nL Eye Open: ${face.leftEyeOpenProbability?.toStringAsFixed(2)} | R Eye Open: ${face.rightEyeOpenProbability?.toStringAsFixed(2)}'
                    : '-',
                textAlign: TextAlign.center,
              ),
            ),
            if (rotatedContour != null)
              Positioned.fill(
                child: CustomPaint(
                  painter: _FaceContourPainter(
                    oval: rotatedContour,
                    isInsideCircle: faceInsideCircle,
                  ),
                ),
              ), // gambar face contour
            CustomAppBar(darkIcon: theme.brightness == Brightness.light),
          ],
        );
      },
    );
  }

  /// Hitung rect camera preview berdasarkan alignment
  Rect _calculatePreviewRect({
    required AnalysisPreview preview,
    required Alignment alignment,
    required Size containerSize,
    required double topPadding,
  }) {
    if (preview.nativePreviewSize == Size.zero) {
      return Rect.zero;
    }

    final previewWidth = preview.nativePreviewSize.width * preview.scale;
    final previewHeight = preview.nativePreviewSize.height * preview.scale;
    final cameraArea = Rect.fromLTWH(
      0,
      topPadding,
      containerSize.width,
      (containerSize.height - topPadding).clamp(0.0, containerSize.height),
    );

    // Hitung scale untuk fit preview ke container dengan contain
    final scaleX = cameraArea.width / previewWidth;
    final scaleY = cameraArea.height / previewHeight;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    final scaledWidth = previewWidth * scale;
    final scaledHeight = previewHeight * scale;

    // Hitung offset berdasarkan alignment
    // alignment adalah Alignment.topCenter = Alignment(0, -1)
    // yang berarti preview harus di-top center
    final offsetX =
        cameraArea.left +
        (cameraArea.width - scaledWidth) / 2 +
        alignment.x * (cameraArea.width - scaledWidth) / 2;
    final offsetY =
        cameraArea.top +
        (cameraArea.height - scaledHeight) / 2 +
        alignment.y * (cameraArea.height - scaledHeight) / 2;

    return Rect.fromLTWH(offsetX, offsetY, scaledWidth, scaledHeight);
  }

  bool _isFaceInsideCircle(
    Rect faceRect,
    List<Point> faceContour,
    Rect circleBounds,
  ) {
    debugPrint(
      'DEBUG faceRect in preview coords: $faceRect, '
      'faceCenter: ${faceRect.center}',
    );

    // Check apakah SEMUA 4 corners wajah ada di dalam circle
    final isTopLeftInside = circleBounds.contains(faceRect.topLeft);
    final isTopRightInside = circleBounds.contains(faceRect.topRight);
    final isBottomLeftInside = circleBounds.contains(faceRect.bottomLeft);
    final isBottomRightInside = circleBounds.contains(faceRect.bottomRight);
    final isCenterInside = circleBounds.contains(faceRect.center);

    // Cek juga faceContour ada di dalam circle
    final isFaceContourInside = faceContour.every(
      (point) => circleBounds.contains(Offset(point.x, point.y)),
    );

    debugPrint(
      'DEBUG circle check: '
      'centerInside=$isCenterInside, '
      'topLeft=$isTopLeftInside, topRight=$isTopRightInside, '
      'bottomLeft=$isBottomLeftInside, bottomRight=$isBottomRightInside',
    );

    // Return true jika SEMUA corners wajah ada di dalam circle
    // atau center + 3 corners ada di dalam circle
    return isTopLeftInside &&
        isTopRightInside &&
        isBottomLeftInside &&
        isBottomRightInside &&
        isFaceContourInside;
  }

  Rect _rotate90CCWThenFlipHRect(
    Rect faceRect,
    Rect previewRect,
    double leftPadding,
  ) {
    return Rect.fromLTRB(
      previewRect.center.dx -
          (faceRect.bottomRight.dy - previewRect.center.dy) +
          leftPadding,
      previewRect.center.dy - (faceRect.bottomRight.dx - previewRect.center.dx),
      previewRect.center.dx -
          (faceRect.topLeft.dy - previewRect.center.dy) +
          leftPadding,
      previewRect.center.dy - (faceRect.topLeft.dx - previewRect.center.dx),
    );
  }

  Point _rotate90CCWThenFlipHPoint(
    Point point,
    Offset pivot,
    double? leftPadding,
  ) {
    return Point(
      pivot.dx - (point.y - pivot.dy) + (leftPadding ?? 0),
      pivot.dy - (point.x - pivot.dx),
      point.z,
    );
  }
}

/// Painter untuk membuat overlay dengan circular cutout
class _CircleCutoutPainter extends CustomPainter {
  final Offset cutoutCenter;
  final double cutoutRadius;
  final Color overlayColor;

  _CircleCutoutPainter({
    required this.cutoutCenter,
    required this.cutoutRadius,
    required this.overlayColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Buat overlay dengan circular hole menggunakan Path
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: cutoutCenter, radius: cutoutRadius))
      ..fillType = PathFillType.evenOdd;

    final paint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CircleCutoutPainter oldDelegate) {
    return oldDelegate.cutoutCenter != cutoutCenter ||
        oldDelegate.cutoutRadius != cutoutRadius ||
        oldDelegate.overlayColor != overlayColor;
  }
}

/// Painter untuk menggambar contour wajah (oval) hasil deteksi
class _FaceContourPainter extends CustomPainter {
  /// List point contour wajah (oval), sudah dirotasi ke preview coordinates
  final List<Point> oval;
  final bool isInsideCircle;

  _FaceContourPainter({required this.oval, required this.isInsideCircle});

  @override
  void paint(Canvas canvas, Size size) {
    if (oval.isEmpty) return;

    final paint = Paint()
      ..color = isInsideCircle ? Colors.green : Colors.red
      ..style = PaintingStyle.fill;

    for (final point in oval) {
      canvas.drawCircle(Offset(point.x, point.y), 4, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FaceContourPainter oldDelegate) {
    return oldDelegate.oval != oval ||
        oldDelegate.isInsideCircle != isInsideCircle;
  }
}

/// Painter untuk menggambar face bounding box
class _FaceBoundingBoxPainter extends CustomPainter {
  final Rect faceRect;
  final bool isInsideCircle;

  _FaceBoundingBoxPainter({
    required this.faceRect,
    required this.isInsideCircle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Paint untuk garis bounding box
    final paint = Paint()
      ..color = isInsideCircle ? Colors.green : Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Gambar rectangle bounding box
    canvas.drawRect(faceRect, paint);
  }

  @override
  bool shouldRepaint(covariant _FaceBoundingBoxPainter oldDelegate) {
    return oldDelegate.faceRect != faceRect ||
        oldDelegate.isInsideCircle != isInsideCircle;
  }
}
