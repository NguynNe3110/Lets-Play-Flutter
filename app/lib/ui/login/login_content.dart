import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app.dart';
import '../../shared_view/brand/keo_brand.dart';
import 'bloc/login_state.dart';

class LoginContent extends StatelessWidget {
  const LoginContent({
    required this.state,
    required this.emailController,
    required this.passwordController,
    required this.nameController,
    required this.onEmailChanged,
    required this.onPasswordChanged,
    required this.onNameChanged,
    required this.onTogglePassword,
    required this.onSubmit,
    required this.onGoogle,
    required this.onToggleMode,
    required this.onGuest,
    this.onClose,
    this.scrollController,
    super.key,
  });

  final LoginState state;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController nameController;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onPasswordChanged;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;
  final VoidCallback onGoogle;
  final VoidCallback onToggleMode;
  final VoidCallback onGuest;
  final VoidCallback? onClose;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    AppDimen.of(context);
    final colors = AppColors.of(context);
    final busy = state.showLoginButtonLoading;
    final title = state.isRegistering ? 'Tạo tài khoản ${AppBrand.name}' : 'Đăng nhập vào ${AppBrand.name}';

    return SafeArea(
      child: SingleChildScrollView(
        controller: scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: AutofillGroup(
              onDisposeAction: AutofillContextAction.cancel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const KeoBrandMark(size: 42),
                      const SizedBox(width: 12),
                      Text(AppBrand.name, style: AppTextStyles.h2(color: colors.primaryColor)),
                      const Spacer(),
                      if (onClose != null)
                        AppIconButton(icon: KeoIconType.close, tooltip: 'Đóng đăng nhập', onPressed: busy ? null : onClose),
                    ],
                  ),
                  const SizedBox(height: 34),
                  Text(title, style: AppTextStyles.h1(color: colors.primaryTextColor)),
                  const SizedBox(height: 10),
                  Text(
                    state.isRegistering
                        ? 'Thêm một người bạn, thêm những chiếc kèo đáng nhớ.'
                        : 'Gặp lại bạn bè, những chiếc kèo và khoảnh khắc của bạn.',
                    style: AppTextStyles.body(color: colors.secondaryTextColor),
                  ),
                  const SizedBox(height: 28),
                  OutlinedButton(
                    key: const Key('google-sign-in'),
                    onPressed: busy ? null : onGoogle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primaryTextColor,
                      backgroundColor: colors.surfaceWhite,
                      side: BorderSide(color: colors.inputBorderColor),
                      minimumSize: const Size.fromHeight(52),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (busy && state.isGoogleSigningIn)
                          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: colors.primaryColor))
                        else
                          ExcludeSemantics(child: SvgPicture.asset('assets/icons/google_g.svg', width: 20, height: 20)),
                        const SizedBox(width: 12),
                        Flexible(child: Text('Tiếp tục với Google', textAlign: TextAlign.center, style: AppTextStyles.button())),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    child: Row(
                      children: [
                        Expanded(child: Divider(color: colors.lineColor)),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text('hoặc dùng email', style: AppTextStyles.tiny(color: colors.secondaryTextColor))),
                        Expanded(child: Divider(color: colors.lineColor)),
                      ],
                    ),
                  ),
                  if (state.isRegistering) ...[
                    AppTextField(
                      title: 'Tên của bạn',
                      hintText: 'Bạn muốn mọi người gọi là gì?',
                      controller: nameController,
                      onChanged: onNameChanged,
                      enabled: !busy,
                      maxLength: 60,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: 16),
                  ],
                  AppTextField(
                    title: 'Email',
                    hintText: 'ban@example.com',
                    controller: emailController,
                    onChanged: onEmailChanged,
                    enabled: !busy,
                    maxLength: 254,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username, AutofillHints.email],
                    autocorrect: false,
                    enableSuggestions: false,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    title: 'Mật khẩu',
                    hintText: state.isRegistering ? 'Từ 8 đến 72 ký tự' : 'Nhập mật khẩu của bạn',
                    controller: passwordController,
                    onChanged: onPasswordChanged,
                    enabled: !busy,
                    maxLength: 72,
                    obscureText: state.obscureText,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: [state.isRegistering ? AutofillHints.newPassword : AutofillHints.password],
                    autocorrect: false,
                    enableSuggestions: false,
                    prefixKeoIcon: KeoIconType.lock,
                    suffixKeoIcon: KeoIconType.eye,
                    suffixTooltip: state.obscureText ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    onSuffixTap: busy ? null : onTogglePassword,
                    onSubmitted: (_) {
                      if (state.isLoginButtonEnabled && !busy) onSubmit();
                    },
                  ),
                  if (state.onPageError.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Semantics(liveRegion: true, child: AppCallout(message: state.onPageError, tone: AppCalloutTone.warningPeach)),
                  ],
                  const SizedBox(height: 24),
                  AppButton(
                    key: const Key('email-sign-in'),
                    label: state.isRegistering ? 'Tạo tài khoản' : 'Đăng nhập',
                    variant: AppButtonVariant.primary,
                    isExpanded: true,
                    isLoading: busy && !state.isGoogleSigningIn,
                    onPressed: state.isLoginButtonEnabled && !busy ? onSubmit : null,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: busy ? null : onToggleMode,
                    child: Text(
                      state.isRegistering ? 'Đã có tài khoản? Đăng nhập' : 'Chưa có tài khoản? Tạo tài khoản',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subStrong(color: colors.primaryColor),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    key: const Key('continue-as-guest'),
                    onPressed: busy ? null : onGuest,
                    child: Text('Để sau, mình khám phá trước', textAlign: TextAlign.center, style: AppTextStyles.sub(color: colors.secondaryTextColor)),
                  ),
                  Text('Bạn vẫn có thể tham gia kèo bằng mã mời.', textAlign: TextAlign.center, style: AppTextStyles.tiny(color: colors.secondaryTextColor)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
