import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';

/// Sisi ring yang mengelilingi cutout lingkaran.
enum OrnamentSide {
  top,
  right,
  bottom,
  left,
}

/// Gaya garis untuk satu sisi ring.
///
/// Style ini dipakai BERSAMA oleh arc sisi tersebut dan garis-garis radial
/// yang mengarah keluar, sehingga satu konfigurasi per arah.
class OrnamentSideStyle extends Equatable {
  const OrnamentSideStyle({
    required this.color,
    this.strokeWidth = 2,
  });

  /// Warna garis (arc + garis radial) pada sisi ini.
  final Color color;

  /// Ketebalan garis (arc + garis radial) pada sisi ini.
  final double strokeWidth;

  OrnamentSideStyle copyWith({
    Color? color,
    double? strokeWidth,
  }) {
    return OrnamentSideStyle(
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }

  @override
  List<Object?> get props => [color, strokeWidth];
}

/// Konfigurasi ornamen ring di sekeliling cutout lingkaran.
///
/// Lingkaran dibagi menjadi empat arc (atas, kanan, bawah, kiri). Secara
/// default keempat arc menyambung menjadi satu lingkaran penuh tanpa celah,
/// dan digambar di luar cutout dengan jarak [radiusOffset].
/// Setiap sisi punya satu gaya (warna + ketebalan) yang dipakai bersama oleh
/// arc dan garis-garis radial yang mengarah keluar.
/// Geometri (jumlah/panjang garis radial, celah, jarak radius) bersifat
/// global dan berlaku untuk keempat sisi.
class RingOrnamentConfig extends Equatable {
  const RingOrnamentConfig({
    this.defaultStyle = const OrnamentSideStyle(color: AppColors.buttonGrayBorder),
    this.top,
    this.right,
    this.bottom,
    this.left,
    this.tickCount = 25,
    this.tickLength = 14,
    this.alternateTickLength = true,
    this.gapAngle = 0,
    this.radiusOffset = 8,
    this.showArcs = true,
    this.showTicks = true,
  });

  /// Gaya yang dipakai bila sisi tertentu tidak di-override.
  final OrnamentSideStyle defaultStyle;

  /// Override gaya sisi atas (null = pakai [defaultStyle]).
  final OrnamentSideStyle? top;

  /// Override gaya sisi kanan (null = pakai [defaultStyle]).
  final OrnamentSideStyle? right;

  /// Override gaya sisi bawah (null = pakai [defaultStyle]).
  final OrnamentSideStyle? bottom;

  /// Override gaya sisi kiri (null = pakai [defaultStyle]).
  final OrnamentSideStyle? left;

  /// Jumlah garis radial keluar per sisi.
  final int tickCount;

  /// Panjang garis radial keluar (dari radius arc ke arah luar).
  final double tickLength;

  /// Jika `true`, garis radial dibuat berselang-seling panjang pendek.
  final bool alternateTickLength;

  /// Celah di sudut diagonal antar arc, dalam radian.
  ///
  /// `0` (default) membuat keempat arc menyambung menjadi satu lingkaran
  /// penuh tanpa celah.
  final double gapAngle;

  /// Jarak (padding) antara radius cutout lingkaran dan radius arc ornamen.
  ///
  /// Bernilai positif berarti ornamen digambar di luar cutout.
  final double radiusOffset;

  /// Tampilkan arc sisi lingkaran.
  final bool showArcs;

  /// Tampilkan garis radial yang mengarah keluar.
  final bool showTicks;

  /// Gaya yang berlaku untuk [side].
  OrnamentSideStyle styleOf(OrnamentSide side) {
    return switch (side) {
      OrnamentSide.top => top ?? defaultStyle,
      OrnamentSide.right => right ?? defaultStyle,
      OrnamentSide.bottom => bottom ?? defaultStyle,
      OrnamentSide.left => left ?? defaultStyle,
    };
  }

  /// Menyorot satu sisi, berguna untuk panduan liveness (mis. diminta
  /// menengok ke atas). Sisi lain kembali ke [defaultStyle].
  RingOrnamentConfig highlight(
    OrnamentSide side, {
    required Color color,
    double strokeWidth = 3,
  }) {
    final style = OrnamentSideStyle(color: color, strokeWidth: strokeWidth);

    return copyWith(
      top: side == OrnamentSide.top ? style : defaultStyle,
      right: side == OrnamentSide.right ? style : defaultStyle,
      bottom: side == OrnamentSide.bottom ? style : defaultStyle,
      left: side == OrnamentSide.left ? style : defaultStyle,
    );
  }

