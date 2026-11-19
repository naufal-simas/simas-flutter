import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:face_detection_tflite/face_detection_tflite.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/widgets/custom_app_bar.dart';
import 'package:simas_mobile/features/kyc/presentation/providers/kyc_session_provider.dart';
import 'package:simas_mobile/features/kyc/presentation/widgets/ring_ornament.dart';

class KycFacePage extends ConsumerStatefulWidget {
  const KycFacePage({super.key, this.ornament});

  final RingOrnamentConfig? ornament;

  @override
  ConsumerState<KycFacePage> createState() => _KycFacePageState();
}

/// Tahapan validasi face liveness.
enum _LivenessStep { smile, turnHead, faceForward, capture }

/// Arah menengok untuk validasi liveness.
enum _TurnDirection { up, left, right } // Tanpa down

class _KycFacePageState extends ConsumerState<KycFacePage> {
  final Alignment _previewAlignment = Alignment.topCenter;

  StreamSubscription<bool>? _permissionSubscription;
  bool _cameraPermissionDenied = false;
  int _cameraBuilderVersion = 0;

  FaceDetector? _faceDetector;
  List<Face> _faces = [];
  AnalysisImage? _lastAnalysisImage;

  // ─── Face liveness state (lokal halaman ini) ─────────────────
  _LivenessStep _livenessStep = _LivenessStep.smile;
  _TurnDirection? _currentTurn;
  final Set<_TurnDirection> _usedTurns = {};
  int _turnCount = 0;

  /// Timestamp saat kondisi tahap saat ini mulai terpenuhi (untuk
  /// feedback "terdeteksi" setelah 50ms dan "lolos" setelah 2 detik).
  DateTime? _conditionMetSince;

  /// Timestamp saat kondisi mulai tidak terpenuhi (feedback
  /// "tidak terdeteksi" setelah 100ms).
  DateTime? _conditionNotMetSince;

  /// Timestamp terakhir kali wajah terdeteksi (untuk reset sesi jika
  /// wajah hilang > 1 detik).
  DateTime? _lastFaceSeenAt;

  bool _isSaving = false;

  /// `true` saat sesi liveness gagal (wajah hilang > 1 detik) dan
  /// menampilkan umpan balik merah "Ulangi dari awal". Selama ini,
  /// deteksi liveness tidak dijalankan.
  bool _isLivenessFailed = false;

  /// Durasi tampilan umpan balik gagal sebelum sesi dimulai ulang.
  static const _failureFeedbackDuration = Duration(seconds: 2);

  Timer? _failureTimer;

  /// State kamera untuk mengambil foto ketika liveness selesai.
  PhotoCameraState? _photoCameraState;

  RingOrnamentConfig get _ornamentConfig =>
      widget.ornament ?? const RingOrnamentConfig();

