import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app.dart';
import '../bloc/camera_home_state.dart';
import '../camera_device_helper.dart';
import 'capture_recipient_strip.dart';

class CameraIdleView extends StatefulWidget {
  const CameraIdleView({
    required this.state,
    required this.cameraController,
    required this.isCameraReady,
    required this.isCameraMode,
    required this.isFlashOn,
    required this.isCapturing,
    required this.onToggleFlash,
    required this.onFlipCamera,
    required this.onCycleSampleScene,
    required this.onCapturePressed,
    required this.onPickGalleryPressed,
    required this.onOpenFeedPressed,
    required this.onOpenDestinationPressed,
    required this.onResumeDraftPressed,
    required this.onCaptionChanged,
    required this.onRetakePressed,
    required this.onSendPressed,
    required this.onQuickFriendToggled,
    required this.onAllFriendsToggled,
    required this.onRoomToggled,
    this.onRetryCameraPressed,
    this.onAddFriendTap,
    super.key,
  });

  final CameraHomeState state;
  final CameraControllerHandle? cameraController;
  final bool isCameraReady;
  final bool isCameraMode;
  final bool isFlashOn;
  final bool isCapturing;
  final VoidCallback onToggleFlash;
  final VoidCallback onFlipCamera;
  final VoidCallback onCycleSampleScene;
  final VoidCallback onCapturePressed;
  final VoidCallback onPickGalleryPressed;
  final VoidCallback onOpenFeedPressed;
  final VoidCallback onOpenDestinationPressed;
  final VoidCallback onResumeDraftPressed;
  final ValueChanged<String> onCaptionChanged;
  final VoidCallback onRetakePressed;
  final VoidCallback onSendPressed;
  final ValueChanged<String> onQuickFriendToggled;
  final VoidCallback onAllFriendsToggled;
  final ValueChanged<String> onRoomToggled;
  final VoidCallback? onRetryCameraPressed;
  final VoidCallback? onAddFriendTap;

  @override
  State<CameraIdleView> createState() => _CameraIdleViewState();
}

class _CameraIdleViewState extends State<CameraIdleView> {
  late final TextEditingController _captionController;
  late final FocusNode _captionFocusNode;
  bool _isEditingCaption = false;
  double _dragDx = 0;

  @override
  void initState() {
    super.initState();
    _captionController = TextEditingController(text: widget.state.draft?.caption ?? '');
    _captionFocusNode = FocusNode()..addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant CameraIdleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextDraft = widget.state.draft;
    if (nextDraft == null || oldWidget.state.viewMode != widget.state.viewMode) {
      if (_isEditingCaption) {
        _isEditingCaption = false;
      }
      final nextText = nextDraft?.caption ?? '';
      if (_captionController.text != nextText) {
        _captionController.text = nextText;
        _captionController.selection = TextSelection.collapsed(offset: nextText.length);
      }

      return;
    }

    if (!_captionFocusNode.hasFocus && _captionController.text != nextDraft.caption) {
      _captionController.text = nextDraft.caption;
      _captionController.selection = TextSelection.collapsed(offset: nextDraft.caption.length);
    }
  }

  @override
  void dispose() {
    _captionFocusNode
      ..removeListener(_handleFocusChanged)
      ..dispose();
    _captionController.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (!_captionFocusNode.hasFocus && _isEditingCaption && mounted) {
      setState(() {
        _isEditingCaption = false;
      });
    }
  }

  void _startEditingCaption() {
    final draft = widget.state.draft;
    if (draft == null || widget.state.isUploading || draft.unknownResult) {
      return;
    }
    setState(() {
      _isEditingCaption = true;
    });
  }

