import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get_it/get_it.dart';
import 'package:initializer/initializer.dart';
import 'package:shared/shared.dart';

import 'app/my_app.dart';
import 'config/app_config.dart';
import 'shared_view/brand/keo_brand.dart';

void main() => runZonedGuarded(_runMyApp, _reportError);

Future<void> _runMyApp() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  try {
    await AppInitializer(AppConfig.getInstance()).init();
    final initialResource = await _loadInitialResource();
    runApp(MyApp(initialResource: initialResource));
  } catch (error, stackTrace) {
    _reportError(error, stackTrace);
    runApp(const _StartupFailureApp());
  }
  // Keep the native splash only while initializing, with no artificial delay.
  binding.addPostFrameCallback((_) => FlutterNativeSplash.remove());
}

void _reportError(Object error, StackTrace stackTrace) {
  Log.e(error, stackTrace: stackTrace, name: 'Uncaught exception');
}

Future<LoadInitialResourceOutput> _loadInitialResource() async {
  final result = runCatching(
    action: () => GetIt.instance.get<LoadInitialResourceUseCase>()
        .execute(const LoadInitialResourceInput()),
  );
  return result.when(
    success: (output) => output,
    failure: (error) => const LoadInitialResourceOutput(),
  );
}

class _StartupFailureApp extends StatelessWidget {
  const _StartupFailureApp();

  @override
  Widget build(BuildContext context) => const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                KeoBrandMark(size: 72),
                SizedBox(height: 24),
                Text(
                  'Chưa thể mở ${AppBrand.name}',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12),
                Text(
                  'Bạn đóng rồi mở lại ứng dụng giúp mình nhé.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
