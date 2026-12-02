import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Skala tipografi Plus Jakarta Sans. Letter spacing di Figma dalam persen ukuran font.
abstract final class AppText {
  static TextStyle _style(double size, FontWeight weight, double height, double spacingPercent) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: size * spacingPercent / 100,
      color: AppColors.ink,
    );
  }

  static final display = _style(28, FontWeight.w700, 1.2, -2);
  static final h1 = _style(24, FontWeight.w700, 1.25, -1.5);
  static final h2 = _style(20, FontWeight.w600, 1.3, -1);
  static final h3 = _style(17, FontWeight.w600, 1.35, -0.5);
  static final body = _style(15, FontWeight.w400, 1.5, 0);
  static final bodyStrong = _style(15, FontWeight.w600, 1.5, 0);
  static final caption = _style(13, FontWeight.w400, 1.45, 0);
  static final label = _style(12, FontWeight.w600, 1.3, 0.2);
}
