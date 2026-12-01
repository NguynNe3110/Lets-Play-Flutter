import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app/shared_view/brand/keo_brand.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ui.Image> _renderVariant(KeoLogoVariant variant, int dimension) async {
  final picture = ui.PictureRecorder();
  final surface = Canvas(picture);
  KeoLogoPainter(variant: variant).paint(
    surface,
    Size.square(dimension.toDouble()),
  );
  final recording = picture.endRecording();
  final image = await recording.toImage(dimension, dimension);
  recording.dispose();
  return image;
}

void main() {
  testWidgets('brand mark renders, keeps adaptive safe zone, and can export native assets',
      (tester) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const KeoLogoPainter().paint(canvas, const Size.square(100));
    recorder.endRecording().dispose();

    await tester.runAsync(() async {
      // Verify adaptive foreground stays inside Android's 66/108dp safe circle.
      const checkSize = 256;
      final fgImage = await _renderVariant(KeoLogoVariant.adaptiveForeground, checkSize);
      final fgBytes = await fgImage.toByteData(format: ui.ImageByteFormat.rawRgba);
      fgImage.dispose();
      final fgData = fgBytes!.buffer.asUint8List();
      const center = checkSize / 2;
      const safeRadius = checkSize * (33 / 108);
      for (var y = 0; y < checkSize; y++) {
        for (var x = 0; x < checkSize; x++) {
          final alpha = fgData[(y * checkSize + x) * 4 + 3];
          if (alpha > 8) {
            final dist = math.sqrt(math.pow(x - center, 2) + math.pow(y - center, 2));
            expect(
              dist,
              lessThanOrEqualTo(safeRadius + 2),
              reason: 'Pixel ($x,$y) exceeded adaptive safe circle',
            );
          }
        }
      }

      // Verify full-bleed launcher icon has zero transparent pixels for iOS.
      final launcherImage = await _renderVariant(KeoLogoVariant.fullBleedLauncher, 128);
      final launcherBytes = await launcherImage.toByteData(format: ui.ImageByteFormat.rawRgba);
      launcherImage.dispose();
      final launcherData = launcherBytes!.buffer.asUint8List();
      for (var i = 3; i < launcherData.length; i += 4) {
        expect(launcherData[i], 255);
      }

      if (!const bool.fromEnvironment('EXPORT_BRAND_ASSETS')) {
        return;
      }

      final assets = [
        ('assets/images/brand/keo_app_icon.png', 1024, KeoLogoVariant.fullBleedLauncher),
        ('assets/images/ios_app_icon.png', 1024, KeoLogoVariant.fullBleedLauncher),
        ('assets/images/brand/keo_icon_foreground.png', 1024, KeoLogoVariant.adaptiveForeground),
        ('assets/images/brand/keo_splash.png', 1152, KeoLogoVariant.splash),
        ('assets/images/brand/keo_splash_dark.png', 1152, KeoLogoVariant.splash),
      ];
      for (final (path, dimension, variant) in assets) {
        final image = await _renderVariant(variant, dimension);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File(path);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      }
    });
  });
}
