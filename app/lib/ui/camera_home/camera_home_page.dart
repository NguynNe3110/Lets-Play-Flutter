import 'dart:async';
import 'dart:typed_data';

import 'package:auto_route/auto_route.dart';
import 'package:camera/camera.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gal/gal.dart';
import 'package:get_it/get_it.dart';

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
  const CameraHomePage({
    this.deviceHelper,
    super.key,
  });

  final CameraDeviceHelper? deviceHelper;

  @override
  State<CameraHomePage> createState() => _CameraHomePageState();
}

class _CameraHomePageState extends BasePageState<CameraHomePage, CameraHomeBloc>
    with WidgetsBindingObserver {
  late final CameraDeviceHelper _cameraHelper;

  List<CameraDescription> _cameras = const [];
  CameraControllerHandle? _cameraController;
  int _selectedCameraIndex = 0;
  bool _isCameraMode = false;
  bool _isCameraReady = false;
  bool _isFlashOn = false;
  bool _isCapturing = false;
  bool _isSavingDraft = false;
  bool _lastBottomNavVisible = true;

  bool _isAppActive = true;
  bool _isModalRouteCurrent = true;
  bool _isActivatingCamera = false;
  int? _activatingCameraIndex;
  TabsRouter? _tabsRouter;
  StackRouter? _rootRouter;
  int _cameraOpGeneration = 0;
  Future<void> _cameraSerialQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    _cameraHelper = widget.deviceHelper ??
        (GetIt.instance.isRegistered<CameraDeviceHelper>()
            ? GetIt.instance.get<CameraDeviceHelper>()
            : CameraDeviceHelper());
    final initialLifecycle = WidgetsBinding.instance.lifecycleState;
    _isAppActive =
        initialLifecycle == null || initialLifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    bloc.add(const CameraHomeInitiated());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _isModalRouteCurrent = ModalRoute.of(context)?.isCurrent ?? true;

    final nextTabsRouter = TabsRouterScope.of(context)?.controller;
    if (!identical(_tabsRouter, nextTabsRouter)) {
      _tabsRouter?.removeListener(_handleNavigationVisibilityChanged);
      _tabsRouter = nextTabsRouter;
      _tabsRouter?.addListener(_handleNavigationVisibilityChanged);
    }

    StackRouter? nextRootRouter;
    try {
      nextRootRouter = AutoRouter.of(context, watch: false).root;
    } catch (_) {
      nextRootRouter = null;
    }
    if (!identical(_rootRouter, nextRootRouter)) {
      _rootRouter?.removeListener(_handleNavigationVisibilityChanged);
      _rootRouter?.navigationHistory.removeListener(_handleNavigationVisibilityChanged);
      _rootRouter = nextRootRouter;
      _rootRouter?.addListener(_handleNavigationVisibilityChanged);
      _rootRouter?.navigationHistory.addListener(_handleNavigationVisibilityChanged);
    }

    _syncCameraLifecycle();
  }

  void _handleNavigationVisibilityChanged() {
    if (!mounted) {
      return;
    }
    _syncCameraLifecycle();
  }

  bool get _isHomeTabActive => _tabsRouter == null || _tabsRouter!.activeIndex == 0;

  bool get _isRouteVisible {
    if (_rootRouter != null) {
      final topName = _rootRouter!.topRoute.name;

      return topName == CameraHomeRoute.name ||
          topName == HomeTab.name ||
          topName == MainRoute.name;
    }

    return _isModalRouteCurrent;
  }

  bool get _shouldCameraBeActive =>
      mounted &&
      _isAppActive &&
      _isHomeTabActive &&
      _isRouteVisible &&
      bloc.state.viewMode == CameraHomeViewMode.cameraIdle;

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
    if (state == AppLifecycleState.resumed) {
      if (_isAppActive) {
        return;
      }
      _isAppActive = true;
      _syncCameraLifecycle();
      return;
    }

    if (state == AppLifecycleState.inactive) {
      // System permission dialogs on Android move the Activity to inactive
      // while CameraController.initialize() is awaiting user consent.
      if (_isActivatingCamera) {
        return;
      }
      if (!_isAppActive) {
        return;
      }
      _isAppActive = false;
      _syncCameraLifecycle();
      return;
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      if (!_isAppActive && _cameraController == null && !_isActivatingCamera) {
        return;
      }
      _isAppActive = false;
      _syncCameraLifecycle();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabsRouter?.removeListener(_handleNavigationVisibilityChanged);
    _rootRouter?.removeListener(_handleNavigationVisibilityChanged);
    _rootRouter?.navigationHistory.removeListener(_handleNavigationVisibilityChanged);
    _cameraOpGeneration++;
    final controller = _cameraController;
    _cameraController = null;
    if (controller != null) {
      unawaited(controller.dispose());
    }
    super.dispose();
  }

  void _syncCameraLifecycle({bool forceReinit = false, int? targetIndex}) {
    if (!mounted) {
      return;
    }
    if (_shouldCameraBeActive) {
      final rawIndex = targetIndex ?? _selectedCameraIndex;
      final index = _cameras.isNotEmpty ? rawIndex % _cameras.length : rawIndex;
      if (!forceReinit) {
        if (_cameraController != null &&
            _isCameraReady &&
            _selectedCameraIndex == index) {
          return;
        }
        if (_isActivatingCamera && _activatingCameraIndex == index) {
          return;
        }
      }
      _isActivatingCamera = true;
      _activatingCameraIndex = index;
      final gen = ++_cameraOpGeneration;
      _cameraSerialQueue = _cameraSerialQueue.then(
        (_) => _activateCameraInternal(index, gen, silentOnError: !forceReinit),
      );
    } else {
      _isActivatingCamera = false;
      _activatingCameraIndex = null;
      if (_cameraController == null && !_isCameraReady && !_isCameraMode) {
        _cameraOpGeneration++;
        return;
      }
      final gen = ++_cameraOpGeneration;
      _cameraSerialQueue = _cameraSerialQueue.then(
        (_) => _releaseCameraInternal(gen),
      );
    }
  }

  Future<void> _releaseCameraInternal(int gen) async {
    final controller = _cameraController;
    _cameraController = null;
    if (mounted) {
      setState(() {
        _isCameraMode = false;
        _isCameraReady = false;
        _isFlashOn = false;
      });
    }
    if (controller != null) {
      try {
        await controller.dispose();
      } catch (_) {
        // Ignore disposal errors when hardware session already closed.
      }
    }
  }

  Future<void> _activateCameraInternal(
    int index,
    int gen, {
    bool silentOnError = true,
  }) async {
    if (!mounted || !_shouldCameraBeActive || gen != _cameraOpGeneration) {
      return;
    }
    if (_cameras.isEmpty) {
      _cameras = await _cameraHelper.getAvailableCameras();
    }
    if (!mounted ||
        !_shouldCameraBeActive ||
        gen != _cameraOpGeneration ||
        _cameras.isEmpty) {
      return;
    }

    final safeIndex = index % _cameras.length;
    final previous = _cameraController;
    _cameraController = null;
    if (mounted) {
      setState(() {
        _isCameraReady = false;
        _isFlashOn = false;
      });
    }
    if (previous != null) {
      try {
        await previous.dispose();
      } catch (_) {}
    }
    if (!mounted || !_shouldCameraBeActive || gen != _cameraOpGeneration) {
      return;
    }

    final controller = _cameraHelper.createController(_cameras[safeIndex]);
    try {
      await controller.initialize();
      if (!mounted || !_shouldCameraBeActive || gen != _cameraOpGeneration) {
        await controller.dispose();

        return;
      }
      try {
        await controller.setFlashMode(FlashMode.off);
      } catch (_) {
        // Front camera or devices without flash may not support FlashMode.off.
      }
      if (!mounted || !_shouldCameraBeActive || gen != _cameraOpGeneration) {
        await controller.dispose();

        return;
      }
      final activeFlash = controller.flashMode == FlashMode.torch ||
          controller.flashMode == FlashMode.always;
      setState(() {
        _selectedCameraIndex = safeIndex;
        _cameraController = controller;
        _isCameraMode = true;
        _isCameraReady = true;
        _isFlashOn = activeFlash;
      });
    } catch (_) {
      try {
        await controller.dispose();
      } catch (_) {}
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
    } finally {
      if (gen == _cameraOpGeneration) {
        _isActivatingCamera = false;
        _activatingCameraIndex = null;
      }
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) {
      return;
    }
    _syncCameraLifecycle(
      forceReinit: true,
      targetIndex: _selectedCameraIndex + 1,
    );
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
        bytes = await _cameraController!.takePictureBytes();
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

      try {
        await precacheImage(MemoryImage(bytes), context);
      } catch (_) {
        // Proceed even if precache fails for malformed bytes.
      }
      if (!mounted) {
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
    try {
      await precacheImage(MemoryImage(bytes), context);
    } catch (_) {}
    if (!mounted) {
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
          listenWhen: (previous, current) => previous.viewMode != current.viewMode,
          listener: (context, state) {
            if (state.viewMode == CameraHomeViewMode.capturePreview) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _syncCameraLifecycle();
                }
              });
            } else {
              _syncCameraLifecycle();
            }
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
        : (friendCount == 0 ? '0 bạn bè · Kết bạn' : '$friendCount bạn bè');

    return MainTabAppBar(
      title: '',
      centerWidget: KeoFriendsPill(
        label: friendsLabel,
        leadingIcon: KeoIconType.users,
        trailingIcon: friendCount == 0 && pendingCount == 0 ? KeoIconType.plus : null,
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
              onRetryCameraPressed: () => _syncCameraLifecycle(forceReinit: true),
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
              onAddFriendTap: () => showFriendsAndRequestsSheet(
                context: context,
                bloc: bloc,
              ),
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
