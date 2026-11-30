// ignore_for_file: avoid_hard_coded_text_style
import 'package:flutter/material.dart';

import '../../app.dart';
import 'app_font_tokens.dart';

/// Level 2: assigns raw AppFontTokens values to Kèo text roles.
/// Theme and widgets consume these roles in level 3.
class AppTextStyles {
  AppTextStyles._();

  static const fontFamily = AppFontTokens.beVietnamPro;

  static const _baseTextStyle = TextStyle(
    fontFamily: fontFamily,
    letterSpacing: AppFontTokens.tracking003,
  );

  static TextStyle s14w400Primary({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      _baseTextStyle.merge(
        TextStyle(
          fontSize: AppFontTokens.size14.responsive(tablet: tablet, ultraTablet: ultraTablet),
          fontWeight: AppFontTokens.regular,
          color: color ?? AppColors.current.primaryTextColor,
        ),
      );

  static TextStyle s14w400Secondary({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      _baseTextStyle.merge(
        TextStyle(
          fontSize: AppFontTokens.size14.responsive(tablet: tablet, ultraTablet: ultraTablet),
          fontWeight: AppFontTokens.regular,
          color: color ?? AppColors.current.secondaryTextColor,
        ),
      );

  static TextStyle h1({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size25.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.bold,
        height: AppFontTokens.lineHeight120,
        letterSpacing: AppFontTokens.trackingMinus05,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle h2({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size20.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.bold,
        height: AppFontTokens.lineHeight130,
        letterSpacing: AppFontTokens.trackingMinus04,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle h3({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size16.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.semiBold,
        height: AppFontTokens.lineHeight135,
        letterSpacing: AppFontTokens.trackingMinus02,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle body({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size15.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.regular,
        height: AppFontTokens.lineHeight145,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle bodyStrong({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size15.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.semiBold,
        height: AppFontTokens.lineHeight145,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle sub({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size14.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.regular,
        height: AppFontTokens.lineHeight145,
        color: color ?? AppColors.current.secondaryTextColor,
      );

  static TextStyle subStrong({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size14.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.semiBold,
        height: AppFontTokens.lineHeight140,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle button({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size13.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.semiBold,
        height: AppFontTokens.lineHeight125,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle buttonPrimary({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size13.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.bold,
        height: AppFontTokens.lineHeight125,
        color: color ?? AppColors.current.onPrimaryColor,
      );

  static TextStyle buttonSmall({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size12.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.semiBold,
        height: AppFontTokens.lineHeight125,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle tiny({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size12.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.regular,
        height: AppFontTokens.lineHeight135,
        color: color ?? AppColors.current.secondaryTextColor,
      );

  static TextStyle tinyStrong({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size12.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.semiBold,
        height: AppFontTokens.lineHeight135,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle micro({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size10.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.semiBold,
        height: AppFontTokens.lineHeight120,
        color: color ?? AppColors.current.secondaryTextColor,
      );

  static TextStyle statValue({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size20.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.bold,
        height: AppFontTokens.lineHeight125,
        fontFeatures: AppFontTokens.tabularFigures,
        color: color ?? AppColors.current.primaryTextColor,
      );

  static TextStyle amount({
    Color? color,
    double? tablet,
    double? ultraTablet,
  }) =>
      TextStyle(
        fontSize: AppFontTokens.size14.responsive(tablet: tablet, ultraTablet: ultraTablet),
        fontWeight: AppFontTokens.semiBold,
        height: AppFontTokens.lineHeight130,
        fontFeatures: AppFontTokens.tabularFigures,
        color: color ?? AppColors.current.primaryTextColor,
      );
}
