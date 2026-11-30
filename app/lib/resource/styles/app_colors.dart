import 'package:flutter/material.dart';

import '../../app.dart';
import 'app_palette.dart';

/// Step 2: maps raw AppPalette colors to UI roles for each theme.
/// Widgets consume these roles in step 3.
class AppColors {
  const AppColors({
    required this.primaryColor,
    required this.secondaryColor,
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.primaryGradient,
    required this.backgroundColor,
    required this.paperColor,
    required this.surfaceWhite,
    required this.primaryDarkColor,
    required this.onPrimaryColor,
    required this.paleGreenColor,
    required this.tertiaryTextColor,
    required this.lineColor,
    required this.inputBorderColor,
    required this.subtleBorderColor,
    required this.orangeColor,
    required this.dangerSurfaceColor,
    required this.dangerBorderColor,
    required this.peachColor,
    required this.onPeachColor,
    required this.purpleColor,
    required this.onPurpleColor,
    required this.reactionMineBackground,
    required this.reactionMineBorder,
    required this.scrimColor,
    required this.photoOverlayColor,
    required this.cameraStageColor,
    required this.navBarBackground,
    required this.navBarBorder,
    required this.shadowColor,
    required this.avatarPalette,
  });

  static AppColors current = defaultAppColor;

  final Color primaryColor;
  final Color secondaryColor;
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final LinearGradient primaryGradient;

  final Color backgroundColor;
  final Color paperColor;
  final Color surfaceWhite;
  final Color primaryDarkColor;
  final Color onPrimaryColor;
  final Color paleGreenColor;
  final Color tertiaryTextColor;
  final Color lineColor;
  final Color inputBorderColor;
  final Color subtleBorderColor;
  final Color orangeColor;
  final Color dangerSurfaceColor;
  final Color dangerBorderColor;
  final Color peachColor;
  final Color onPeachColor;
  final Color purpleColor;
  final Color onPurpleColor;
  final Color reactionMineBackground;
  final Color reactionMineBorder;
  final Color scrimColor;
  final Color photoOverlayColor;
  final Color cameraStageColor;
  final Color navBarBackground;
  final Color navBarBorder;
  final Color shadowColor;
  final List<Color> avatarPalette;

  static const defaultAppColor = AppColors(
    primaryColor: AppPalette.green300,
    secondaryColor: AppPalette.neutral400,
    primaryTextColor: AppPalette.neutral650,
    secondaryTextColor: AppPalette.neutral400,
    primaryGradient: LinearGradient(
      colors: [AppPalette.green300, AppPalette.green450],
    ),
    backgroundColor: AppPalette.neutral50,
    paperColor: AppPalette.ivory,
    surfaceWhite: AppPalette.white,
    primaryDarkColor: AppPalette.green450,
    onPrimaryColor: AppPalette.ivory,
    paleGreenColor: AppPalette.green50,
    tertiaryTextColor: AppPalette.neutral450,
    lineColor: AppPalette.neutral150,
    inputBorderColor: AppPalette.neutral250,
    subtleBorderColor: AppPalette.neutral200,
    orangeColor: AppPalette.orange300,
    dangerSurfaceColor: AppPalette.orange50,
    dangerBorderColor: AppPalette.orange150,
    peachColor: AppPalette.orange100,
    onPeachColor: AppPalette.orange350,
    purpleColor: AppPalette.purple50,
    onPurpleColor: AppPalette.purple150,
    reactionMineBackground: AppPalette.green100,
    reactionMineBorder: AppPalette.green200,
    scrimColor: AppPalette.green550Alpha128,
    photoOverlayColor: AppPalette.green600Alpha184,
    cameraStageColor: AppPalette.neutral200,
    navBarBackground: AppPalette.ivoryAlpha242,
    navBarBorder: AppPalette.green300Alpha26,
    shadowColor: AppPalette.neutral650Alpha26,
    avatarPalette: [
      AppPalette.green150,
      AppPalette.orange100,
      AppPalette.purple50,
      AppPalette.teal50,
      AppPalette.sand50,
      AppPalette.brown50,
    ],
  );

