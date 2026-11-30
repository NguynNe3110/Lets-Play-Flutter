import 'dart:io';
import 'dart:ui' as ui;

import 'package:app/resource/styles/app_palette.dart';
import 'package:app/shared_view/brand/keo_brand.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('brand mark renders and can export native assets', (tester) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const KeoLogoPainter().paint(canvas, const Size.square(100));
    recorder.endRecording().dispose();

    if (!const bool.fromEnvironment('EXPORT_BRAND_ASSETS')) return;
    await tester.runAsync(() async {
      final assets = [
        ('keo_app_icon', 1024, true, AppPalette.ivory),
        ('keo_icon_foreground', 1024, false, AppPalette.ivory),
        ('keo_splash', 1152, false, AppPalette.green300),
        ('keo_splash_dark', 1152, false, AppPalette.ivory),
      ];
      for (final (name, dimension, background, ink) in assets) {
        final picture = ui.PictureRecorder();
        final surface = Canvas(picture);
        if (background) surface.drawColor(AppPalette.green300, BlendMode.src);
        KeoLogoPainter(background: null, ink: ink).paint(
          surface, Size.square(dimension.toDouble()),
        );
        final recording = picture.endRecording();
        final image = await recording.toImage(dimension, dimension);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('assets/images/brand/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
        recording.dispose();
      }
    });
  });
}
