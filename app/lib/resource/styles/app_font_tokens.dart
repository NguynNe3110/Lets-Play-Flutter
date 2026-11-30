// ignore_for_file: avoid_hard_coded_text_style
import 'package:flutter/material.dart';

/// Level 1: raw typography values. No heading, body, or button roles.
/// The font family and weights must match the registration in pubspec.yaml.
/// Assign roles in AppTextStyles (level 2); use those roles in UI (level 3).
class AppFontTokens {
  const AppFontTokens._();

  static const beVietnamPro = 'BeVietnamPro';

  static const regular = FontWeight.w400;
  static const medium = FontWeight.w500;
  static const semiBold = FontWeight.w600;
  static const bold = FontWeight.w700;

  // Logical pixels before the existing responsive sizing is applied.
  static const size10 = 10.0;
  static const size12 = 12.0;
  static const size13 = 13.0;
  static const size14 = 14.0;
  static const size15 = 15.0;
  static const size16 = 16.0;
  static const size20 = 20.0;
  static const size25 = 25.0;

  // Line height multipliers: 120 means 120% of the font size.
  static const lineHeight120 = 1.2;
  static const lineHeight125 = 1.25;
  static const lineHeight130 = 1.3;
  static const lineHeight135 = 1.35;
  static const lineHeight140 = 1.4;
  static const lineHeight145 = 1.45;

  // Letter spacing in logical pixels.
  static const tracking003 = 0.03;
  static const trackingMinus02 = -0.2;
  static const trackingMinus04 = -0.4;
  static const trackingMinus05 = -0.5;

  static const tabularFigures = <FontFeature>[FontFeature.tabularFigures()];
}
