import 'package:flutter/material.dart';

import '../../app.dart';

final lightTheme = ThemeData(
  useMaterial3: true,
  fontFamily: AppTextStyles.fontFamily,
  brightness: Brightness.light,
  splashColor: Colors.transparent,
  scaffoldBackgroundColor: AppColors.defaultAppColor.backgroundColor,
  colorScheme: ColorScheme.light(
    primary: AppColors.defaultAppColor.primaryColor,
    onPrimary: AppColors.defaultAppColor.onPrimaryColor,
    secondary: AppColors.defaultAppColor.paleGreenColor,
    onSecondary: AppColors.defaultAppColor.primaryColor,
    surface: AppColors.defaultAppColor.paperColor,
    onSurface: AppColors.defaultAppColor.primaryTextColor,
    error: AppColors.defaultAppColor.orangeColor,
    onError: AppColors.defaultAppColor.onPrimaryColor,
    outline: AppColors.defaultAppColor.lineColor,
  ),
  dividerTheme: DividerThemeData(
    color: AppColors.defaultAppColor.lineColor,
    thickness: 1,
    space: 1,
  ),
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: AppColors.defaultAppColor.primaryColor,
    selectionColor: AppColors.defaultAppColor.paleGreenColor,
    selectionHandleColor: AppColors.defaultAppColor.primaryColor,
  ),
  appBarTheme: AppBarTheme(
    surfaceTintColor: Colors.transparent,
    backgroundColor: AppColors.defaultAppColor.backgroundColor,
    foregroundColor: AppColors.defaultAppColor.primaryTextColor,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: AppColors.defaultAppColor.paperColor,
    surfaceTintColor: Colors.transparent,
  ),
)..addAppColor(
    AppThemeType.light,
    AppColors.defaultAppColor,
  );

final darkTheme = ThemeData(
  useMaterial3: true,
  fontFamily: AppTextStyles.fontFamily,
  brightness: Brightness.dark,
  splashColor: Colors.transparent,
  scaffoldBackgroundColor: AppColors.darkThemeColor.backgroundColor,
  colorScheme: ColorScheme.dark(
    primary: AppColors.darkThemeColor.primaryColor,
    onPrimary: AppColors.darkThemeColor.onPrimaryColor,
    secondary: AppColors.darkThemeColor.paleGreenColor,
    onSecondary: AppColors.darkThemeColor.primaryColor,
    surface: AppColors.darkThemeColor.paperColor,
    onSurface: AppColors.darkThemeColor.primaryTextColor,
    error: AppColors.darkThemeColor.orangeColor,
    onError: AppColors.darkThemeColor.onPrimaryColor,
    outline: AppColors.darkThemeColor.lineColor,
  ),
  dividerTheme: DividerThemeData(
    color: AppColors.darkThemeColor.lineColor,
    thickness: 1,
    space: 1,
  ),
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: AppColors.darkThemeColor.primaryColor,
    selectionColor: AppColors.darkThemeColor.paleGreenColor,
    selectionHandleColor: AppColors.darkThemeColor.primaryColor,
  ),
  appBarTheme: AppBarTheme(
    surfaceTintColor: Colors.transparent,
    backgroundColor: AppColors.darkThemeColor.backgroundColor,
    foregroundColor: AppColors.darkThemeColor.primaryTextColor,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: AppColors.darkThemeColor.paperColor,
    surfaceTintColor: Colors.transparent,
  ),
)..addAppColor(
    AppThemeType.dark,
    AppColors.darkThemeColor,
  );

enum AppThemeType { light, dark }

extension ThemeDataExtensions on ThemeData {
  static final Map<AppThemeType, AppColors> _appColorMap = {};

  void addAppColor(AppThemeType type, AppColors appColor) {
    _appColorMap[type] = appColor;
  }

  AppColors get appColor {
    return _appColorMap[AppThemeSetting.currentAppThemeType] ?? AppColors.defaultAppColor;
  }
}

class AppThemeSetting {
  const AppThemeSetting._();
  static late AppThemeType currentAppThemeType = AppThemeType.light;
}
