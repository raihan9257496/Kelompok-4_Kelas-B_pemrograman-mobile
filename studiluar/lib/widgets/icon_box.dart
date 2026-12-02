import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// [amber] hanya untuk hal yang berkaitan dengan waktu (pengingat deadline).
enum IconBoxTone { neutral, primary, danger, amber }

/// Ikon di dalam kotak membulat atau lingkaran berwarna tint.
/// Dipakai di menu Profil (36), kartu deadline (44), ajakan login (48), dan empty state (64).
class IconBox extends StatelessWidget {
  const IconBox(
    this.icon, {
    super.key,
    this.size = 36,
    this.tone = IconBoxTone.neutral,
    this.circle = false,
  });

  final IconData icon;
  final double size;
  final IconBoxTone tone;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      IconBoxTone.neutral => (AppColors.neutralTint, AppColors.inkMuted),
      IconBoxTone.primary => (AppColors.primaryTint, AppColors.primary),
      IconBoxTone.danger => (AppColors.dangerTint, AppColors.danger),
      IconBoxTone.amber => (AppColors.amberTint, AppColors.amberInk),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(12),
      ),
      child: Icon(icon, size: size * 0.48, color: fg),
    );
  }
}
