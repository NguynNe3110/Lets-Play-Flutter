// ignore_for_file: avoid_hard_coded_colors
import 'package:flutter/material.dart';

/// Step 1: raw color values only, named by color family and shade.
/// Higher shade numbers are darker within this project's sampled palette;
/// they are not Material tonal values. Alpha suffixes use bytes from 0 to 255.
/// Assign UI roles in AppColors (step 2), then use those roles in widgets (step 3).
class AppPalette {
  const AppPalette._();

  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const ivory = Color(0xFFFFFEFA);

  static const neutral50 = Color(0xFFF7F6F2);
  static const neutral100 = Color(0xFFEFF4F0);
  static const neutral150 = Color(0xFFE0E6DD);
  static const neutral200 = Color(0xFFDCE5D7);
  static const neutral250 = Color(0xFFCBD6C5);
  static const neutral300 = Color(0xFFB8C7BE);
  static const neutral350 = Color(0xFF9FB0A7);
  static const neutral400 = Color(0xFF68756E);
  static const neutral450 = Color(0xFF526357);
  static const neutral500 = Color(0xFF385045);
  static const neutral550 = Color(0xFF2E4339);
  static const neutral600 = Color(0xFF2B3E35);
  static const neutral650 = Color(0xFF24372F);
  static const neutral700 = Color(0xFF1E2F28);
  static const neutral750 = Color(0xFF1E2E27);
  static const neutral800 = Color(0xFF182620);
  static const neutral850 = Color(0xFF111B17);

  static const green50 = Color(0xFFEAF1E9);
  static const green100 = Color(0xFFDCEBD8);
  static const green150 = Color(0xFFDCE8DC);
  static const green200 = Color(0xFF94B68A);
  static const green250 = Color(0xFF5BA388);
  static const green300 = Color(0xFF245C49);
  static const green350 = Color(0xFF264033);
  static const green400 = Color(0xFF2A3E33);
  static const green450 = Color(0xFF173F32);
  static const green500 = Color(0xFF21352D);
  static const green550 = Color(0xFF182B23);
  static const green600 = Color(0xFF17241E);
  static const green650 = Color(0xFF0D1713);
  static const green700 = Color(0xFF08100D);

  static const orange50 = Color(0xFFFFF5EF);
  static const orange100 = Color(0xFFFAEDE3);
  static const orange150 = Color(0xFFEED7CA);
  static const orange200 = Color(0xFFF2C8B3);
  static const orange250 = Color(0xFFE07A63);
  static const orange300 = Color(0xFFAE422C);
  static const orange350 = Color(0xFF7D432F);
  static const orange400 = Color(0xFF59342B);
  static const orange450 = Color(0xFF331F1A);

  static const purple50 = Color(0xFFEEEAF6);
  static const purple100 = Color(0xFFD1C8EB);
  static const purple150 = Color(0xFF62577C);
  static const purple200 = Color(0xFF342E45);
  static const purple250 = Color(0xFF2A2636);

  static const teal50 = Color(0xFFD8E6E7);
  static const teal100 = Color(0xFF273D40);

  static const sand50 = Color(0xFFF3E8CF);
  static const sand100 = Color(0xFF433B27);

  static const brown50 = Color(0xFFE7DDD6);
  static const brown100 = Color(0xFF3E342F);
  static const brown150 = Color(0xFF423128);
  static const brown200 = Color(0xFF362820);

  // Translucent variants of the same raw colors.
  static const green550Alpha128 = Color(0x80182B23);
  static const green600Alpha184 = Color(0xB817241E);
  static const ivoryAlpha242 = Color(0xF2FFFEFA);
  static const green300Alpha26 = Color(0x1A245C49);
  static const neutral650Alpha26 = Color(0x1A24372F);
  static const green700Alpha179 = Color(0xB308100D);
  static const green650Alpha204 = Color(0xCC0D1713);
  static const neutral800Alpha242 = Color(0xF2182620);
  static const green250Alpha51 = Color(0x335BA388);
  static const blackAlpha77 = Color(0x4D000000);
}
