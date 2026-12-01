// ignore_for_file: avoid_hard_coded_colors
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class AppBrand {
  const AppBrand._();
  static const name = 'Kèo';
  static const tagline = 'Có nhau là có kèo.';
}

enum KeoLogoVariant {
  tile,
  fullBleedLauncher,
  adaptiveForeground,
  splash,
}

/// Editorial 'k' mark with terracotta 4-point sparkle from docs/todo/icon.svg.
class KeoBrandMark extends StatelessWidget {
  const KeoBrandMark({
    this.size = 56,
    this.withBackground = true,
    this.variant = KeoLogoVariant.tile,
    super.key,
  });

  final double size;
  final bool withBackground;
  final KeoLogoVariant variant;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Logo ${AppBrand.name}',
      child: CustomPaint(
        size: Size.square(size),
        painter: KeoLogoPainter(
          withBackground: withBackground,
          variant: variant,
        ),
      ),
    );
  }
}

/// Renders the exact vector geometry and gradients of docs/todo/icon.svg.
class KeoLogoPainter extends CustomPainter {
  const KeoLogoPainter({
    this.withBackground = true,
    this.variant = KeoLogoVariant.tile,
    this.includeTileShadow = true,
  });

  final bool withBackground;
  final KeoLogoVariant variant;
  final bool includeTileShadow;

  static const _bgStops = [
    Color(0xFF244D39),
    Color(0xFF1B382B),
    Color(0xFF0F241B),
  ];
  static const _bgStopOffsets = [0.0, 0.45, 1.0];

  static const _borderStops = [
    Color(0xFF3D6850),
    Color(0xFF234534),
    Color(0xCCC87442),
  ];
  static const _borderStopOffsets = [0.0, 0.6, 1.0];

  static const _letterStops = [Color(0xFFFFFFFF), Color(0xFFF2EDE4)];
  static const _sparkleStops = [Color(0xFFF6AE6D), Color(0xFFC87442)];

  @override
  void paint(Canvas canvas, Size size) {
    switch (variant) {
      case KeoLogoVariant.tile:
        _paintTile(
          canvas,
          size,
          drawBackground: withBackground,
          drawTileShadow: includeTileShadow && withBackground,
        );
      case KeoLogoVariant.fullBleedLauncher:
        _paintFullBleedLauncher(canvas, size);
      case KeoLogoVariant.adaptiveForeground:
        _paintAdaptiveForeground(canvas, size);
      case KeoLogoVariant.splash:
        _paintSplash(canvas, size);
    }
  }

  void _paintTile(
    Canvas canvas,
    Size size, {
    required bool drawBackground,
    required bool drawTileShadow,
  }) {
    canvas.save();
    canvas.scale(size.width / 512, size.height / 512);

    if (drawBackground) {
      final outerPath = _buildSquirclePath(32, 480, 148, 364);
      if (drawTileShadow) {
        final shadowPaint = Paint()
          ..color = const Color(0x4D0B1711)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
        canvas.save();
        canvas.translate(0, 12);
        canvas.drawPath(outerPath, shadowPaint);
        canvas.restore();
      }

      canvas.drawPath(
        outerPath,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            const Offset(512, 512),
            _bgStops,
            _bgStopOffsets,
          ),
      );
      canvas.drawPath(
        outerPath,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(512 * 0.40, 512 * 0.35),
            512 * 0.65,
            const [Color(0x403A7255), Color(0x000F241B)],
          ),
      );
      canvas.drawPath(
        outerPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..shader = ui.Gradient.linear(
            Offset.zero,
            const Offset(512, 512),
            _borderStops,
            _borderStopOffsets,
          ),
      );

