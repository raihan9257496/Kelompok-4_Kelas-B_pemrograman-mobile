import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';

/// Avatar bulat berisi inisial. [hero] memakai gradient Rute (hanya satu per layar).
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.initials, this.size = 44, this.hero = false})
    : icon = null;

  const InitialsAvatar.icon({
    super.key,
    required IconData this.icon,
    this.size = 64,
    this.hero = true,
  }) : initials = '';

  final String initials;
  final IconData? icon;
  final double size;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final fg = hero ? Colors.white : AppColors.primary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: hero ? null : AppColors.surface,
        gradient: hero ? AppGradients.rute : null,
      ),
      child: icon != null
          ? Icon(icon, color: fg, size: size * 0.4)
          : Text(initials, style: (hero ? AppText.h3 : AppText.label).copyWith(color: fg)),
    );
  }
}
