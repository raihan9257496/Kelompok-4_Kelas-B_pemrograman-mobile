import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

enum CircleIconTone { surface, neutral, danger }

/// Tombol ikon bulat: kembali di top bar (40, putih), edit/hapus di kartu admin (36).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 36,
    this.tone = CircleIconTone.neutral,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final CircleIconTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      CircleIconTone.surface => (AppColors.surface, AppColors.ink),
      CircleIconTone.neutral => (AppColors.neutralTint, AppColors.ink),
      CircleIconTone.danger => (AppColors.dangerTint, AppColors.danger),
    };
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Icon(icon, size: size * 0.5, color: fg),
          ),
        ),
      ),
    );
  }
}
