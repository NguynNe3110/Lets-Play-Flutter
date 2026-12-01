import 'dart:async';
import 'dart:typed_data';

import 'package:auto_route/auto_route.dart';
import 'package:camera/camera.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gal/gal.dart';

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

@RoutePage()
class CameraHomePage extends StatefulWidget {
  const CameraHomePage({super.key});

  @override
  State<CameraHomePage> createState() => _CameraHomePageState();
}

class _CameraHomePageState extends BasePageState<CameraHomePage, CameraHomeBloc>
    with WidgetsBindingObserver {
  final CameraDeviceHelper _cameraHelper = CameraDeviceHelper();

  List<CameraDescription> _cameras = const [];
  CameraController? _cameraController;
  int _selectedCameraIndex = 0;
  bool _isCameraMode = false;
  bool _isCameraReady = false;
  bool _isFlashOn = false;
  bool _isCapturing = false;
  bool _isSavingDraft = false;
  bool _lastBottomNavVisible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    bloc.add(const CameraHomeInitiated());
    unawaited(_autoInitCamera());
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
      _syncBottomNavVisibility(!isKeyboardOpen);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      unawaited(_releaseCameraController());
    } else if (state == AppLifecycleState.resumed && _cameras.isNotEmpty) {
      unawaited(_autoInitCamera());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _cameraController;
    _cameraController = null;
    if (controller != null) {
      unawaited(controller.dispose());
    }
    super.dispose();
  }

  Future<void> _releaseCameraController() async {
    final controller = _cameraController;
    _cameraController = null;
    if (mounted) {
      setState(() {
        _isCameraReady = false;
        _isFlashOn = false;
      });
    }
    await controller?.dispose();
  }

  Future<void> _autoInitCamera() async {
    if (_cameras.isEmpty) {
      _cameras = await _cameraHelper.getAvailableCameras();
    }
    if (!mounted || _cameras.isEmpty) {
      return;
    }

    await _initCameraAt(_selectedCameraIndex, silentOnError: true);
  }

  Future<void> _initCameraAt(
    int index, {
    bool silentOnError = false,
  }) async {
    if (_cameras.isEmpty) {
      _cameras = await _cameraHelper.getAvailableCameras();
    }
    if (!mounted || _cameras.isEmpty) {
      return;
    }

    final safeIndex = index % _cameras.length;
    final previous = _cameraController;
    _cameraController = null;
    await previous?.dispose();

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
        _isCameraMode = true;
        _isCameraReady = true;
        _isFlashOn = false;
      });
    } catch (_) {
      await controller.dispose();
      if (mounted) {
        setState(() {
          _isCameraMode = false;
          _isCameraReady = false;
          _isFlashOn = false;
        });
        if (!silentOnError) {
          KeoToast.show(context, 'Không thể mở camera, dùng khung mẫu thay thế');
        }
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

  Future<void> _handleSaveDraft() async {
    final draft = bloc.state.draft;
    if (draft == null || _isSavingDraft) {
      return;
    }
    setState(() => _isSavingDraft = true);

    try {
      final extensionStart = draft.fileName.lastIndexOf('.');
      final name = extensionStart > 0
          ? draft.fileName.substring(0, extensionStart)
          : draft.fileName;
      await Gal.putImageBytes(draft.bytes, name: name);
      if (mounted) {
        KeoToast.show(context, 'Đã lưu ảnh vào thư viện');
      }
    } on GalException catch (error) {
      if (mounted) {
        final message = switch (error.type) {
          GalExceptionType.accessDenied =>
            'Chưa có quyền lưu ảnh. Hãy cho phép truy cập ảnh trong Cài đặt.',
          GalExceptionType.notEnoughSpace =>
            'Máy không đủ dung lượng. Hãy dọn bộ nhớ rồi thử lại.',
          GalExceptionType.notSupportedFormat => 'Định dạng ảnh này chưa được hỗ trợ.',
          GalExceptionType.unexpected => 'Không lưu được ảnh, thử lại nhé.',
        };
        KeoToast.show(context, message);
      }
    } catch (_) {
      if (mounted) {
        KeoToast.show(context, 'Không lưu được ảnh, thử lại nhé.');
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingDraft = false);
      }
    }
  }

  void _syncBottomNavVisibility(bool isVisible) {
    if (_lastBottomNavVisible == isVisible) {
      return;
    }
    _lastBottomNavVisible = isVisible;
    try {
      context.read<MainBloc>().add(MainBottomNavVisibilityChanged(isVisible: isVisible));
    } catch (_) {
      // Standalone widget tests may mount CameraHomePage without MainBloc.
    }
  }

  void _openPrivateReply(PhotoPlacement placement) {
    unawaited(
      navigator.push(
        AppRouteInfo.chat(
          peerUserId: placement.author.id,
          peerDisplayName: placement.author.displayName,
          peerAvatarUrl: placement.author.avatarUrl,
          referencePlacement: placement,
        ),
      ),
    );
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return MultiBlocListener(
      listeners: [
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
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    _syncBottomNavVisibility(!isKeyboardOpen);

    return BlocBuilder<CameraHomeBloc, CameraHomeState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        return PopScope(
          canPop: state.viewMode == CameraHomeViewMode.cameraIdle,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              return;
            }
            if (state.viewMode == CameraHomeViewMode.capturePreview && !state.isUploading) {
              bloc.add(const CameraDraftRetakePressed());
            } else if (state.viewMode == CameraHomeViewMode.feed) {
              bloc.add(
                const CameraHomeViewModeChanged(mode: CameraHomeViewMode.cameraIdle),
              );
            }
          },
          child: CommonScaffold(
            backgroundColor: colors.backgroundColor,
            appBar: _buildHeader(context, state),
            body: SafeArea(
              top: false,
              bottom: false,
              child: _buildBody(context, state),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildHeader(BuildContext context, CameraHomeState state) {
    final rawName = state.account?.displayName ?? '';
    final profileName = rawName.trim().isEmpty ? '?' : rawName;

    if (state.viewMode == CameraHomeViewMode.feed) {
      return KeoAppHeader(
        leadingIcon: KeoIconType.back,
        leadingTooltip: 'Về chụp ảnh',
        onLeadingPressed: () => bloc.add(
          const CameraHomeViewModeChanged(mode: CameraHomeViewMode.cameraIdle),
        ),
        centerWidget: KeoFriendsPill(
          label: _resolveAuthorFilterLabel(state),
          leadingIcon: null,
          trailingIcon: KeoIconType.down,
          onPressed: () => showAuthorFilterSheet(
            context: context,
            bloc: bloc,
          ),
        ),
        profileName: profileName,
        onProfilePressed: () => unawaited(navigator.push(const AppRouteInfo.settings())),
      );
    }

    if (state.viewMode == CameraHomeViewMode.capturePreview && state.draft != null) {
      return KeoAppHeader(
        title: 'Gửi đến...',
        leadingIcon: null,
        trailingWidget: _isSavingDraft
            ? Semantics(
                label: 'Đang lưu ảnh',
                liveRegion: true,
                child: SizedBox.square(
                  dimension: Dimens.d24.responsive(),
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : AppIconButton(
                icon: KeoIconType.download,
                tooltip: 'Tải ảnh xuống',
                onPressed: _handleSaveDraft,
              ),
      );
    }

    final friendCount = state.friends.length;
    final pendingCount = state.friendRequests.incoming.length;
    final friendsLabel = pendingCount > 0
        ? '$friendCount bạn · $pendingCount lời mời'
        : '$friendCount bạn bè';

    return MainTabAppBar(
      title: '',
      centerWidget: KeoFriendsPill(
        label: friendsLabel,
        leadingIcon: KeoIconType.users,
        onPressed: () => showFriendsAndRequestsSheet(
          context: context,
          bloc: bloc,
        ),
      ),
      profileName: profileName,
      hasUnreadNotifications: state.unreadSummary.notificationUnreadTotal > 0,
    );
  }

  Widget _buildBody(BuildContext context, CameraHomeState state) {
    if (state.isLoading && state.feed.isEmpty && state.draft == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final isFeed = state.viewMode == CameraHomeViewMode.feed;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);

    final child = isFeed
        ? KeyedSubtree(
            key: const ValueKey('moment-feed'),
            child: MomentSpringFeedView(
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
            ),
          )
        : KeyedSubtree(
            key: const ValueKey('home-stage'),
            child: CameraIdleView(
              state: state,
              cameraController: _cameraController,
              isCameraReady: _isCameraReady,
              isCameraMode: _isCameraMode,
              isFlashOn: _isFlashOn,
              isCapturing: _isCapturing,
              onToggleFlash: _toggleFlash,
              onFlipCamera: _flipCamera,
              onCycleSampleScene: () => bloc.add(const CameraSampleSceneCycled()),
              onCapturePressed: _handleCapturePressed,
              onPickGalleryPressed: _handlePickGallery,
              onResumeDraftPressed: () => bloc.add(const CameraDraftResumed()),
              onOpenFeedPressed: () => bloc.add(
                const CameraHomeViewModeChanged(mode: CameraHomeViewMode.feed),
              ),
              onOpenDestinationPressed: () => showCaptureDestinationsSheet(
                context: context,
                bloc: bloc,
              ),
              onCaptionChanged: (caption) =>
                  bloc.add(CameraDraftCaptionChanged(caption: caption)),
              onRetakePressed: () => bloc.add(const CameraDraftRetakePressed()),
              onSendPressed: () => bloc.add(const CameraMomentPublished()),
              onQuickFriendToggled: (id) => bloc.add(
                CameraDraftQuickFriendToggled(friendAccountId: id),
              ),
              onAllFriendsToggled: () => bloc.add(const CameraDraftAllFriendsToggled()),
              onRoomToggled: (id) => bloc.add(CameraDraftRoomToggled(roomId: id)),
            ),
          );

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (widgetChild, animation) {
        final isIncomingFeed = widgetChild.key == const ValueKey('moment-feed');
        final beginOffset = isIncomingFeed ? const Offset(1, 0) : const Offset(-0.35, 0);
        final offsetAnimation = Tween<Offset>(
          begin: beginOffset,
          end: Offset.zero,
        ).animate(animation);

        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(
            opacity: animation,
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }

  String _resolveAuthorFilterLabel(CameraHomeState state) {
    final filterId = state.authorFilterId;
    if (filterId == null || filterId.isEmpty) {
      return 'Mọi người';
    }
    for (final p in state.feed) {
      if (p.author.id == filterId) {
        return p.author.displayName;
      }
    }

    return 'Đã lọc';
  }

}
