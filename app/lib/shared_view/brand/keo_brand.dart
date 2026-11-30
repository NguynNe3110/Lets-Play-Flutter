import 'package:flutter/material.dart';

import '../../resource/styles/app_colors.dart';
import '../../resource/styles/app_palette.dart';

class AppBrand {
  const AppBrand._();
  static const name = 'Kèo';
  static const tagline = 'Có nhau là có kèo.';
}

/// Two interlocking paths: a shared plan and the memories that follow it.
class KeoBrandMark extends StatelessWidget {
  const KeoBrandMark({this.size = 56, this.withBackground = true, super.key});
  final double size;
  final bool withBackground;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      image: true,
      label: 'Logo ${AppBrand.name}',
      child: CustomPaint(
        size: Size.square(size),
        painter: KeoLogoPainter(
          background: withBackground ? colors.primaryColor : null,
          ink: withBackground ? colors.onPrimaryColor : colors.primaryColor,
          accent: colors.orangeColor,
        ),
      ),
    );
  }
}

/// The same vector geometry is rasterized for native splash and launcher assets.
class KeoLogoPainter extends CustomPainter {
  const KeoLogoPainter({
    this.background = AppPalette.green300,
    this.ink = AppPalette.ivory,
    this.accent = AppPalette.orange250,
  });
  final Color? background;
  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    if (background != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 100, 100), const Radius.circular(25)),
        Paint()..color = background!,
      );
    }
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Path()
      ..moveTo(50, 35)
      ..lineTo(36, 35)
      ..quadraticBezierTo(22, 35, 22, 49)
      ..lineTo(22, 63)
      ..quadraticBezierTo(22, 77, 36, 77)
      ..lineTo(50, 77)
      ..quadraticBezierTo(64, 77, 64, 63)
      ..lineTo(64, 56), stroke);
    canvas.drawPath(Path()
      ..moveTo(50, 65)
      ..lineTo(64, 65)
      ..quadraticBezierTo(78, 65, 78, 51)
      ..lineTo(78, 37)
      ..quadraticBezierTo(78, 23, 64, 23)
      ..lineTo(50, 23)
      ..quadraticBezierTo(36, 23, 36, 37)
      ..lineTo(36, 44), stroke);
    canvas.drawCircle(const Offset(50, 50), 5, Paint()..color = accent);
    canvas.restore();
  }

  @override
  bool shouldRepaint(KeoLogoPainter oldDelegate) =>
      oldDelegate.background != background || oldDelegate.ink != ink || oldDelegate.accent != accent;
}
