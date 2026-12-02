import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';
import 'icon_box.dart';

/// Baris menu Profil: kotak ikon 36, label, dan chevron/badge.
/// Bungkus dengan `ListCard(dividerIndent: 64)`.
class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Default: chevron kalau [onTap] ada.
  final Widget? trailing;

  /// Merah hanya untuk aksi merusak (hapus, keluar).
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = danger ? AppColors.danger : AppColors.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        child: Row(
          children: [
            IconBox(icon, tone: danger ? IconBoxTone.danger : IconBoxTone.neutral),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: AppText.bodyStrong.copyWith(color: fg)),
            ),
            trailing ??
                (onTap != null && !danger
                    ? const Icon(AppIcons.chevronRight, size: 24, color: AppColors.inkMuted)
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}
