import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppStyles {
  const AppStyles._();

  // Font Families
  static const String fontFamily = 'NotoSans';
  static const String fontHiraginoKakuProW6 = fontFamily;
  static const String fontHiraginoKakuStd = fontFamily;

  static TextStyle h40({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w800,
    double? height,
  }) => _textStyle(40, 48, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle h1({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w800,
    double? height,
  }) => headlineLarge(
    fontFamily: fontFamily,
    color: color,
    fontWeight: fontWeight,
    height: height,
  );

  static TextStyle h2({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
    double? height,
  }) => _textStyle(24, 32, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle headlineLarge({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w800,
    double? height,
  }) => _textStyle(28, 36, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle titleLarge({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w800,
    double? height,
  }) => _textStyle(22, 30, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle h3({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
    double? height,
  }) => titleLarge(
    fontFamily: fontFamily,
    color: color,
    fontWeight: fontWeight,
    height: height,
  );

  static TextStyle h4({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
    double? height,
  }) => titleMedium(
    fontFamily: fontFamily,
    color: color,
    fontWeight: fontWeight,
    height: height,
  );

  static TextStyle h5({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w600,
    double? height,
  }) => _textStyle(16, 24, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle titleMedium({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
    double? height,
  }) => _textStyle(18, 26, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle bodyLarge({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
  }) => _textStyle(16, 24, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle bodyMedium({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
  }) => _textStyle(14, 21, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle bodySmall({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
  }) => _textStyle(12, 18, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle caption({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textSecondary,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
  }) => _textStyle(12, 16, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle labelLarge({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
    double? height,
  }) => _textStyle(14, 20, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle labelMedium({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
    double? height,
  }) => _textStyle(13, 18, color, fontWeight, height, fontFamily: fontFamily);

  static TextStyle labelSmall({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
    double? height,
  }) => _textStyle(12, 16, color, fontWeight, height, fontFamily: fontFamily);

  // Button Styles
  static TextStyle buttonLarge({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.white,
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      labelLarge(fontFamily: fontFamily, color: color, fontWeight: fontWeight);

  static TextStyle buttonMedium({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.white,
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      labelMedium(fontFamily: fontFamily, color: color, fontWeight: fontWeight);

  static TextStyle buttonSmall({
    String fontFamily = AppStyles.fontFamily,
    Color color = AppColors.white,
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      labelSmall(fontFamily: fontFamily, color: color, fontWeight: fontWeight);

  static TextStyle _textStyle(
    double fontSize,
    double lineHeight,
    Color color,
    FontWeight fontWeight,
    double? height, {
    required String fontFamily,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height ?? lineHeight / fontSize,
      letterSpacing: 0,
    );
  }
}
