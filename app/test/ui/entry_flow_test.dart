import 'dart:io';
import 'dart:ui' as ui;

import 'package:app/app.dart';
import 'package:app/ui/login/bloc/login_state.dart';
import 'package:app/ui/login/login_content.dart';
import 'package:app/ui/onboarding/onboarding_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

Widget frame(Widget child, {bool dark = false, double scale = 1, double keyboard = 0}) => ScreenUtilInit(
  designSize: const Size(DeviceConstants.designDeviceWidth, DeviceConstants.designDeviceHeight),
  builder: (context, _) => MaterialApp(
    theme: dark ? darkTheme : lightTheme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: EdgeInsets.only(top: 24, bottom: keyboard == 0 ? 34 : 0),
        viewPadding: const EdgeInsets.only(top: 24, bottom: 34),
        viewInsets: EdgeInsets.only(bottom: keyboard),
        textScaler: TextScaler.linear(scale),
        disableAnimations: true,
      ),
      child: RepaintBoundary(key: const Key('entry-capture'), child: child!),
    ),
    home: Builder(builder: (context) {
      AppDimen.of(context);
      final colors = AppColors.of(context);
      return Scaffold(backgroundColor: colors.backgroundColor, body: child);
    }),
  ),
);

Future<void> capture(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('CAPTURE_ENTRY_PREVIEW')) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('entry-capture')));
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('../.impeccable/review/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
    final font = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['regular', 'medium', 'semi_bold', 'bold']) {
      font.addFont(rootBundle.load('assets/fonts/be_vietnam_pro_$weight.ttf'));
    }
    await font.load();
  });

  testWidgets('onboarding advances, finishes and offers skip without trapping navigation', (tester) async {
    var completed = 0;
    await tester.pumpWidget(frame(OnboardingContent(onComplete: () => completed++)));
    await tester.pumpAndSettle();
    expect(find.text('Rủ nhau đi,\nđừng chỉ hẹn.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('next-onboarding')));
    await tester.pumpAndSettle();
    expect(find.text('Cùng chọn lịch.\nCùng chia vui.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('next-onboarding')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bắt đầu thôi'));
    expect(completed, 1);
    await tester.tap(find.byKey(const Key('skip-onboarding')));
    expect(completed, 2);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, scale, dark, keyboard) in [
    ('phone', const Size(390, 844), 1.0, false, 0.0),
    ('small-phone', const Size(320, 640), 1.0, false, 0.0),
    ('large-text', const Size(390, 844), 1.6, false, 0.0),
    ('tablet', const Size(600, 960), 1.0, false, 0.0),
    ('dark-phone', const Size(390, 844), 1.0, true, 0.0),
    ('keyboard', const Size(390, 844), 1.0, false, 300.0),
  ]) {
    testWidgets('entry screens fit $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final email = TextEditingController(text: 'minh@example.com');
      final password = TextEditingController(text: 'password123');
      final displayName = TextEditingController(text: 'Minh');
      addTearDown(email.dispose); addTearDown(password.dispose); addTearDown(displayName.dispose);

      for (final registering in [false, true]) {
        final content = LoginContent(
          key: ValueKey('$name-$registering'),
          state: LoginState(isRegistering: registering, isLoginButtonEnabled: true),
          emailController: email, passwordController: password, nameController: displayName,
          onEmailChanged: (_) {}, onPasswordChanged: (_) {}, onNameChanged: (_) {},
          onTogglePassword: () {}, onSubmit: () {}, onGoogle: () {}, onToggleMode: () {}, onGuest: () {},
        );
        await tester.pumpWidget(frame(content, dark: dark, scale: scale, keyboard: keyboard));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.widget<TextField>(find.byType(TextField).last).obscureText, isTrue);
        await capture(tester, '$name-${registering ? 'register' : 'login'}');
        await tester.ensureVisible(find.byKey(const Key('email-sign-in')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('email-sign-in')).hitTestable(), findsOneWidget);
      }

      if (keyboard == 0) {
        await tester.pumpWidget(frame(OnboardingContent(onComplete: () {}), dark: dark, scale: scale));
        await tester.pumpAndSettle();
        for (var page = 0; page < 3; page++) {
          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('next-onboarding')).hitTestable(), findsOneWidget);
          await capture(tester, '$name-onboarding-${page + 1}');
          if (page < 2) {
            await tester.tap(find.byKey(const Key('next-onboarding')));
            await tester.pumpAndSettle();
          }
        }
      }
    });
  }

  testWidgets('login exposes working controls and announces errors', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final email = TextEditingController(); final password = TextEditingController(); final name = TextEditingController();
    addTearDown(email.dispose); addTearDown(password.dispose); addTearDown(name.dispose);
    var googlePressed = 0; var eyePressed = 0; var guestPressed = 0;
    await tester.pumpWidget(frame(LoginContent(
      state: const LoginState(onPageError: 'Email hoặc mật khẩu chưa đúng.'),
      emailController: email, passwordController: password, nameController: name,
      onEmailChanged: (_) {}, onPasswordChanged: (_) {}, onNameChanged: (_) {},
      onTogglePassword: () => eyePressed++, onSubmit: () {}, onGoogle: () => googlePressed++,
      onToggleMode: () {}, onGuest: () => guestPressed++,
    )));
    await tester.pumpAndSettle();
    await capture(tester, 'phone-login-error');
    await tester.tap(find.byKey(const Key('google-sign-in')));
    await tester.ensureVisible(find.byTooltip('Hiện mật khẩu'));
    await tester.tap(find.byTooltip('Hiện mật khẩu'));
    await tester.ensureVisible(find.byKey(const Key('continue-as-guest')));
    await tester.tap(find.byKey(const Key('continue-as-guest')));
    expect(googlePressed, 1); expect(eyePressed, 1); expect(guestPressed, 1);
    expect(find.text('Email hoặc mật khẩu chưa đúng.'), findsOneWidget);
  });
}
