import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/camera_home_state.dart';
import '../camera_device_helper.dart';

class CameraIdleView extends StatelessWidget {
  const CameraIdleView({
    required this.state,
    required this.cameraController,
    required this.isCameraReady,
    required this.isCameraMode,
    required this.isFlashOn,
    required this.isCapturing,
    required this.onToggleFlash,
    required this.onToggleCameraMode,
    required this.onFlipCamera,
    required this.onCycleSampleScene,
    required this.onCapturePressed,
    required this.onPickGalleryPressed,
    required this.onResumeDraftPressed,
    required this.onOpenFeedPressed,
    required this.onOpenFriendsPressed,
    required this.onOpenDestinationPressed,
    super.key,
  });

  final CameraHomeState state;
  final CameraController? cameraController;
  final bool isCameraReady;
  final bool isCameraMode;
  final bool isFlashOn;
  final bool isCapturing;
  final VoidCallback onToggleFlash;
  final VoidCallback onToggleCameraMode;
  final VoidCallback onFlipCamera;
  final VoidCallback onCycleSampleScene;
  final VoidCallback onCapturePressed;
  final VoidCallback onPickGalleryPressed;
  final VoidCallback onResumeDraftPressed;
  final VoidCallback onOpenFeedPressed;
  final VoidCallback onOpenFriendsPressed;
  final VoidCallback onOpenDestinationPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final recentPhoto = state.feed.isNotEmpty ? state.feed.first : null;
    final roomLabel = _resolveRoomLabel(state);

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) < -320) {
          onOpenFeedPressed();
        }
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Dimens.d16.responsive(),
          Dimens.d8.responsive(),
          Dimens.d16.responsive(),
          Dimens.d120.responsive(),
        ),
        child: Column(
          children: [
            _buildTopRow(context, roomLabel),
            SizedBox(height: Dimens.d12.responsive()),
            _buildViewfinder(context, colors),
            SizedBox(height: Dimens.d20.responsive()),
            _buildShutterRow(context, colors, recentPhoto?.url),
            SizedBox(height: Dimens.d14.responsive()),
            _buildSourceChipsRow(),
            if (state.draft != null) ...[
              SizedBox(height: Dimens.d10.responsive()),
              AppButton(
                label: 'Tiếp tục ảnh nháp (${state.draft!.caption.isEmpty ? 'Chưa có chú thích' : state.draft!.caption})',
                variant: AppButtonVariant.soft,
                size: AppButtonSize.small,
                leadingIcon: KeoIconType.edit,
                onPressed: onResumeDraftPressed,
              ),
            ],
            SizedBox(height: Dimens.d16.responsive()),
            AppButton(
              label: state.feed.isEmpty
                  ? 'Xem khoảnh khắc'
                  : 'Xem khoảnh khắc (${state.feed.length})',
              variant: AppButtonVariant.outline,
              leadingIcon: KeoIconType.gallery,
              trailingIcon: KeoIconType.arrow,
              onPressed: onOpenFeedPressed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRow(
    BuildContext context,
    String? roomLabel,
  ) {
    final friendCount = state.friends.length;
    final pendingCount = state.friendRequests.incoming.length;

    return Row(
      children: [
        KeoFriendsPill(
          label: pendingCount > 0
              ? '$friendCount bạn · $pendingCount lời mời'
              : '$friendCount bạn bè',
          onPressed: onOpenFriendsPressed,
        ),
        const Spacer(),
        GestureDetector(
          onTap: onOpenDestinationPressed,
          child: AppPill(
            label: roomLabel ?? 'Nơi đăng: Riêng tư',
            tone: roomLabel != null ? AppPillTone.green : AppPillTone.neutral,
            leadingIcon: roomLabel != null ? KeoIconType.rooms : KeoIconType.lock,
          ),
        ),
      ],
    );
  }

  Widget _buildViewfinder(BuildContext context, AppColors colors) {
    final showLiveCamera = isCameraMode && isCameraReady && cameraController != null;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimens.d28.responsive()),
          border: Border.all(
            color: colors.lineColor,
            width: Dimens.d1.responsive(),
          ),
          color: colors.surfaceWhite,
          boxShadow: [
            BoxShadow(
              color: colors.shadowColor,
              blurRadius: Dimens.d24.responsive(),
              offset: Offset(0, Dimens.d10.responsive()),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (showLiveCamera)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: cameraController!.value.previewSize?.height ?? 100,
                  height: cameraController!.value.previewSize?.width ?? 100,
                  child: CameraPreview(cameraController!),
                ),
              )
            else
              CameraSampleArt(scene: state.sampleScene),
            Positioned(
              left: Dimens.d12.responsive(),
              right: Dimens.d12.responsive(),
              top: Dimens.d12.responsive(),
              child: Row(
                children: [
                  AppIconButton(
                    icon: KeoIconType.bolt,
                    variant: AppIconButtonVariant.darkOverlay,
                    size: Dimens.d36.responsive(),
                    tooltip: isFlashOn ? 'Tắt flash' : 'Bật flash',
                    onPressed: showLiveCamera ? onToggleFlash : null,
                  ),
                  const Spacer(),
                  AppPill(
                    label: showLiveCamera
                        ? 'Camera trực tiếp'
                        : 'Khung mẫu · ${state.sampleScene.label}',
                    tone: AppPillTone.darkOverlay,
                  ),
                ],
              ),
            ),
            Positioned(
              left: Dimens.d12.responsive(),
              right: Dimens.d12.responsive(),
              bottom: Dimens.d12.responsive(),
              child: const Center(
                child: AppPill(
                  label: 'Vuốt trái để xem khoảnh khắc',
                  tone: AppPillTone.darkOverlay,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShutterRow(
    BuildContext context,
    AppColors colors,
    String? recentPhotoUrl,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        GestureDetector(
          onTap: onOpenFeedPressed,
          child: Transform.rotate(
            angle: -8 * math.pi / 180,
            child: Container(
              width: Dimens.d52.responsive(),
              height: Dimens.d52.responsive(),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimens.d14.responsive()),
                border: Border.all(
                  color: colors.paperColor,
                  width: Dimens.d2.responsive(),
                ),
                color: colors.surfaceWhite,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadowColor,
                    blurRadius: Dimens.d10.responsive(),
                    offset: Offset(0, Dimens.d4.responsive()),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: recentPhotoUrl != null && recentPhotoUrl.isNotEmpty
                  ? Image.network(
                      recentPhotoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: KeoIcon(
                          KeoIconType.gallery,
                          size: Dimens.d20.responsive(),
                          color: colors.tertiaryTextColor,
                        ),
                      ),
                    )
                  : Center(
                      child: KeoIcon(
                        KeoIconType.gallery,
                        size: Dimens.d20.responsive(),
                        color: colors.tertiaryTextColor,
                      ),
                    ),
            ),
          ),
        ),
        GestureDetector(
          onTap: isCapturing ? null : onCapturePressed,
          child: Container(
            width: Dimens.d96.responsive(),
            height: Dimens.d96.responsive(),
            padding: EdgeInsets.all(Dimens.d6.responsive()),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.primaryColor,
                width: Dimens.d4.responsive(),
              ),
              color: colors.paperColor,
              boxShadow: [
                BoxShadow(
                  color: colors.primaryColor.withValues(alpha: 0.25),
                  blurRadius: Dimens.d16.responsive(),
                  offset: Offset(0, Dimens.d6.responsive()),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCapturing ? colors.tertiaryTextColor : colors.primaryColor,
              ),
              child: Center(
                child: isCapturing
                    ? SizedBox(
                        width: Dimens.d24.responsive(),
                        height: Dimens.d24.responsive(),
                        child: CircularProgressIndicator(
                          strokeWidth: Dimens.d2.responsive(),
                          color: colors.paperColor,
                        ),
                      )
                    : KeoIcon(
                        KeoIconType.camera,
                        size: Dimens.d32.responsive(),
                        color: colors.paperColor,
                      ),
              ),
            ),
          ),
        ),
        AppIconButton(
          icon: KeoIconType.refresh,
          variant: AppIconButtonVariant.surface,
          size: Dimens.d52.responsive(),
          tooltip: isCameraMode && isCameraReady ? 'Đổi camera' : 'Đổi cảnh mẫu',
          onPressed: isCameraMode && isCameraReady ? onFlipCamera : onCycleSampleScene,
        ),
      ],
    );
  }

  Widget _buildSourceChipsRow() {
    return Wrap(
      spacing: Dimens.d8.responsive(),
      runSpacing: Dimens.d8.responsive(),
      alignment: WrapAlignment.center,
      children: [
        AppButton(
          label: isCameraMode ? 'Dùng khung mẫu' : 'Dùng camera',
          variant: AppButtonVariant.soft,
          size: AppButtonSize.small,
          leadingIcon: KeoIconType.camera,
          onPressed: onToggleCameraMode,
        ),
        AppButton(
          label: 'Thư viện',
          variant: AppButtonVariant.outline,
          size: AppButtonSize.small,
          leadingIcon: KeoIconType.gallery,
          onPressed: onPickGalleryPressed,
        ),
        if (!isCameraMode || !isCameraReady)
          AppButton(
            label: 'Đổi cảnh',
            variant: AppButtonVariant.outline,
            size: AppButtonSize.small,
            leadingIcon: KeoIconType.sun,
            onPressed: onCycleSampleScene,
          ),
      ],
    );
  }

  String? _resolveRoomLabel(CameraHomeState state) {
    final roomId = state.draft?.roomId;
    if (roomId == null || roomId.isEmpty) {
      return null;
    }

    for (final room in state.myRooms) {
      if (room.roomId == roomId) {
        return room.name;
      }
    }

    return 'Phòng đã chọn';
  }
}
