import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/locator.dart';
import '../../../core/extensions/format_ext.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/beasiswa.dart';
import '../../../data/repositories/beasiswa_repository.dart';
import '../../../widgets/cached_stream_builder.dart';
import '../../../widgets/deadline_badge.dart';
import '../../../widgets/hero_card.dart';
import '../../../widgets/skeleton.dart';

/// Kartu hero Beranda: beasiswa yang masih buka dengan deadline terdekat.
/// Satu-satunya elemen bergradient Rute di Beranda. Disembunyikan kalau tidak ada data.
class DeadlineHero extends StatelessWidget {
  const DeadlineHero({super.key});

  static const _padding = EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, 24);

  @override
  Widget build(BuildContext context) {
    return CachedStreamBuilder<Beasiswa?>(
      create: () => getIt<BeasiswaRepository>().watchDeadlineTerdekat(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: _padding,
            child: SkeletonBox(height: 154, radius: AppRadius.card),
          );
        }
        final b = snap.data;
        if (b == null) return const SizedBox.shrink();
        final putihPudar = AppText.caption.copyWith(color: Colors.white.withValues(alpha: 0.85));
        return Padding(
          padding: _padding,
          child: HeroCard(
            onTap: () => context.push(Routes.detailBeasiswa(b.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(AppIcons.clock, size: 20, color: Colors.white),
                    const SizedBox(width: 6),
                    Text('Deadline terdekat', style: putihPudar),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  b.nama,
                  style: AppText.h3.copyWith(color: Colors.white),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  '${b.namaNegara}, ${b.jenjang}, ditutup ${b.deadline.tanggal}',
                  style: putihPudar,
                ),
                const SizedBox(height: 12),
                DeadlineBadge(deadline: b.deadline, diAtasGradient: true),
              ],
            ),
          ),
        );
      },
    );
  }
}
