import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';
import 'kode_box.dart';

/// Baris 68 px dengan kotak kode/inisial, judul, subjudul, dan chevron (HF/CountryRow).
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.leading,
    required this.title,
    this.leadingGambar,
    this.leadingPenuh = false,
    this.leadingHeroTag,
    this.subtitle,
    this.subtitleWidget,
    this.onTap,
  });

  /// Teks pendek di kotak kiri, misalnya "JP" atau "KU". Jadi cadangan [leadingGambar].
  final String leading;

  /// Bendera ([leadingPenuh] true) atau logo kampus, lihat [KodeBox].
  final String? leadingGambar;
  final bool leadingPenuh;

  /// Tag Hero kotak kiri, lihat [KodeBox.heroTag].
  final Object? leadingHeroTag;
  final String title;
  final String? subtitle;

  /// Pengganti [subtitle], misalnya skeleton saat jumlah kampus masih dimuat.
  final Widget? subtitleWidget;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            KodeBox(leading, gambar: leadingGambar, penuh: leadingPenuh, heroTag: leadingHeroTag),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitleWidget != null)
                    subtitleWidget!
                  else if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppText.caption.copyWith(color: AppColors.inkMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              const Icon(AppIcons.chevronRight, size: 22, color: AppColors.inkMuted),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kartu putih radius 20 berisi baris-baris yang dipisah garis tipis.
/// Dipakai untuk daftar negara/kampus ([ListRow]) dan menu Profil ([MenuTile]).
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children, this.dividerIndent = 16});

  final List<Widget> children;

  /// Jarak kiri garis pemisah. Menu Profil memakai 64 (sejajar teks setelah ikon).
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) Divider(indent: dividerIndent, endIndent: 16),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