  RingOrnamentConfig get _livenessOrnament {
    final base = _ornamentConfig;

    // Sesi gagal: semua sisi merah sebagai umpan balik ke user.
    if (_isLivenessFailed) {
      const errorStyle = OrnamentSideStyle(
        color: AppColors.errorMain,
        strokeWidth: 2,
      );
      return base.copyWith(
        defaultStyle: errorStyle,
        top: errorStyle,
        right: errorStyle,
        bottom: errorStyle,
        left: errorStyle,
      );
    }

    // Lebar stroke menebal saat kondisi terdeteksi, selain itu default.
    final strokeWidth = _isConditionDetected || _livenessStep == _LivenessStep.capture ? 2.0 : 1.0;

    const activeColor = AppColors.primary;
    const inactiveColor = AppColors.buttonGrayBorder;

    if (_livenessStep == _LivenessStep.turnHead) {
      final active = _currentTurn;
      const inactive = OrnamentSideStyle(color: inactiveColor, strokeWidth: 2);

      const activeStyle = OrnamentSideStyle(color: activeColor, strokeWidth: 2);
      final detectedActiveStyle = OrnamentSideStyle(
        color: activeColor,
        strokeWidth: 3.0,
      );

      OrnamentSideStyle styleFor(_TurnDirection direction) {
        if (active != direction) return inactive;
        return _isConditionDetected ? detectedActiveStyle : activeStyle;
      }

      return base.copyWith(
        defaultStyle: inactive,
        top: styleFor(_TurnDirection.up),
        right: styleFor(_TurnDirection.right),
        // bottom: styleFor(_TurnDirection.down),
        left: styleFor(_TurnDirection.left),
      );
    }

    // Tahap selain turnHead: semua sisi aktif (hijau).
    final allSides = OrnamentSideStyle(
      color: activeColor,
      strokeWidth: strokeWidth,
    );

    return base.copyWith(
      defaultStyle: allSides,
      top: allSides,
      right: allSides,
      bottom: allSides,
      left: allSides,
    );
  }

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
    } catch (e) {
      // Skip
    }
  }

  @override
  void dispose() {
    _faceDetector?.dispose();
    _permissionSubscription?.cancel();
    _failureTimer?.cancel();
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

  // ─── Face liveness logic ───────────────────────────────────

  /// Ambil arah menengok berikutnya secara random dari arah yang belum
  /// dipakai. Satu arah yang sudah dipakai tidak dipakai lagi.
  void _pickNextTurn() {
    final remaining = _TurnDirection.values
        .where((direction) => !_usedTurns.contains(direction))
        .toList();
    if (remaining.isEmpty) return;

    _currentTurn = remaining[Random().nextInt(remaining.length)];
  }

  /// Mulai sesi liveness dari awal (kembali ke tahap senyum).
  void _resetLivenessSession() {
    _livenessStep = _LivenessStep.smile;
    _currentTurn = null;
    _usedTurns.clear();
    _turnCount = 0;
    _conditionMetSince = null;
    _conditionNotMetSince = null;
  }

  /// Gagalkan sesi liveness (wajah hilang terlalu lama): reset progress,
  /// tampilkan umpan balik merah "Ulangi dari awal" sementara, lalu sesi
  /// dilanjutkan kembali dari tahap senyum.
  void _failLivenessSession() {
    _resetLivenessSession();
    _isLivenessFailed = true;
    _lastFaceSeenAt = null;

    _failureTimer?.cancel();
    _failureTimer = Timer(_failureFeedbackDuration, () {
      if (!mounted) return;
      setState(() {
        _isLivenessFailed = false;
        // Tetap null agar tidak terjadi loop gagal saat wajah tetap tidak
        // terlihat setelah tampilan merah selesai.
        _lastFaceSeenAt = null;
      });
    });
  }

  /// Reset progress tahap saat ini (tidak keluar dari tahap).
  void _resetStageProgress() {
    _conditionMetSince = null;
    _conditionNotMetSince = null;
  }

  bool _checkTurnCondition(Face face) {
    final x = face.headEulerAngleX;
    final y = face.headEulerAngleY;
    final z = face.headEulerAngleZ;
    final turn = _currentTurn;
    if (x == null || y == null || z == null || turn == null) return false;

    // Sudut kemiringan kepala harus cukup tegak untuk semua sisi.
    final rollOk = z >= -115 && z <= -65;
    if (!rollOk) return false;

    return switch (turn) {
      _TurnDirection.up => x >= 10,
      // _TurnDirection.down => x <= -15,
      _TurnDirection.left => y >= 10,
      _TurnDirection.right => y <= -10,
    };
  }

  bool _checkForwardCondition(Face face) {
    final x = face.headEulerAngleX;
    final y = face.headEulerAngleY;
    final z = face.headEulerAngleZ;
    // Landmark 1 = ujung hidung (nose tip) pada MediaPipe canonical face
    // map. Z-nya berada di rentang -90 (jauh) sampai -120 (terlalu dekat).
    final proximity = face.mesh?[1].z;
    if (x == null || y == null || z == null || proximity == null) {
      return false;
    }

    return proximity <= -90 &&
        proximity >= -120 &&
        x >= -15 &&
        x <= 5 &&
        y >= -10 &&
        y <= 10 &&
        z >= -100 &&
        z <= -80;
  }

  /// Dipanggil setiap frame hasil deteksi wajah.
  ///
  /// Transisi state sengaja diberi delay:
  /// - Terdeteksi: kondisi true >= 50ms.
  /// - Tidak terdeteksi: kondisi false >= 100ms.
  /// - Lolos satu tahap: kondisi true ditahan sampai 2 detik.
  /// Dipanggil tiap frame dari [_FaceScanOverlay] setelah status posisi
  /// wajah terhadap circle cutout dihitung, sehingga gating memakai nilai
  /// yang sinkron (tidak stale satu frame).
  void _processLiveness(Face? face, bool faceInsideCircle) {
    // Selama umpan balik gagal (merah) tampil, deteksi tidak dijalankan.
    if (_isSaving ||
        _isLivenessFailed ||
        _livenessStep == _LivenessStep.capture) {
      return;
    }

    final now = DateTime.now();

    if (face == null) {
      // Wajah tidak terdeteksi. Jika hilang terlalu lama (> 1 detik),
      // gagalkan sesi; jika baru sesaat, tahan dan tunggu.
      final lastSeen = _lastFaceSeenAt;
      if (lastSeen != null &&
          now.difference(lastSeen) > const Duration(seconds: 1)) {
        setState(_failLivenessSession);
      }
      return;
    }

    _lastFaceSeenAt = now;

    final conditionMet =
        faceInsideCircle &&
        switch (_livenessStep) {
      _LivenessStep.smile =>
        (face.smilingProbability ?? 0) >= 0.6 &&
            (face.headEulerAngleZ ?? 0) >= -100 &&
            (face.headEulerAngleZ ?? 0) <= -80,
      _LivenessStep.turnHead => _checkTurnCondition(face),
      _LivenessStep.faceForward => _checkForwardCondition(face),
      _LivenessStep.capture => false,
    };

    setState(() {
      if (conditionMet) {
        _conditionNotMetSince = null;
        _conditionMetSince ??= now;

        if (now.difference(_conditionMetSince!) >= const Duration(milliseconds: 1500)) {
          _onStagePassed();
        }
      } else {
        _conditionMetSince = null;
        _conditionNotMetSince ??= now;
      }
    });
  }

  void _onStagePassed() {
    switch (_livenessStep) {
      case _LivenessStep.smile:
        _livenessStep = _LivenessStep.turnHead;
        _pickNextTurn();
        _resetStageProgress();
      case _LivenessStep.turnHead:
        final turn = _currentTurn;
        if (turn != null) {
          _usedTurns.add(turn);
          _turnCount++;
        }
        if (_turnCount >= 2) {
          _livenessStep = _LivenessStep.faceForward;
        } else {
          _pickNextTurn();
        }
        _resetStageProgress();
      case _LivenessStep.faceForward:
        _resetStageProgress();
        // Jalankan capture di luar setState agar tidak ada nested setState.
        unawaited(Future.microtask(_captureAndSavePhoto));
      case _LivenessStep.capture:
        break;
    }
  }

  /// Ambil foto secara otomatis, simpan ke application support directory
  /// dan simpan path ke riverpod state (disertai secure storage).
  Future<void> _captureAndSavePhoto() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
      _livenessStep = _LivenessStep.capture;
    });

    try {
      final cameraState = _photoCameraState;
      if (cameraState == null) {
        throw Exception('Kamera foto belum siap.');
      }

      final captureRequest = await cameraState.takePhoto();
      final permanentPath = captureRequest.path;
      if (permanentPath == null) {
        throw Exception('Path foto kamera tidak tersedia.');
      }

      if (!mounted) return;

      final success = await ref
          .read(kycSessionProvider.notifier)
          .saveKycFace(permanentPath);

      if (!mounted) return;

      if (success) {
        context.pushReplacement('/wait-kyc-verification');
      } else {
        throw Exception('Gagal menyimpan gambar wajah.');
      }
    } catch (e) {
      if (!mounted) return;

      // Ulangi dari tahap wajah menghadap depan.
      setState(() {
        _isSaving = false;
        _livenessStep = _LivenessStep.faceForward;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal mengambil foto. Silakan coba lagi.'),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  /// Instruksi tahap saat ini untuk ditampilkan ke user.
  String get _livenessInstruction {
    if (_isLivenessFailed) return 'Ulangi dari awal';
    return switch (_livenessStep) {
      _LivenessStep.smile => 'Silakan tersenyum',
      _LivenessStep.turnHead => switch (_currentTurn) {
        _TurnDirection.up => 'Tengok ke atas',
        // _TurnDirection.down => 'Tengok ke bawah',
        _TurnDirection.left => 'Tengok ke kiri',
        _TurnDirection.right => 'Tengok ke kanan',
        null => 'Ikuti arahan gerakan',
      },
      _LivenessStep.faceForward => 'Lihat lurus ke depan',
      _LivenessStep.capture => 'Wajah terverifikasi, mengambil foto...',
    };
  }

  /// Kondisi tahap saat ini sedang terpenuhi >= 50ms.
  bool get _isConditionDetected {
    final since = _conditionMetSince;
    return since != null &&
        DateTime.now().difference(since) >= const Duration(milliseconds: 50);
  }

  /// Kondisi tahap saat ini gagal terpenuhi >= 100ms.
  bool get _isConditionNotDetected {
    final since = _conditionNotMetSince;
    return since != null &&
        DateTime.now().difference(since) >= const Duration(milliseconds: 100);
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
    } catch (e) {
      // Skip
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
                // Simpan state kamera untuk takePhoto() saat liveness lolos.
                if (state is PhotoCameraState) {
                  _photoCameraState = state;
                }
                return const SizedBox.shrink();
              },
              previewPadding: EdgeInsets.only(top: previewTopPadding),
              saveConfig: SaveConfig.photo(
                pathBuilder: (sensors) async {
                  final Directory appSupportDir =
                      await getApplicationSupportDirectory();
                  final kycDir = await Directory('${appSupportDir.path}/simas')
                      .create(recursive: true);
                  final permanentPath =
                      '${kycDir.path}/face_kyc_${DateTime.now().microsecondsSinceEpoch}.jpg';

                  return SingleCaptureRequest(permanentPath, sensors.first);
                },
              ),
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
                maxFramesPerSecond: 10,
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
                  ornament: _livenessOrnament,
                  onFrameChanged: (face, insideCircle) {
                    // Tunda ke setelah build agar tidak setState saat build.
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      _processLiveness(face, insideCircle);
                    });
                  },
                  livenessInstruction: _livenessInstruction,
                  livenessDetected: _isConditionDetected,
                  livenessNotDetected: _isConditionNotDetected,
                  livenessFailed: _isLivenessFailed,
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

/// Pill instruksi liveness dengan animasi dimming (kedip memudar) saat
/// kondisi belum terdeteksi, dan tampilan sukses tanpa animasi saat
/// terdeteksi.
class _LivenessInstructionPill extends StatefulWidget {
  const _LivenessInstructionPill({
    required this.text,
    required this.detected,
    this.isError = false,
  });

  final String text;

  /// `true` saat kondisi tahap saat ini terdeteksi (>= 50ms).
  final bool detected;

  /// `true` saat sesi liveness gagal dan instruksi berisi "Ulangi dari
  /// awal" — pill tampil dengan border merah tanpa animasi.
  final bool isError;

  @override
  State<_LivenessInstructionPill> createState() =>
      _LivenessInstructionPillState();
}

class _LivenessInstructionPillState extends State<_LivenessInstructionPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _LivenessInstructionPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  /// Animasi dimming hanya jalan saat kondisi belum terdeteksi dan sesi
  /// tidak sedang gagal.
  void _syncAnimation() {
    if (widget.detected || widget.isError) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.isError) {
      // Sesi gagal: border merah, tanpa animasi.
      return DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.errorMain),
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            widget.text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.errorMain,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ),
      );
    }

    if (widget.detected) {
      // Terdeteksi: tampilan sukses, tanpa animasi.
      return DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.successBackground,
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            widget.text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.successMain,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ),
      );
    }

    // Belum terdeteksi: animasi dimming (opacity memudar bolak-balik).
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dimming = Tween<double>(begin: 0.45, end: 1.0).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        );
        return Opacity(opacity: dimming.value, child: child);
      },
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            widget.text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.textGray,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ),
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
  final String livenessInstruction;
  final bool livenessDetected;
  final bool livenessNotDetected;

  /// `true` saat sesi liveness gagal — pill instruksi tampil dengan
  /// border merah dan teks "Ulangi dari awal".
  final bool livenessFailed;

  /// Callback hasil validasi posisi wajah terhadap lingkaran cutout.
  ///
  /// Dipanggil setiap build overlay agar halaman bisa meng-gate validasi
  /// liveness berdasarkan apakah wajah berada di dalam lingkaran.
  /// Dipanggil tiap frame dengan wajah terdeteksi (null jika != 1 wajah)
  /// dan status posisi wajah terhadap circle cutout, agar validasi
  /// liveness memakai nilai yang sinkron dengan frame ini.
  final void Function(Face? face, bool faceInsideCircle)? onFrameChanged;

  const _FaceScanOverlay({
    required this.preview,
    required this.alignment,
    required this.topPadding,
    required this.faces,
    this.analysisImage,
    this.faceRectInPreview,
    this.faceContourInPreview,
    this.ornament,
    this.livenessInstruction = '',
    this.livenessDetected = false,
    this.livenessNotDetected = false,
    this.livenessFailed = false,
    this.onFrameChanged,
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

        // Laporkan wajah + posisi circle ke halaman untuk validasi liveness.
        onFrameChanged?.call(face, faceInsideCircle);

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
                    config: ornament!,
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
              top: cutoutBounds.bottom + 40,
              left: 0,
              right: 0,
              child: Center(
                child: _LivenessInstructionPill(
                  text: livenessInstruction,
                  detected: livenessDetected,
                  isError: livenessFailed,
                ),
              ),
            ),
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
    // Check apakah SEMUA 4 corners wajah ada di dalam circle
    final isTopLeftInside = circleBounds.contains(faceRect.topLeft);
    final isTopRightInside = circleBounds.contains(faceRect.topRight);
    final isBottomLeftInside = circleBounds.contains(faceRect.bottomLeft);
    final isBottomRightInside = circleBounds.contains(faceRect.bottomRight);

    // Cek juga faceContour ada di dalam circle
    final isFaceContourInside = faceContour.every(
      (point) => circleBounds.contains(Offset(point.x, point.y)),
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