  void _finishEditingCaption() {
    _captionFocusNode.unfocus();
    if (_isEditingCaption && mounted) {
      setState(() {
        _isEditingCaption = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final draft = widget.state.draft;
    final isPreviewing =
        widget.state.viewMode == CameraHomeViewMode.capturePreview && draft != null;
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final recentPhoto = widget.state.feed.isNotEmpty ? widget.state.feed.first : null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: isPreviewing
          ? null
          : (details) {
              setState(() {
                _dragDx = (_dragDx + details.delta.dx).clamp(-160.0, 40.0);
              });
            },
      onHorizontalDragEnd: isPreviewing
          ? null
          : (details) {
              final moved = _dragDx;
              setState(() {
                _dragDx = 0;
              });
              if (moved < -48 || (details.primaryVelocity ?? 0) < -280) {
                widget.onOpenFeedPressed();
              }
            },
      onHorizontalDragCancel: isPreviewing
          ? null
          : () {
              if (_dragDx != 0) {
                setState(() {
                  _dragDx = 0;
                });
              }
            },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final topPad = Dimens.d8.responsive();
          final bottomReserve = isKeyboardOpen
              ? Dimens.d12.responsive()
              : FloatingBottomNav.dockReservedHeight(context) + Dimens.d8.responsive();
          final showControls = !(isKeyboardOpen && _isEditingCaption);
          final isCompactHeight = constraints.maxHeight < 520;
          final stageGap = isCompactHeight ? Dimens.d10.responsive() : Dimens.d20.responsive();
          final shutterSize =
              isCompactHeight ? Dimens.d76.responsive() : Dimens.d96.responsive();
          final secondaryReserve =
              CaptureRecipientStrip.heightOf(context) + Dimens.d12.responsive();
          final controlsReserve = showControls ? (stageGap + shutterSize + secondaryReserve) : 0.0;

          final availHeight = math.max(0.0, constraints.maxHeight - topPad - bottomReserve);
          final stageHeight = math.max(
            0.0,
            math.min(constraints.maxWidth, availHeight - controlsReserve),
          );

          final stageTransform = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..translateByDouble(_dragDx * 0.35, 0, 0, 1)
            ..rotateY((_dragDx / 600).clamp(-0.18, 0.06));

          return Padding(
            padding: EdgeInsets.fromLTRB(
              0,
              topPad,
              0,
              bottomReserve,
            ),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: _dragDx == 0 ? const Duration(milliseconds: 180) : Duration.zero,
                  curve: Curves.easeOutCubic,
                  transform: stageTransform,
                  transformAlignment: Alignment.center,
                  child: SizedBox(
                    key: const ValueKey('camera-photo-stage'),
                    width: constraints.maxWidth,
                    height: stageHeight,
                    child: isPreviewing
                        ? _buildPreviewStage(context, colors, draft)
                        : _buildCameraStage(context, colors),
                  ),
                ),
                if (showControls) ...[
                  SizedBox(height: stageGap),
                  if (isPreviewing)
                    _buildPreviewControlsRow(context, colors, shutterSize)
                  else
                    _buildShutterRow(context, colors, shutterSize, recentPhoto?.url),
                  if (isPreviewing) ...[
                    SizedBox(height: Dimens.d12.responsive()),
                    _buildQuickRecipientStrip(draft),
                  ] else
                    SizedBox(
                      height: secondaryReserve,
                      child: draft != null
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.only(top: Dimens.d10.responsive()),
                                child: AppButton(
                                  label:
                                      'Tiếp tục ảnh nháp (${draft.caption.isEmpty ? 'Chưa có chú thích' : draft.caption})',
                                  variant: AppButtonVariant.soft,
                                  size: AppButtonSize.small,
                                  leadingIcon: KeoIconType.edit,
                                  onPressed: widget.onResumeDraftPressed,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCameraStage(BuildContext context, AppColors colors) {
    final controller = widget.cameraController;
    final showLiveCamera = widget.isCameraMode &&
        widget.isCameraReady &&
        controller != null &&
        controller.isInitialized;

    return Container(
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
                width: controller.previewSize?.height ?? 100,
                height: controller.previewSize?.width ?? 100,
                child: controller.buildPreview(),
              ),
            )
          else
            CameraSampleArt(scene: widget.state.sampleScene),
          Positioned(
            left: Dimens.d12.responsive(),
            right: Dimens.d12.responsive(),
            top: Dimens.d12.responsive(),
            child: Row(
              children: [
                Semantics(
                  toggled: widget.isFlashOn,
                  child: AppIconButton(
                    icon: KeoIconType.bolt,
                    variant: widget.isFlashOn
                        ? AppIconButtonVariant.pale
                        : AppIconButtonVariant.darkOverlay,
                    size: Dimens.d36.responsive(),
                    tooltip: widget.isFlashOn ? 'Tắt flash' : 'Bật flash',
                    onPressed: showLiveCamera ? widget.onToggleFlash : null,
                  ),
                ),
                const Spacer(),
                if (!showLiveCamera)
                  Flexible(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.onRetryCameraPressed,
                        borderRadius: BorderRadius.circular(Dimens.d20.responsive()),
                        child: AppPill(
                          label: 'Bật camera · ${widget.state.sampleScene.label}',
                          tone: AppPillTone.darkOverlay,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: Dimens.d12.responsive(),
            right: Dimens.d12.responsive(),
            bottom: Dimens.d12.responsive(),
            child: const IgnorePointer(
              child: Center(
                child: AppPill(
                  label: 'Vuốt trái để xem khoảnh khắc',
                  tone: AppPillTone.darkOverlay,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewStage(
    BuildContext context,
    AppColors colors,
    CaptureDraftState draft,
  ) {
    final hasError = widget.state.publishErrorMessage.isNotEmpty;
    final statusText = hasError
        ? widget.state.publishErrorMessage
        : widget.state.uploadStatusMessage;
    final captionText = draft.caption.trim();

    return Container(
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
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.state.isUploading ? null : _startEditingCaption,
            child: Image.memory(
              draft.bytes,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
            ),
          ),
          if (statusText.isNotEmpty)
            Positioned(
              left: Dimens.d12.responsive(),
              right: Dimens.d12.responsive(),
              top: Dimens.d12.responsive(),
              child: Center(
                child: AppPill(
                  label: statusText,
                  tone: hasError ? AppPillTone.orange : AppPillTone.darkOverlay,
                ),
              ),
            ),
          Positioned(
            left: Dimens.d14.responsive(),
            right: Dimens.d14.responsive(),
            bottom: Dimens.d14.responsive(),
            child: _isEditingCaption
                ? Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimens.d14.responsive(),
                      vertical: Dimens.d6.responsive(),
                    ),
                    decoration: BoxDecoration(
                      color: colors.photoOverlayColor,
                      borderRadius: BorderRadius.circular(Dimens.d20.responsive()),
                    ),
                    child: TextField(
                      controller: _captionController,
                      focusNode: _captionFocusNode,
                      autofocus: true,
                      maxLength: 280,
                      minLines: 1,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      textInputAction: TextInputAction.done,
                      style: AppTextStyles.body(color: colors.onPrimaryColor),
                      cursorColor: colors.onPrimaryColor,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        counterText: '',
                        hintText: 'Thêm tiêu đề…',
                        hintStyle: AppTextStyles.body(
                          color: colors.onPrimaryColor.withValues(alpha: 0.72),
                        ),
                      ),
                      onChanged: widget.onCaptionChanged,
                      onSubmitted: (_) => _finishEditingCaption(),
                      onTapOutside: (_) => _finishEditingCaption(),
                    ),
                  )
                : Center(
                    child: Material(
                      color: colors.photoOverlayColor,
                      borderRadius: BorderRadius.circular(Dimens.d20.responsive()),
                      child: InkWell(
                        onTap: widget.state.isUploading ? null : _startEditingCaption,
                        borderRadius: BorderRadius.circular(Dimens.d20.responsive()),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: Dimens.d14.responsive(),
                            vertical: Dimens.d8.responsive(),
                          ),
                          child: captionText.isEmpty
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    KeoIcon(
                                      KeoIconType.edit,
                                      size: Dimens.d14.responsive(),
                                      color: colors.onPrimaryColor,
                                    ),
                                    SizedBox(width: Dimens.d6.responsive()),
                                    Text(
                                      'Thêm tiêu đề…',
                                      style: AppTextStyles.subStrong(
                                        color: colors.onPrimaryColor,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  captionText,
                                  style: AppTextStyles.bodyStrong(
                                    color: colors.onPrimaryColor,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildShutterRow(
    BuildContext context,
    AppColors colors,
    double shutterSize,
    String? recentPhotoUrl,
  ) {
    final showLiveCamera = widget.isCameraMode && widget.isCameraReady;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Semantics(
          button: true,
          label: 'Chọn ảnh từ thư viện',
          child: GestureDetector(
            onTap: widget.onPickGalleryPressed,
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
        ),
        Semantics(
          button: true,
          label: 'Chụp ảnh',
          child: GestureDetector(
            onTap: widget.isCapturing ? null : widget.onCapturePressed,
            child: Container(
              width: shutterSize,
              height: shutterSize,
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
                  color: widget.isCapturing ? colors.tertiaryTextColor : colors.primaryColor,
                ),
                child: Center(
                  child: widget.isCapturing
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
        ),
        AppIconButton(
          icon: KeoIconType.refresh,
          variant: AppIconButtonVariant.surface,
          size: Dimens.d52.responsive(),
          tooltip: showLiveCamera ? 'Đổi camera' : 'Đổi cảnh mẫu',
          onPressed: showLiveCamera ? widget.onFlipCamera : widget.onCycleSampleScene,
        ),
      ],
    );
  }

  Widget _buildPreviewControlsRow(
    BuildContext context,
    AppColors colors,
    double shutterSize,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        AppIconButton(
          icon: KeoIconType.close,
          variant: AppIconButtonVariant.surface,
          size: Dimens.d52.responsive(),
          tooltip: 'Chụp lại',
          onPressed: widget.state.isUploading ? null : widget.onRetakePressed,
        ),
        Semantics(
          button: true,
          label: 'Gửi ảnh',
          child: GestureDetector(
            onTap: widget.state.isUploading ? null : widget.onSendPressed,
            child: Container(
              width: shutterSize,
              height: shutterSize,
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
                  color: widget.state.isUploading ? colors.tertiaryTextColor : colors.primaryColor,
                ),
                child: Center(
                  child: widget.state.isUploading
                      ? SizedBox(
                          width: Dimens.d24.responsive(),
                          height: Dimens.d24.responsive(),
                          child: CircularProgressIndicator(
                            strokeWidth: Dimens.d2.responsive(),
                            color: colors.onPrimaryColor,
                          ),
                        )
                      : KeoIcon(
                          widget.state.publishErrorMessage.isNotEmpty
                              ? KeoIconType.refresh
                              : KeoIconType.send,
                          size: Dimens.d28.responsive(),
                          color: colors.onPrimaryColor,
                        ),
                ),
              ),
            ),
          ),
        ),
        AppIconButton(
          icon: KeoIconType.users,
          variant: AppIconButtonVariant.surface,
          size: Dimens.d52.responsive(),
          tooltip: 'Chọn nơi đăng',
          onPressed: widget.state.isUploading ? null : widget.onOpenDestinationPressed,
        ),
      ],
    );
  }

  Widget _buildQuickRecipientStrip(CaptureDraftState draft) {
    return CaptureRecipientStrip(
      draft: draft,
      friends: widget.state.friends,
      rooms: widget.state.myRooms,
      isEnabled: !widget.state.isUploading && !draft.unknownResult,
      onAllFriendsToggled: widget.onAllFriendsToggled,
      onFriendToggled: widget.onQuickFriendToggled,
      onRoomToggled: widget.onRoomToggled,
      onAddFriendTap: widget.onAddFriendTap,
    );
  }
}
