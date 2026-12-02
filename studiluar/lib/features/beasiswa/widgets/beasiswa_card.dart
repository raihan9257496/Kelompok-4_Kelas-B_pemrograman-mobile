import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/format_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/beasiswa.dart';
import '../../../widgets/deadline_badge.dart';

/// Kartu beasiswa untuk tab Beasiswa dan panel admin.
/// Beasiswa yang sudah ditutup diredupkan (opacity 0,6) kecuali [redupkanDitutup] false.
class BeasiswaCard extends StatelessWidget {
  const BeasiswaCard(
    this.beasiswa, {
    super.key,
    this.onTap,
    this.trailing,
    this.subtitle,
    this.footer,
    this.redupkanDitutup = true,
  });

  final Beasiswa beasiswa;
  final VoidCallback? onTap;

  /// Di kanan judul, misalnya badge "Diikuti" atau tombol edit/hapus.
  final Widget? trailing;

  /// Default: "Jepang, S2, ditanggung penuh".
  final String? subtitle;

  /// Di kanan badge deadline. Default: ikon kalender + tanggal.
  final Widget? footer;
  final bool redupkanDitutup;

  @override
  Widget build(BuildContext context) {
    final b = beasiswa;
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);
    final sub = subtitle ?? [b.namaNegara, b.jenjang, ?b.cakupan?.toLowerCase()].join(', ');

    return Opacity(
      opacity: b.ditutup && redupkanDitutup ? 0.6 : 1,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(b.nama, style: AppText.h3)),
                    if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                  ],
                ),
                const SizedBox(height: 8),
                Text(sub, style: muted),
                const SizedBox(height: 8),
                Row(
                  children: [
                    DeadlineBadge(deadline: b.deadline),
                    const SizedBox(width: 8),
                    Expanded(
                      child:
                          footer ??
                          Row(
                            children: [
                              const Icon(AppIcons.calendar, size: 16, color: AppColors.inkMuted),
                              const SizedBox(width: 6),
                              // Fleksibel supaya tidak meluap saat ukuran font HP diperbesar.
                              Flexible(
                                child: Text(
                                  b.deadline.tanggal,
                                  style: muted,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
