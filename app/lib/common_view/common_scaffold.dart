import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

import '../app.dart';

class CommonScaffold extends StatelessWidget {
  const CommonScaffold({
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.drawer,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.hideKeyboardWhenTouchOutside = false,
    this.extendBody = false,
    this.showOfflineBanner = false,
    this.offlineBannerText,
    super.key,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? drawer;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool hideKeyboardWhenTouchOutside;
  final bool extendBody;
  final bool showOfflineBanner;
  final String? offlineBannerText;

  @override
  Widget build(BuildContext context) {
    AppDimen.of(context);
    final colors = AppColors.of(context);

    final content = showOfflineBanner
        ? Column(
            children: [
              KeoOfflineBanner(
                message: offlineBannerText ?? 'Đang offline · thay đổi chưa được gửi',
              ),
              Expanded(child: body),
            ],
          )
        : body;

    final scaffold = Scaffold(
      backgroundColor: backgroundColor ?? colors.backgroundColor,
      extendBody: extendBody,
      appBar: appBar,
      drawer: drawer,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Shimmer(child: content),
    );

    return hideKeyboardWhenTouchOutside
        ? GestureDetector(
            onTap: () => ViewUtils.hideKeyboard(context),
            child: scaffold,
          )
        : scaffold;
  }
}
