import 'package:flutter/material.dart';

/// 「Matchday Navy」のデザイントークン
class AppColors {
  const AppColors._();

  static const navyDeep = Color(0xFF071A33);
  static const navy = Color(0xFF0D2D55);
  static const navyLight = Color(0xFF123F73);
  static const surface = Color(0xFF0B2749);

  static const panel = Color(0xB8081C37); // rgba(8,28,55,0.72)
  static const border = Color(0x80A0D2FF); // rgba(160,210,255,0.50)
  static const divider = Color(0x38A0D2FF);
  static const fieldFill = Color(0x14FFFFFF);
  static const chipFill = Color(0x24FFFFFF);

  static const text = Color(0xFFFFFFFF);
  static const textSub = Color(0xFFCFE7FF);
  static const textHint = Color(0xFF9FC6EE);
  static const kicker = Color(0xFF9FD0FF);
  static const danger = Color(0xFFFFB3BA);

  static const tokyoBlue = Color(0xFF2F7DE1);
  static const tokyoRed = Color(0xFFE63946);
}

/// これより広い画面はデスクトップ向けの配置にする
const double wideBreakpoint = 600;

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.kicker,
    onPrimary: AppColors.navy,
    secondary: AppColors.kicker,
    onSecondary: AppColors.navy,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textSub,
    outline: AppColors.border,
    error: AppColors.danger,
    onError: AppColors.navy,
  );
  const dialogShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(22)),
    side: BorderSide(color: AppColors.border),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.navyDeep,
    canvasColor: AppColors.surface,
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: dialogShape,
    ),
    popupMenuTheme: const PopupMenuThemeData(color: AppColors.surface),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFFDFEEFF),
      contentTextStyle: TextStyle(color: AppColors.navy),
      behavior: SnackBarBehavior.floating,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.kicker,
    ),
  );
}
