import 'package:flutter/material.dart';

import '../../app.dart';

Future<T?> showKeoBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
  List<Widget>? actions,
  bool showDragHandle = true,
  bool isScrollControlled = true,
}) {
  final colors = AppColors.of(context);

  return showModalBottomSheet<T>(
    context: context,
    // Tab navigators sit underneath the main bottom navigation.
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    barrierColor: colors.scrimColor,
    builder: (sheetContext) {
      AppDimen.of(sheetContext);

      return KeoBottomSheet(
        title: title,
        actions: actions,
        showDragHandle: showDragHandle,
        child: child,
      );
    },
  );
}

class KeoBottomSheet extends StatelessWidget {
  const KeoBottomSheet({
    required this.title,
    required this.child,
    this.actions,
    this.showDragHandle = true,
    super.key,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final bool showDragHandle;

  @override
  Widget build(BuildContext context) {
    AppDimen.of(context);
    final colors = AppColors.of(context);
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final topRadius = Radius.circular(Dimens.d30.responsive());

    return SafeArea(
      top: true,
      bottom: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Dimens.d480.responsive(),
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: colors.paperColor,
              borderRadius: BorderRadius.only(
                topLeft: topRadius,
                topRight: topRadius,
              ),
              border: Border(
                top: BorderSide(color: colors.subtleBorderColor, width: 1),
                left: BorderSide(color: colors.subtleBorderColor, width: 1),
                right: BorderSide(color: colors.subtleBorderColor, width: 1),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showDragHandle)
                  Padding(
                    padding: EdgeInsets.only(top: Dimens.d10.responsive()),
                    child: Center(
                      child: Container(
                        width: Dimens.d38.responsive(),
                        height: Dimens.d4.responsive(),
                        decoration: BoxDecoration(
                          color: colors.inputBorderColor,
                          borderRadius: BorderRadius.circular(Dimens.d4.responsive()),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Dimens.d20.responsive(),
                    Dimens.d14.responsive(),
                    Dimens.d14.responsive(),
                    Dimens.d10.responsive(),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.h2(color: colors.primaryTextColor),
                        ),
                      ),
                      SizedBox(width: Dimens.d12.responsive()),
                      AppIconButton(
                        icon: KeoIconType.close,
                        tooltip: 'Đóng',
                        variant: AppIconButtonVariant.pale,
                        size: Dimens.d44.responsive(),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      Dimens.d20.responsive(),
                      Dimens.d4.responsive(),
                      Dimens.d20.responsive(),
                      Dimens.d24.responsive() + bottomPadding + viewInsetsBottom,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        child,
                        if (actions != null && actions!.isNotEmpty) ...[
                          SizedBox(height: Dimens.d20.responsive()),
                          Row(
                            children: [
                              for (var i = 0; i < actions!.length; i++) ...[
                                if (i > 0) SizedBox(width: Dimens.d8.responsive()),
                                Expanded(child: actions![i]),
                              ],
                            ],
                          ),
                        ],
                      ],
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
