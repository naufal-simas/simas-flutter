import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/widgets/loading_screen.dart';
import 'package:simas_mobile/features/kyc/presentation/providers/kyc_session_provider.dart';

class ScanKtpPage extends ConsumerStatefulWidget {
  const ScanKtpPage({super.key});

  @override
  ConsumerState<ScanKtpPage> createState() => _ScanKtpPageState();
}

class _ScanKtpPageState extends ConsumerState<ScanKtpPage> {
  static const double _ktpAspectRatio = 1.586;

  final _previewAlignment = Alignment.center;

  StreamSubscription<bool>? _permissionSubscription;
  bool _cameraPermissionDenied = false;
  int _cameraBuilderVersion = 0;
  Rect? _captureCropRegion;
  Size? _capturePreviewSize;

  // Loading state for saving image
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _permissionSubscription = CamerawesomePlugin.listenPermissionResult()
        ?.listen((granted) {
          if (!mounted) return;
          setState(() => _cameraPermissionDenied = !granted);
        });
  }

  @override
  void dispose() {
    _permissionSubscription?.cancel();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoadingScreen(
      isLoading: _isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Verifikasi KTP'),
          titleTextStyle: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          centerTitle: true,
          backgroundColor: AppColors.cardBlue,
          scrolledUnderElevation: 0,
        ),
        body: Stack(
          children: [
            KeyedSubtree(
              key: ValueKey(_cameraBuilderVersion),
              child: CameraAwesomeBuilder.awesome(
                topActionsBuilder: (state) {
                  return AwesomeTopActions(
                    state: state,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 24,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Pastikan seluruh bagian KTP berada di dalam bingkai dan semua data terbaca dengan jelas',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
                middleContentBuilder: (state) {
                  return const SizedBox.shrink();
                },
                bottomActionsBuilder: (state) {
                  return AwesomeBottomActions(
                    state: state,
                    left: const SizedBox.shrink(),
                    right: const SizedBox.shrink(),
                    captureButton: AwesomeCaptureButton(
                      state: state,
                    ),
                    padding: const EdgeInsets.only(bottom: 24),
                  );
                },
                saveConfig: SaveConfig.photo(
                  pathBuilder: (sensors) async {
                    final Directory appSupportDir =
                        await getApplicationSupportDirectory();
        
                    final ktpDir = await Directory(
                      '${appSupportDir.path}/simas',
                    ).create(recursive: true);
                    final String temporaryPath =
                        '${ktpDir.path}/simas_ktp_${DateTime.now().microsecondsSinceEpoch}.jpg';
        
                    return SingleCaptureRequest(temporaryPath, sensors.first);
                  },
                ),
                onMediaCaptureEvent: (capture) {
                  if (capture.status != MediaCaptureStatus.success ||
                      !capture.isPicture ||
                      _captureCropRegion == null) {
                    return;
                  }
        
                  capture.captureRequest.when(
                    single: (request) {
                      final path = request.file?.path;
                      if (path != null) {
                        setState(() => _isSaving = true);
                        unawaited(
                          _cropCapturedImage(
                            path,
                            _captureCropRegion!,
                            _capturePreviewSize,
                          ),
                        );
                      }
                    },
                    multiple: (_) {},
                  );
                },
                previewAlignment: _previewAlignment,
                previewFit: CameraPreviewFit.contain,
                onPreviewScaleBuilder: (state) {
                  return OnPreviewScale(
                    onScale: (scale) {
                      return 1.0;
                    },
                  );
                },
                previewDecoratorBuilder: (state, preview) {
                  return IgnorePointer(
                    child: CustomPaint(
                      painter: _KtpFramePainter(
                        preview: preview,
                        alignment: _previewAlignment,
                        onCropRegionChanged: (region) {
                          _captureCropRegion = region;
                        },
                        onPreviewSizeChanged: (previewSize) {
                          _capturePreviewSize = previewSize;
                        },
                      ),
                    ),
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
                            child: const Text('Minta izin kamera lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _cropCapturedImage(
    String path,
    Rect cropRegion,
    Size? previewSize,
  ) async {
    final file = File(path);
    if (!await file.exists()) return;

    // Heavy image processing is delegated to a separate isolate so the UI
    // thread stays responsive while the crop is running.
    final TransferableTypedData transferable;
    try {
      transferable = await compute(_cropKtpImageInIsolate, <String, Object?>{
        'path': path,
        'cropLeft': cropRegion.left,
        'cropTop': cropRegion.top,
        'cropRight': cropRegion.right,
        'cropBottom': cropRegion.bottom,
        'previewWidth': previewSize?.width,
        'previewHeight': previewSize?.height,
        'aspectRatio': _ktpAspectRatio,
      });
    } catch (e) {
      debugPrint('Crop KTP gagal: $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal memproses gambar. Silakan coba lagi.'),
            backgroundColor: Colors.red,
          ),
        );
      return;
    }

    final Uint8List encoded = transferable.materialize().asUint8List();
    if (encoded.isEmpty) return;
    if (!mounted) return;

    // Save cropped image directly to application support directory
    final appSupportDir = await getApplicationSupportDirectory();
    final ktpDir = await Directory('${appSupportDir.path}/simas')
        .create(recursive: true);
    final permanentPath =
        '${ktpDir.path}/simas_ktp_crop_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final permanentFile = File(permanentPath);
    await permanentFile.writeAsBytes(encoded);

    // Delete original file
    await file.delete();

    // Save to storage via provider
    final success = await ref
        .read(kycSessionProvider.notifier)
        .saveKtpImage(permanentPath);

    if (!mounted) return;

    if (success) {
      // Navigate to kyc-ktp page (no extra - will read from storage)
      context.pushReplacement('/kyc-ktp');
    } else {
      // Show error and stay on current page
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan gambar. Silakan coba lagi.'),
            backgroundColor: Colors.red,
          ),
        );
    }
  }
}

class _KtpFramePainter extends CustomPainter {
  final AnalysisPreview preview;
  final Alignment alignment;
  final ValueChanged<Rect> onCropRegionChanged;
  final ValueChanged<Size> onPreviewSizeChanged;

  const _KtpFramePainter({
    required this.preview,
    required this.alignment,
    required this.onCropRegionChanged,
    required this.onPreviewSizeChanged,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (preview.nativePreviewSize == Size.zero) return;

    final cameraSize = preview.nativePreviewSize * preview.scale;
    final availableWidth = size.width - cameraSize.width;
    final availableHeight = size.height - cameraSize.height;
    final cameraRect = Rect.fromLTWH(
      availableWidth * (alignment.x + 1) / 2,
      availableHeight * (alignment.y + 1) / 2,
      cameraSize.width,
      cameraSize.height,
    );
    onPreviewSizeChanged(cameraRect.size);
    final frameWidth = math.min(
      cameraRect.width * 0.9,
      cameraRect.height * 1.586 * 0.9,
    );
    final frameHeight = frameWidth / 1.586;
    final frameRect = Rect.fromCenter(
      center: cameraRect.center,
      width: frameWidth,
      height: frameHeight,
    );
    final frame = RRect.fromRectAndRadius(frameRect, const Radius.circular(12));
    onCropRegionChanged(
      Rect.fromLTRB(
        (frameRect.left - cameraRect.left) / cameraRect.width,
        (frameRect.top - cameraRect.top) / cameraRect.height,
        (frameRect.right - cameraRect.left) / cameraRect.width,
        (frameRect.bottom - cameraRect.top) / cameraRect.height,
      ),
    );

    final overlayPaint = Paint()..color = Colors.black;
    final framePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(frame),
      ),
      overlayPaint,
    );
    canvas.drawRRect(frame, framePaint);

    _drawPhotoPlaceholder(canvas, frameRect, framePaint);
  }

  void _drawPhotoPlaceholder(Canvas canvas, Rect frameRect, Paint framePaint) {
    final photoWidth = frameRect.width * 0.24;
    final photoRect = Rect.fromLTWH(
      frameRect.right - photoWidth - frameRect.width * 0.05,
      frameRect.top + frameRect.height * 0.16,
      photoWidth,
      frameRect.height * 0.52,
    );
    final photoFrame = RRect.fromRectAndRadius(
      photoRect,
      const Radius.circular(8),
    );

    canvas.drawRRect(photoFrame, framePaint);

    final iconPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = frameRect.width * 0.012;
    final headCenter = Offset(
      photoRect.center.dx,
      photoRect.top + photoRect.height * 0.34,
    );
    final headRadius = photoRect.width * 0.18;
    final shoulders = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        photoRect.left + photoRect.width * 0.16,
        photoRect.top + photoRect.height * 0.59,
        photoRect.width * 0.68,
        photoRect.height * 0.18,
      ),
      Radius.circular(photoRect.width),
    );

    canvas.drawCircle(headCenter, headRadius, iconPaint);
    canvas.drawRRect(shoulders, iconPaint);
  }

  @override
  bool shouldRepaint(covariant _KtpFramePainter oldDelegate) => false;
}

/// Runs the KTP cropping work on a separate isolate so the heavy image
/// processing does not block the UI thread.
///
/// Arguments are plain numbers/strings so they can be safely sent across the
/// isolate boundary. The result is returned as [TransferableTypedData] so the
/// encoded JPEG bytes are transferred (not copied) back to the main isolate.
Future<TransferableTypedData> _cropKtpImageInIsolate(
  Map<String, Object?> args,
) async {
  final String path = args['path']! as String;
  final double cropLeft = (args['cropLeft']! as num).toDouble();
  final double cropTop = (args['cropTop']! as num).toDouble();
  final double cropRight = (args['cropRight']! as num).toDouble();
  final double cropBottom = (args['cropBottom']! as num).toDouble();
  final double aspectRatio = (args['aspectRatio']! as num).toDouble();
  final double? previewWidth = (args['previewWidth'] as num?)?.toDouble();
  final double? previewHeight = (args['previewHeight'] as num?)?.toDouble();

  final File file = File(path);
  if (!await file.exists()) {
    return TransferableTypedData.fromList([Uint8List(0)]);
  }

  final img.Image? decoded = img.decodeImage(await file.readAsBytes());
  if (decoded == null) {
    return TransferableTypedData.fromList([Uint8List(0)]);
  }
  final img.Image source = img.bakeOrientation(decoded);

  final bool hasPreview = previewWidth != null && previewHeight != null;
  final bool previewIsLandscape = hasPreview && previewWidth > previewHeight;
  final bool sourceIsLandscape = source.width > source.height;
  final bool axesAreRotated =
      hasPreview && previewIsLandscape != sourceIsLandscape;

  // Normalized crop region, remapped when preview & source axes differ.
  final double regionLeft;
  final double regionTop;
  final double regionRight;
  final double regionBottom;
  if (axesAreRotated) {
    regionLeft = cropTop;
    regionTop = 1 - cropRight;
    regionRight = cropBottom;
    regionBottom = 1 - cropLeft;
  } else {
    regionLeft = cropLeft;
    regionTop = cropTop;
    regionRight = cropRight;
    regionBottom = cropBottom;
  }

  final double regionWidth = regionRight - regionLeft;
  final double regionHeight = regionBottom - regionTop;
  final double regionCenterX = regionLeft + regionWidth / 2;
  final double regionCenterY = regionTop + regionHeight / 2;

  final double cropAspectRatio = axesAreRotated ? 1 / aspectRatio : aspectRatio;
  final double requestedWidth = regionWidth * source.width;
  final double maxWidthForAspect = source.height * cropAspectRatio;
  final double cropWidth = math.min(
    math.min(requestedWidth, maxWidthForAspect),
    source.width.toDouble(),
  );
  final double cropHeight = math.min(
    cropWidth / cropAspectRatio,
    source.height.toDouble(),
  );

  final int left = (regionCenterX * source.width - cropWidth / 2)
      .clamp(0.0, source.width - cropWidth)
      .round();
  final int top = (regionCenterY * source.height - cropHeight / 2)
      .clamp(0.0, source.height - cropHeight)
      .round();
  final int width = cropWidth.round().clamp(1, source.width - left).toInt();
  final int height = cropHeight.round().clamp(1, source.height - top).toInt();

  img.Image cropped = img.copyCrop(
    source,
    x: left,
    y: top,
    width: width,
    height: height,
  );
  if (axesAreRotated) {
    cropped = img.copyRotate(cropped, angle: previewIsLandscape ? 90 : -90);
  }

  final Uint8List encoded = Uint8List.fromList(
    img.encodeJpg(cropped, quality: 100),
  );

  return TransferableTypedData.fromList([encoded]);
}
