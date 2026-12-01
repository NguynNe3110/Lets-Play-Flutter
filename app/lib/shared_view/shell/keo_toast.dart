import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

import '../../app.dart';

class KeoToast {
  const KeoToast._();

  static void show(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    final colors = AppColors.of(context);
    TopBannerMessenger.show(
      context,
      message,
      duration: duration,
      backgroundColor: colors.primaryDarkColor,
      foregroundColor: colors.onPrimaryColor,
      borderColor: colors.navBarBorder,
    );
  }

  static void dismiss() {
    TopBannerMessenger.dismiss();
  }
}

class KeoOfflineBanner extends StatelessWidget {
  const KeoOfflineBanner({
    this.message = 'Đang offline · thay đổi chưa được gửi',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: colors.peachColor,
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.d15.responsive(),
          vertical: Dimens.d7.responsive(),
        ),
        child: Text(
          message,
          style: AppTextStyles.tiny(color: colors.onPeachColor),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