  RingOrnamentConfig copyWith({
    OrnamentSideStyle? defaultStyle,
    OrnamentSideStyle? top,
    OrnamentSideStyle? right,
    OrnamentSideStyle? bottom,
    OrnamentSideStyle? left,
    int? tickCount,
    double? tickLength,
    bool? alternateTickLength,
    double? gapAngle,
    double? radiusOffset,
    bool? showArcs,
    bool? showTicks,
  }) {
    return RingOrnamentConfig(
      defaultStyle: defaultStyle ?? this.defaultStyle,
      top: top ?? this.top,
      right: right ?? this.right,
      bottom: bottom ?? this.bottom,
      left: left ?? this.left,
      tickCount: tickCount ?? this.tickCount,
      tickLength: tickLength ?? this.tickLength,
      alternateTickLength:
          alternateTickLength ?? this.alternateTickLength,
      gapAngle: gapAngle ?? this.gapAngle,
      radiusOffset: radiusOffset ?? this.radiusOffset,
      showArcs: showArcs ?? this.showArcs,
      showTicks: showTicks ?? this.showTicks,
    );
  }

  @override
  List<Object?> get props => [
        defaultStyle,
        top,
        right,
        bottom,
        left,
        tickCount,
        tickLength,
        alternateTickLength,
        gapAngle,
        radiusOffset,
        showArcs,
        showTicks,
      ];
}

/// Painter untuk menggambar ornamen ring (arc + garis radial keluar)
/// di sekeliling lingkaran cutout.
class RingOrnamentPainter extends CustomPainter {
  const RingOrnamentPainter({
    required this.center,
    required this.radius,
    required this.config,
  });

  /// Titik tengah lingkaran.
  final Offset center;

  /// Radius lingkaran (sama dengan radius cutout).
  final double radius;

  /// Konfigurasi ornamen.
  final RingOrnamentConfig config;

  /// Sudut satu kuadran.
  static const double _quadrant = math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final arcRadius = radius + config.radiusOffset;
    if (arcRadius <= 0) return;

    // Celah diagonal harus tidak lebih besar dari seperempat kuadran.
    final gap = config.gapAngle.clamp(0.0, _quadrant / 2);
    final sweep = _quadrant - 2 * gap;

    // Sudut tengah tiap sisi. Dalam koordinat canvas, 0 = kanan dan sudut
    // bertambah searah jarum jam (sumbu Y mengarah ke bawah).
    _paintSide(canvas, arcRadius, OrnamentSide.top, 3 * _quadrant, sweep, gap);
    _paintSide(canvas, arcRadius, OrnamentSide.right, 0, sweep, gap);
    _paintSide(canvas, arcRadius, OrnamentSide.bottom, _quadrant, sweep, gap);
    _paintSide(canvas, arcRadius, OrnamentSide.left, 2 * _quadrant, sweep, gap);
  }

  void _paintSide(
    Canvas canvas,
    double arcRadius,
    OrnamentSide side,
    double centerAngle,
    double sweep,
    double gap,
  ) {
    final style = config.styleOf(side);

    // Awal arc = tengah kuadran dikurangi seperempat kuadran, ditambah celah.
    final start = centerAngle - _quadrant / 2 + gap;

    if (config.showArcs && style.strokeWidth > 0) {
      final arcPaint = Paint()
        ..color = style.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = style.strokeWidth
        ..strokeCap = StrokeCap.butt
        ..isAntiAlias = true;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: arcRadius),
        start,
        sweep,
        false,
        arcPaint,
      );
    }

    if (!config.showTicks ||
        config.tickCount <= 0 ||
        config.tickLength <= 0 ||
        style.strokeWidth <= 0) {
      return;
    }

    final tickPaint = Paint()
      ..color = style.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = style.strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (var i = 0; i < config.tickCount; i++) {
      // Garis radial dibagi rata di dalam arc, tanpa menyentuh ujungnya.
      final fraction = (i + 1) / (config.tickCount + 1);
      final angle = start + sweep * fraction;
      final direction = Offset(math.cos(angle), math.sin(angle));

      final isShort = config.alternateTickLength && i.isOdd;
      final length = isShort ? config.tickLength * 0.5 : config.tickLength;

      final inner = center + direction * arcRadius;
      final outer = center + direction * (arcRadius + length);

      canvas.drawLine(inner, outer, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RingOrnamentPainter oldDelegate) {
    return oldDelegate.center != center ||
        oldDelegate.radius != radius ||
        oldDelegate.config != config;
  }
}
