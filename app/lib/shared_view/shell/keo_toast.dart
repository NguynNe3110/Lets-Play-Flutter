import 'package:flutter/material.dart';

import '../../app.dart';

class KeoToast {
  const KeoToast._();

  static void show(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    final colors = AppColors.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: duration,
          backgroundColor: colors.primaryDarkColor,
          elevation: 4,
          margin: EdgeInsets.fromLTRB(
            Dimens.d16.responsive(),
            0,
            Dimens.d16.responsive(),
            Dimens.d24.responsive(),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.d18.responsive()),
          ),
          content: Text(
            message,
            style: AppTextStyles.tiny(color: colors.onPrimaryColor),
          ),
        ),
      );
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
