import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../app.dart';
import 'onboarding_content.dart';

@RoutePage()
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  bool _busy = false;
  String? _error;

  Future<void> _complete() async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      await GetIt.instance.get<SaveIsFirstLaunchAppUseCase>().execute(
        const SaveIsFirstLaunchAppInput(isFirstLaunchApp: false),
      );
      if (!mounted) return;
      await GetIt.instance.get<AppNavigator>().replaceAll([const AppRouteInfo.login()]);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Chưa thể lưu lựa chọn. Bạn thử lại nhé.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppDimen.of(context);
    final colors = AppColors.of(context);
    return MediaQuery.fromView(
      view: View.of(context),
      child: Scaffold(
        backgroundColor: colors.backgroundColor,
        body: OnboardingContent(onComplete: _complete, busy: _busy, error: _error),
      ),
    );
  }
}
