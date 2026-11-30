import 'dart:typed_data';

import 'package:auto_route/auto_route.dart';
import 'package:camera/camera.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app.dart';
import '../main/bloc/main_bloc.dart';
import '../main/bloc/main_event.dart';
import 'bloc/camera_home_bloc.dart';
import 'bloc/camera_home_event.dart';
import 'bloc/camera_home_state.dart';
import 'camera_device_helper.dart';
import 'widgets/camera_home_sheets.dart';
import 'widgets/camera_idle_view.dart';
import 'widgets/moment_spring_feed_view.dart';
import 'widgets/quick_composer_view.dart';

@RoutePage()
class CameraHomePage extends StatefulWidget {
  const CameraHomePage({super.key});

  @override
  State<CameraHomePage> createState() => _CameraHomePageState();
}

class _CameraHomePageState extends BasePageState<CameraHomePage, CameraHomeBloc> {
  final CameraDeviceHelper _cameraHelper = CameraDeviceHelper();

  List<CameraDescription> _cameras = const [];
  CameraController? _cameraController;
  int _selectedCameraIndex = 0;
  bool _isCameraMode = false;
  bool _isCameraReady = false;
  bool _isFlashOn = false;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    bloc.add(const CameraHomeInitiated());
  }

  @override
  void dispose() {
    _disposeCameraController();
    super.dispose();
  }

  Future<void> _disposeCameraController() async {
    final controller = _cameraController;
    _cameraController = null;
    if (mounted) {
      setState(() {
        _isCameraReady = false;
      });
    }
    await controller?.dispose();
  }

  Future<void> _toggleCameraMode() async {
    if (_isCameraMode) {
      setState(() {
        _isCameraMode = false;
      });
      await _disposeCameraController();

      return;
    }

    setState(() {
      _isCameraMode = true;
    });
    await _initCameraAt(_selectedCameraIndex);
  }

  Future<void> _initCameraAt(int index) async {
    if (_cameras.isEmpty) {
      _cameras = await _cameraHelper.getAvailableCameras();
    }
    if (_cameras.isEmpty) {
      if (mounted) {
        KeoToast.show(context, 'Thiết bị chưa có camera, dùng khung mẫu nhé');
        setState(() {
          _isCameraMode = false;
          _isCameraReady = false;
        });
      }

      return;
    }

    final safeIndex = index % _cameras.length;
    await _cameraController?.dispose();

    final controller = CameraController(
      _cameras[safeIndex],
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();

        return;
      }
      setState(() {
        _selectedCameraIndex = safeIndex;
        _cameraController = controller;
        _isCameraReady = true;
        _isFlashOn = false;
      });
    } catch (_) {
      await controller.dispose();
      if (mounted) {
        KeoToast.show(context, 'Không thể mở camera, dùng khung mẫu thay thế');
        setState(() {
          _isCameraMode = false;
          _isCameraReady = false;
        });
      }
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) {
      return;
    }
    await _initCameraAt(_selectedCameraIndex + 1);
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;
    if (controller == null || !_isCameraReady) {
      return;
    }

    try {
      final next = !_isFlashOn;
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) {
        setState(() {
          _isFlashOn = next;
        });
      }
    } catch (_) {
      // Ignore unsupported flash modes cleanly.
    }
  }

  Future<void> _handleCapturePressed() async {
    if (_isCapturing) {
      return;
    }
    setState(() {
      _isCapturing = true;
    });

    try {
      Uint8List bytes;
      String fileName;
      String contentType;

      if (_isCameraMode && _isCameraReady && _cameraController != null) {
        final file = await _cameraController!.takePicture();
        bytes = await file.readAsBytes();
        fileName = 'keo_${DateTime.now().millisecondsSinceEpoch}.jpg';
        contentType = 'image/jpeg';
      } else {
        final colors = AppColors.of(context);
        bytes = await _cameraHelper.renderSampleScenePng(bloc.state.sampleScene, colors);
        fileName = 'keo_sample_${bloc.state.sampleScene.name}.png';
        contentType = 'image/png';
      }

      if (!mounted || bytes.isEmpty) {
        return;
      }

      bloc.add(
        CameraDraftCaptured(
          bytes: bytes,
          fileName: fileName,
          contentType: contentType,
        ),
      );
    } catch (_) {
      if (mounted) {
        KeoToast.show(context, 'Không chụp được ảnh, thử lại nhé');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  Future<void> _handlePickGallery() async {
    final bytes = await _cameraHelper.pickFromGallery();
    if (!mounted || bytes == null || bytes.isEmpty) {
      return;
    }

    bloc.add(
      CameraDraftCaptured(
        bytes: bytes,
        fileName: 'keo_gallery_${DateTime.now().millisecondsSinceEpoch}.jpg',
        contentType: 'image/jpeg',
      ),
    );
  }

  void _notifyMainBottomNavVisibility(BuildContext context, bool isVisible) {
    try {
      context.read<MainBloc>().add(MainBottomNavVisibilityChanged(isVisible: isVisible));
    } catch (_) {
      // Standalone widget tests may mount CameraHomePage without MainBloc.
    }
  }

  void _openPrivateReply(PhotoPlacement placement) {
    navigator.push(
      AppRouteInfo.chat(
        peerUserId: placement.author.id,
        peerDisplayName: placement.author.displayName,
        peerAvatarUrl: placement.author.avatarUrl,
        referencePlacement: placement,
      ),
    );
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CameraHomeBloc, CameraHomeState>(
          listenWhen: (previous, current) => previous.viewMode != current.viewMode,
          listener: (context, state) {
            _notifyMainBottomNavVisibility(
              context,
              state.viewMode != CameraHomeViewMode.capturePreview,
            );
          },
        ),
        BlocListener<CameraHomeBloc, CameraHomeState>(
          listenWhen: (previous, current) =>
              previous.toastMessage != current.toastMessage && current.toastMessage.isNotEmpty,
          listener: (context, state) {
            KeoToast.show(context, state.toastMessage);
          },
        ),
        BlocListener<CameraHomeBloc, CameraHomeState>(
          listenWhen: (previous, current) =>
              previous.errorMessage != current.errorMessage && current.errorMessage.isNotEmpty,
          listener: (context, state) {
            KeoToast.show(context, state.errorMessage);
          },
        ),
      ],
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    final colors = AppColors.of(context);

    return BlocBuilder<CameraHomeBloc, CameraHomeState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        return CommonScaffold(
          backgroundColor: colors.backgroundColor,
          appBar: state.viewMode == CameraHomeViewMode.cameraIdle
              ? MainTabAppBar(
                  title: 'Keo',
                  subtitle: state.account != null ? state.account!.displayName : 'Chế độ khách',
                )
              : null,
          body: SafeArea(
            top: state.viewMode != CameraHomeViewMode.cameraIdle,
            bottom: false,
            child: _buildBody(context, state),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, CameraHomeState state) {
    if (state.isLoading && state.feed.isEmpty && state.draft == null) {
      return const Center(child: CircularProgressIndicator());
    }

    switch (state.viewMode) {
      case CameraHomeViewMode.cameraIdle:
        return CameraIdleView(
          state: state,
          cameraController: _cameraController,
          isCameraReady: _isCameraReady,
          isCameraMode: _isCameraMode,
          isFlashOn: _isFlashOn,
          isCapturing: _isCapturing,
          onToggleFlash: _toggleFlash,
          onToggleCameraMode: _toggleCameraMode,
          onFlipCamera: _flipCamera,
          onCycleSampleScene: () => bloc.add(const CameraSampleSceneCycled()),
          onCapturePressed: _handleCapturePressed,
          onPickGalleryPressed: _handlePickGallery,
          onResumeDraftPressed: () => bloc.add(const CameraDraftResumed()),
          onOpenFeedPressed: () => bloc.add(
            const CameraHomeViewModeChanged(mode: CameraHomeViewMode.feed),
          ),
          onOpenFriendsPressed: () => showFriendsAndRequestsSheet(
            context: context,
            bloc: bloc,
          ),
          onOpenDestinationPressed: () => showCaptureDestinationsSheet(
            context: context,
            bloc: bloc,
          ),
        );
      case CameraHomeViewMode.capturePreview:
        return QuickComposerView(
          state: state,
          onCaptionChanged: (caption) => bloc.add(CameraDraftCaptionChanged(caption: caption)),
          onRetakePressed: () => bloc.add(const CameraDraftRetakePressed()),
          onSendPressed: () => bloc.add(const CameraMomentPublished()),
          onOpenDestinationPressed: () => showCaptureDestinationsSheet(
            context: context,
            bloc: bloc,
          ),
          onQuickFriendToggled: (id) => bloc.add(
            CameraDraftQuickFriendToggled(friendAccountId: id),
          ),
          onSelectOwnerOnly: () => bloc.add(
            CameraDraftDestinationUpdated(
              personalEnabled: true,
              audienceMode: PersonalAudienceMode.owner,
              roomId: state.draft?.roomId,
            ),
          ),
          onSelectAllFriends: () => bloc.add(
            CameraDraftDestinationUpdated(
              personalEnabled: true,
              audienceMode: PersonalAudienceMode.allFriendsSnapshot,
              roomId: state.draft?.roomId,
            ),
          ),
          onKeepDraftPressed: () => bloc.add(const CameraDraftKeptPressed()),
        );
      case CameraHomeViewMode.feed:
        return MomentSpringFeedView(
          state: state,
          onBackToCamera: () => bloc.add(
            const CameraHomeViewModeChanged(mode: CameraHomeViewMode.cameraIdle),
          ),
          onOpenAuthorFilter: () => showAuthorFilterSheet(
            context: context,
            bloc: bloc,
          ),
          onAxisChanged: (axis) => bloc.add(FeedAxisChanged(axis: axis)),
          onGridToggled: () => bloc.add(const FeedGridToggled()),
          onIndexChanged: (index) => bloc.add(FeedIndexChanged(index: index)),
          onOpenPhotoDetail: (placement) => showPhotoDetailSheet(
            context: context,
            bloc: bloc,
            placement: placement,
            onReplyPrivately: () => _openPrivateReply(placement),
          ),
          onOpenOwnActivity: (placement) => showOwnPhotoActivitySheet(
            context: context,
            bloc: bloc,
            placement: placement,
          ),
          onOpenPrivateReply: _openPrivateReply,
          onReactionTap: (placement, reaction) => bloc.add(
            PhotoReactionToggled(placementId: placement.placementId, reaction: reaction),
          ),
        );
    }
  }
}
