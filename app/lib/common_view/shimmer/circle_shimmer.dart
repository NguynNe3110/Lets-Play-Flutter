import 'package:flutter/material.dart';

import '../../app.dart';

class CircleShimmer extends StatelessWidget {
  const CircleShimmer({
    this.diameter,
    super.key,
  });

  final double? diameter;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: diameter ?? Dimens.d32.responsive(),
      height: diameter ?? Dimens.d32.responsive(),
      decoration: BoxDecoration(
        color: colors.paleGreenColor,
        shape: BoxShape.circle,
      ),
    );
  }
}
