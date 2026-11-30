import 'package:flutter/material.dart';

import '../../app.dart';

class RounedRectangleShimmer extends StatelessWidget {
  const RounedRectangleShimmer({
    this.width,
    this.height,
    super.key,
  });

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: width,
      height: height ?? Dimens.d16.responsive(),
      decoration: BoxDecoration(
        color: colors.paleGreenColor,
        borderRadius: BorderRadius.circular(Dimens.d14.responsive()),
      ),
    );
  }
}
