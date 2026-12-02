import 'package:material_ui/material_ui.dart';

import '../../../core/utils/gambar.dart';
import '../../../core/extensions/string_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/incaran.dart';
import '../../../widgets/kode_box.dart';
import '../../../widgets/status_badge.dart';

/// Kartu kampus incaran: inisial, nama, negara, status, bar progres, dan keterangan.
class IncaranCard extends StatelessWidget {
  const IncaranCard(this.incaran, {super.key, this.onTap});

  final Incaran incaran;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final i = incaran;
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);
    return Material(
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
                children: [
                  KodeBox(i.nama.initials, size: 42, gambar: Gambar.logoKampus(i.kampusId)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(i.nama, style: AppText.h3),
                        if (i.namaNegara != null) Text(i.namaNegara!, style: muted),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusBadge(i.status),
                ],
              ),
              const SizedBox(height: 12),
              ProgresSegmen(i.status),
              const SizedBox(height: 12),
              Text(i.keterangan, style: muted),
            ],
          ),
        ),
      ),
    );
  }
}
