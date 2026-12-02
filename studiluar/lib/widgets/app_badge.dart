import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';

/// Amber hanya untuk waktu (deadline ≤ 30 hari). Status incaran tidak memakai amber.
/// [amberSolid] khusus badge waktu di atas gradient Rute.
enum BadgeTone { neutral, primary, success, amber, amberSolid }

class AppBadge extends StatelessWidget {
  const AppBadge(this.label, {super.key, this.tone = BadgeTone.neutral});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      BadgeTone.neutral => (AppColors.neutralTint, AppColors.inkMuted),
      BadgeTone.primary => (AppColors.primaryTint, AppColors.primary),
      BadgeTone.success => (AppColors.successTint, AppColors.success),
      BadgeTone.amber => (AppColors.amberTint, AppColors.amberInk),
      BadgeTone.amberSolid => (AppColors.amber, AppColors.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.badge)),
      child: Text(label, style: AppText.label.copyWith(color: fg)),
    );
  }
}
