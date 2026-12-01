import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app.dart';

class FriendCodeCard extends StatelessWidget {
  const FriendCodeCard({
    required this.account,
    required this.isAuthenticated,
    required this.onLoginPressed,
    this.padding,
    super.key,
  });

  final Account? account;
  final bool isAuthenticated;
  final VoidCallback onLoginPressed;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accountId = account?.id.trim() ?? '';
    final hasAccountId = accountId.isNotEmpty;

    return AppCard(
      backgroundColor: colors.paleGreenColor,
      borderColor: colors.subtleBorderColor,
      padding: padding ?? EdgeInsets.all(Dimens.d14.responsive()),
      child: hasAccountId
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Mã kết bạn của bạn',
                  style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                ),
                SizedBox(height: Dimens.d4.responsive()),
                Text(
                  'Gửi mã này cho bạn bè để kết nối và chia sẻ ảnh',
                  style: AppTextStyles.tiny(color: colors.secondaryTextColor),
                ),
                SizedBox(height: Dimens.d10.responsive()),
                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: colors.paperColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimens.d12.responsive()),
                          side: BorderSide(color: colors.lineColor),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: accountId));
                            KeoToast.show(context, 'Đã sao chép mã kết bạn.');
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: Dimens.d12.responsive(),
                              vertical: Dimens.d10.responsive(),
                            ),
                            child: Text(
                              accountId,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.subStrong(
                                color: colors.primaryTextColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: Dimens.d8.responsive()),
                    AppButton(
                      key: const Key('copy-friend-code-button'),
                      label: 'Sao chép',
                      leadingIcon: KeoIconType.link,
                      variant: AppButtonVariant.primary,
                      size: AppButtonSize.small,
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: accountId));
                        KeoToast.show(context, 'Đã sao chép mã kết bạn.');
                      },
                    ),
                  ],
                ),
                if (!isAuthenticated) ...[
                  SizedBox(height: Dimens.d10.responsive()),
                  AppButton(
                    label: 'Đăng nhập tài khoản chính thức',
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.small,
                    isExpanded: true,
                    onPressed: onLoginPressed,
                  ),
                ],
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Mã kết bạn của bạn',
                  style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                ),
                SizedBox(height: Dimens.d4.responsive()),
                Text(
                  'Đăng nhập để nhận mã kết bạn và kết nối cùng bạn bè.',
                  style: AppTextStyles.sub(color: colors.secondaryTextColor),
                ),
                SizedBox(height: Dimens.d12.responsive()),
                AppButton(
                  key: const Key('friend-code-login-button'),
                  label: 'Đăng nhập',
                  variant: AppButtonVariant.primary,
                  isExpanded: true,
                  onPressed: onLoginPressed,
                ),
              ],
            ),
    );
  }
}
