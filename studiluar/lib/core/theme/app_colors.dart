import 'package:material_ui/material_ui.dart';

/// Token warna dari Figma (halaman Hi-Fi, frame "Fondasi hi-fi").
abstract final class AppColors {
  static const canvas = Color(0xFFF6F7FB);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE4E7F0);
  static const ink = Color(0xFF171B33);
  static const inkMuted = Color(0xFF646B85);

  static const primary = Color(0xFF2E4BD6);
  static const periwinkle = Color(0xFF6476FF);
  static const primaryTint = Color(0xFFE8EDFF);
  static const lavender = Color(0xFFF4EEFF);

  static const amber = Color(0xFFF5A524);
  static const amberTint = Color(0xFFFFF1D6);
  static const amberInk = Color(0xFF8A5A00);

  static const success = Color(0xFF1E9E6A);
  static const successTint = Color(0xFFE2F5EC);
  static const danger = Color(0xFFD64545);
  static const dangerTint = Color(0xFFFCE8E8);
  static const neutralTint = Color(0xFFEEF0F5);
}

abstract final class AppGradients {
  /// Latar header tiap tab, memudar ke kanvas.
  static const fajar = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE3E9FF), Color(0xFFF1ECFF), AppColors.canvas],
    stops: [0, 0.5, 1],
  );

  /// Hanya untuk satu elemen hero per layar.
  static const rute = LinearGradient(colors: [AppColors.primary, AppColors.periwinkle]);
}