  static const darkThemeColor = AppColors(
    primaryColor: AppPalette.green250,
    secondaryColor: AppPalette.neutral350,
    primaryTextColor: AppPalette.neutral100,
    secondaryTextColor: AppPalette.neutral350,
    primaryGradient: LinearGradient(
      colors: [AppPalette.green250, AppPalette.green300],
    ),
    backgroundColor: AppPalette.neutral850,
    paperColor: AppPalette.neutral800,
    surfaceWhite: AppPalette.neutral700,
    primaryDarkColor: AppPalette.green300,
    onPrimaryColor: AppPalette.neutral850,
    paleGreenColor: AppPalette.green500,
    tertiaryTextColor: AppPalette.neutral300,
    lineColor: AppPalette.neutral600,
    inputBorderColor: AppPalette.neutral500,
    subtleBorderColor: AppPalette.neutral550,
    orangeColor: AppPalette.orange250,
    dangerSurfaceColor: AppPalette.orange450,
    dangerBorderColor: AppPalette.orange400,
    peachColor: AppPalette.brown200,
    onPeachColor: AppPalette.orange200,
    purpleColor: AppPalette.purple250,
    onPurpleColor: AppPalette.purple100,
    reactionMineBackground: AppPalette.green350,
    reactionMineBorder: AppPalette.green250,
    scrimColor: AppPalette.green700Alpha179,
    photoOverlayColor: AppPalette.green650Alpha204,
    cameraStageColor: AppPalette.neutral750,
    navBarBackground: AppPalette.neutral800Alpha242,
    navBarBorder: AppPalette.green250Alpha51,
    shadowColor: AppPalette.blackAlpha77,
    avatarPalette: [
      AppPalette.green400,
      AppPalette.brown150,
      AppPalette.purple200,
      AppPalette.teal100,
      AppPalette.sand100,
      AppPalette.brown100,
    ],
  );

  static AppColors of(BuildContext context) {
    final appColor = Theme.of(context).appColor;

    current = appColor;

    return current;
  }

  AppColors copyWith({
    Color? primaryColor,
    Color? secondaryColor,
    Color? primaryTextColor,
    Color? secondaryTextColor,
    LinearGradient? primaryGradient,
    Color? backgroundColor,
    Color? paperColor,
    Color? surfaceWhite,
    Color? primaryDarkColor,
    Color? onPrimaryColor,
    Color? paleGreenColor,
    Color? tertiaryTextColor,
    Color? lineColor,
    Color? inputBorderColor,
    Color? subtleBorderColor,
    Color? orangeColor,
    Color? dangerSurfaceColor,
    Color? dangerBorderColor,
    Color? peachColor,
    Color? onPeachColor,
    Color? purpleColor,
    Color? onPurpleColor,
    Color? reactionMineBackground,
    Color? reactionMineBorder,
    Color? scrimColor,
    Color? photoOverlayColor,
    Color? cameraStageColor,
    Color? navBarBackground,
    Color? navBarBorder,
    Color? shadowColor,
    List<Color>? avatarPalette,
  }) {
    return AppColors(
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      primaryTextColor: primaryTextColor ?? this.primaryTextColor,
      secondaryTextColor: secondaryTextColor ?? this.secondaryTextColor,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      paperColor: paperColor ?? this.paperColor,
      surfaceWhite: surfaceWhite ?? this.surfaceWhite,
      primaryDarkColor: primaryDarkColor ?? this.primaryDarkColor,
      onPrimaryColor: onPrimaryColor ?? this.onPrimaryColor,
      paleGreenColor: paleGreenColor ?? this.paleGreenColor,
      tertiaryTextColor: tertiaryTextColor ?? this.tertiaryTextColor,
      lineColor: lineColor ?? this.lineColor,
      inputBorderColor: inputBorderColor ?? this.inputBorderColor,
      subtleBorderColor: subtleBorderColor ?? this.subtleBorderColor,
      orangeColor: orangeColor ?? this.orangeColor,
      dangerSurfaceColor: dangerSurfaceColor ?? this.dangerSurfaceColor,
      dangerBorderColor: dangerBorderColor ?? this.dangerBorderColor,
      peachColor: peachColor ?? this.peachColor,
      onPeachColor: onPeachColor ?? this.onPeachColor,
      purpleColor: purpleColor ?? this.purpleColor,
      onPurpleColor: onPurpleColor ?? this.onPurpleColor,
      reactionMineBackground: reactionMineBackground ?? this.reactionMineBackground,
      reactionMineBorder: reactionMineBorder ?? this.reactionMineBorder,
      scrimColor: scrimColor ?? this.scrimColor,
      photoOverlayColor: photoOverlayColor ?? this.photoOverlayColor,
      cameraStageColor: cameraStageColor ?? this.cameraStageColor,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      navBarBorder: navBarBorder ?? this.navBarBorder,
      shadowColor: shadowColor ?? this.shadowColor,
      avatarPalette: avatarPalette ?? this.avatarPalette,
    );
  }
}
