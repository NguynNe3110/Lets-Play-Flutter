import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app.dart';

abstract class CameraControllerHandle {
  bool get isInitialized;
  Size? get previewSize;
  FlashMode get flashMode;
  Future<void> initialize();
  Future<void> setFlashMode(FlashMode mode);
  Future<Uint8List> takePictureBytes();
  Widget buildPreview();
  Future<void> dispose();
}

class RealCameraControllerHandle implements CameraControllerHandle {
  RealCameraControllerHandle(CameraDescription description)
      : _controller = CameraController(
          description,
          ResolutionPreset.high,
          enableAudio: false,
        );

  final CameraController _controller;

  @override
  bool get isInitialized => _controller.value.isInitialized;

  @override
  Size? get previewSize => _controller.value.previewSize;

  @override
  FlashMode get flashMode => _controller.value.flashMode;

  @override
  Future<void> initialize() => _controller.initialize();

  @override
  Future<void> setFlashMode(FlashMode mode) => _controller.setFlashMode(mode);

  @override
  Future<Uint8List> takePictureBytes() async {
    final file = await _controller.takePicture();

    return file.readAsBytes();
  }

  @override
  Widget buildPreview() => CameraPreview(_controller);

  @override
  Future<void> dispose() => _controller.dispose();
}

enum CameraSampleScene {
  cafe('Cà phê sáng'),
  forest('Đồi thông'),
  sea('Biển chiều'),
  food('Bữa tối'),
  city('Phố lên đèn'),
  window('Khung cửa sổ');

  const CameraSampleScene(this.label);

  final String label;

  CameraSampleScene next() {
    const values = CameraSampleScene.values;

    return values[(index + 1) % values.length];
  }
}

class CameraSampleArt extends StatelessWidget {
  const CameraSampleArt({
    required this.scene,
    super.key,
  });

  final CameraSampleScene scene;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final palette = colors.avatarPalette;
    final primaryTint = palette.isNotEmpty ? palette[scene.index % palette.length] : colors.paleGreenColor;
    final secondaryTint = palette.length > 1
        ? palette[(scene.index + 2) % palette.length]
        : colors.peachColor;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryTint,
            secondaryTint,
            colors.paleGreenColor,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -Dimens.d40.responsive(),
            top: -Dimens.d30.responsive(),
            child: Container(
              width: Dimens.d200.responsive(),
              height: Dimens.d200.responsive(),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.paperColor.withValues(alpha: 0.35),
              ),
            ),
          ),
          Positioned(
            left: -Dimens.d30.responsive(),
            bottom: -Dimens.d50.responsive(),
            child: Container(
              width: Dimens.d240.responsive(),
              height: Dimens.d180.responsive(),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimens.d90.responsive()),
                color: colors.primaryColor.withValues(alpha: 0.18),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                KeoIcon(
                  KeoIconType.leaf,
                  size: Dimens.d48.responsive(),
                  color: colors.primaryDarkColor.withValues(alpha: 0.55),
                ),
                SizedBox(height: Dimens.d8.responsive()),
                Text(
                  scene.label,
                  style: AppTextStyles.subStrong(
                    color: colors.primaryDarkColor.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CameraDeviceHelper {
  CameraDeviceHelper({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  Future<List<CameraDescription>> getAvailableCameras() async {
    try {
      return await availableCameras();
    } catch (_) {
      return const [];
    }
  }

  CameraControllerHandle createController(CameraDescription description) =>
      RealCameraControllerHandle(description);

  Future<Uint8List?> pickFromGallery() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1440,
        maxHeight: 1440,
        imageQuality: 85,
      );
      if (file == null) {
        return null;
      }

      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List> renderSampleScenePng(
    CameraSampleScene scene,
    AppColors colors,
  ) async {
    const size = 800.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));
    final palette = colors.avatarPalette;
    final baseColor = palette.isNotEmpty
        ? palette[scene.index % palette.length]
        : colors.paleGreenColor;
    final accentColor = palette.length > 1
        ? palette[(scene.index + 2) % palette.length]
        : colors.peachColor;

    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(size, size),
        [baseColor, accentColor, colors.paleGreenColor],
        [0.0, 0.55, 1.0],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, size, size), bgPaint);

    final sunPaint = Paint()..color = colors.paperColor.withValues(alpha: 0.45);
    canvas.drawCircle(const Offset(580, 190), 92, sunPaint);

    final hillPaint = Paint()..color = colors.primaryColor.withValues(alpha: 0.25);
    final hillPath = Path()
      ..moveTo(0, 560)
      ..quadraticBezierTo(240, 420, 480, 520)
      ..quadraticBezierTo(650, 590, 800, 480)
      ..lineTo(800, 800)
      ..lineTo(0, 800)
      ..close();
    canvas.drawPath(hillPath, hillPaint);

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    if (byteData == null) {
      return Uint8List(0);
    }

    return byteData.buffer.asUint8List();
  }
}
