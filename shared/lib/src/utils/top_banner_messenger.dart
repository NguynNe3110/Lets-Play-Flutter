import 'dart:async';

import 'package:flutter/material.dart';

class AppTopBanner extends StatelessWidget {
  const AppTopBanner({
    required this.message,
    required this.onDismiss,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    super.key,
  });

  final String message;
  final VoidCallback onDismiss;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedBackground = backgroundColor ?? theme.colorScheme.inverseSurface;
    final resolvedForeground = foregroundColor ?? theme.colorScheme.onInverseSurface;
    final resolvedBorder = borderColor ?? resolvedForeground.withValues(alpha: 0.16);

    return Semantics(
      liveRegion: true,
      container: true,
      child: GestureDetector(
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) < -120) {
            onDismiss();
          }
        },
        onTap: onDismiss,
        child: Material(
          color: resolvedBackground,
          elevation: 6,
          shadowColor: theme.shadowColor.withValues(alpha: 0.28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: resolvedBorder, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: theme.textTheme.bodyMedium?.copyWith(
                          color: resolvedForeground,
                          fontWeight: FontWeight.w500,
                        ) ??
                        TextStyle(
                          color: resolvedForeground,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TopBannerMessenger {
  const TopBannerMessenger._();

  static OverlayEntry? _activeEntry;

  static void show(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
  }) {
    if (message.trim().isEmpty) {
      return;
    }
    final overlay = Overlay.maybeOf(context, rootOverlay: true) ?? Overlay.maybeOf(context);
    if (overlay == null) {
      return;
    }

    dismiss();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _TopBannerHost(
        message: message,
        duration: duration,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        borderColor: borderColor,
        onDismissed: () {
          if (_activeEntry == entry) {
            _activeEntry = null;
          }
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    final current = _activeEntry;
    _activeEntry = null;
    if (current != null && current.mounted) {
      current.remove();
    }
  }
}

class _TopBannerHost extends StatefulWidget {
  const _TopBannerHost({
    required this.message,
    required this.duration,
    required this.onDismissed,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  final String message;
  final Duration duration;
  final VoidCallback onDismissed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  State<_TopBannerHost> createState() => _TopBannerHostState();
}

class _TopBannerHostState extends State<_TopBannerHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _autoDismissTimer;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      reverseDuration: const Duration(milliseconds: 140),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _controller.forward();
    _autoDismissTimer = Timer(widget.duration, _dismiss);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.duration = Duration.zero;
      _controller.reverseDuration = Duration.zero;
      _controller.value = 1;
    }
  }

  Future<void> _dismiss() async {
    if (_isClosing || !mounted) {
      return;
    }
    _isClosing = true;
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;

    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onDismissed();
      return;
    }

    await _controller.reverse();
    if (mounted) {
      widget.onDismissed();
    }
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            widthFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: AppTopBanner(
                    key: const Key('app-top-banner'),
                    message: widget.message,
                    backgroundColor: widget.backgroundColor,
                    foregroundColor: widget.foregroundColor,
                    borderColor: widget.borderColor,
                    onDismiss: _dismiss,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