      final innerThread = _buildSquirclePath(46, 466, 152, 360);
      canvas.drawPath(
        innerThread,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x14FAF8F5),
      );
    }

    _paintMark(canvas);
    canvas.restore();
  }

  void _paintFullBleedLauncher(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 512, size.height / 512);

    const fullRect = Rect.fromLTWH(0, 0, 512, 512);
    canvas.drawRect(
      fullRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(512, 512),
          _bgStops,
          _bgStopOffsets,
        ),
    );
    canvas.drawRect(
      fullRect,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(512 * 0.40, 512 * 0.35),
          512 * 0.65,
          const [Color(0x403A7255), Color(0x000F241B)],
        ),
    );

    _paintMark(canvas);
    canvas.restore();
  }

  void _paintAdaptiveForeground(Canvas canvas, Size size) {
    canvas.save();
    // Center the mark (bounding box ~136..436 x 82..430 -> center 286, 256)
    // inside the Android adaptive icon 66/108dp safe zone (radius <= 0.305 * size).
    final scale = (size.width / 512) * 0.56;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale, scale);
    canvas.translate(-286, -256);
    _paintMark(canvas);
    canvas.restore();
  }

  void _paintSplash(Canvas canvas, Size size) {
    const tileRatio = 540 / 1152;
    final tileSize = size.width * tileRatio;
    final offset = (size.width - tileSize) / 2;
    canvas.save();
    canvas.translate(offset, offset);
    _paintTile(
      canvas,
      Size.square(tileSize),
      drawBackground: true,
      drawTileShadow: false,
    );
    canvas.restore();
  }

  void _paintMark(Canvas canvas) {
    final letterPath = _buildLetterPath();
    final letterShadowPaint = Paint()
      ..color = const Color(0x7308140E)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(letterPath, letterShadowPaint);
    canvas.restore();

    canvas.drawPath(
      letterPath,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 90),
          const Offset(0, 430),
          _letterStops,
        ),
    );

    final sparklePath = _buildSparklePath();
    final sparkleShadowPaint = Paint()
      ..color = const Color(0x99C87442)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(sparklePath, sparkleShadowPaint);
    canvas.restore();

    canvas.drawPath(
      sparklePath,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(376, 82),
          const Offset(436, 142),
          _sparkleStops,
        ),
    );
    canvas.drawCircle(
      const Offset(406, 112),
      3.5,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  }

  static Path _buildSquirclePath(
    double min,
    double max,
    double c1,
    double c2,
  ) {
    final curveOffset = c1 - min;
    final innerStart = min + curveOffset * 0.275;
    final innerEnd = max - curveOffset * 0.275;

    return Path()
      ..moveTo(c1, min)
      ..cubicTo(innerStart, min, min, innerStart, min, c1)
      ..lineTo(min, c2)
      ..cubicTo(min, innerEnd, innerStart, max, c1, max)
      ..lineTo(c2, max)
      ..cubicTo(innerEnd, max, max, innerEnd, max, c2)
      ..lineTo(max, c1)
      ..cubicTo(max, innerStart, innerEnd, min, c2, min)
      ..close();
  }

  static Path _buildLetterPath() {
    return Path()
      ..moveTo(142, 110)
      ..cubicTo(142, 96, 154, 90, 172, 90)
      ..cubicTo(190, 90, 202, 98, 202, 116)
      ..lineTo(202, 260)
      ..cubicTo(226, 232, 260, 196, 296, 168)
      ..cubicTo(316, 152, 336, 142, 356, 142)
      ..cubicTo(374, 142, 386, 154, 386, 172)
      ..cubicTo(386, 188, 372, 202, 350, 220)
      ..lineTo(264, 286)
      ..lineTo(354, 382)
      ..cubicTo(372, 400, 388, 410, 404, 410)
      ..lineTo(404, 424)
      ..cubicTo(392, 428, 376, 430, 360, 430)
      ..cubicTo(334, 430, 314, 416, 296, 394)
      ..lineTo(232, 312)
      ..lineTo(202, 340)
      ..lineTo(202, 396)
      ..cubicTo(202, 414, 212, 422, 230, 422)
      ..lineTo(230, 428)
      ..lineTo(136, 428)
      ..lineTo(136, 422)
      ..cubicTo(154, 422, 164, 414, 164, 396)
      ..lineTo(164, 126)
      ..cubicTo(164, 116, 154, 110, 142, 110)
      ..close();
  }

  static Path _buildSparklePath() {
    return Path()
      ..moveTo(406, 82)
      ..quadraticBezierTo(406, 112, 436, 112)
      ..quadraticBezierTo(406, 112, 406, 142)
      ..quadraticBezierTo(406, 112, 376, 112)
      ..quadraticBezierTo(406, 112, 406, 82)
      ..close();
  }

  @override
  bool shouldRepaint(KeoLogoPainter oldDelegate) =>
      oldDelegate.withBackground != withBackground ||
      oldDelegate.variant != variant ||
      oldDelegate.includeTileShadow != includeTileShadow;
}
