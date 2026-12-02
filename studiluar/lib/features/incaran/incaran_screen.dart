import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/state/ui_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/incaran.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_chip.dart';
import '../../widgets/auth_cta.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/motion.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/tab_header.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_state.dart';
import 'incaran_provider.dart';
import 'widgets/incaran_card.dart';
import 'widgets/incaran_sheet.dart';

/// Tab Incaran: progres pendaftaran dan daftar kampus yang disimpan.
class IncaranScreen extends StatelessWidget {
  const IncaranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isGuest = context.select<AuthProvider, bool>((a) => a.state is AuthGuest);
    if (isGuest) {
      return const Column(
        children: [
          TabHeader(title: 'Incaran saya'),
          Expanded(
            child: EmptyState(
              icon: AppIcons.bookmark,
              title: 'Masuk untuk menyimpan incaran',
              message: 'Simpan kampus incaran dan pantau status pendaftarannya.',
              actions: [AuthCtaButtons()],
            ),
          ),
        ],
      );
    }

    final p = context.watch<IncaranProvider>();
    final semua = p.semua;
    final list = p.terfilter;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: TabHeader(
            title: 'Incaran saya',
            subtitle: semua.isEmpty
                ? null
                : '${semua.length} kampus, ${p.jumlahSudahDaftar} sudah mendaftar',
          ),
        ),
        ...switch (p.state) {
          UiLoading() => [
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
              sliver: SliverToBoxAdapter(child: SkeletonBox(height: 128, radius: AppRadius.card)),
            ),
          ],
          UiError(:final pesan) => [
            SliverToBoxAdapter(
              child: EmptyState.error(pesan: pesan, onRetry: p.muatUlang),
            ),
          ],
          UiSuccess() when semua.isEmpty => [
            SliverToBoxAdapter(
              child: EmptyState(
                icon: AppIcons.bookmark,
                title: 'Belum ada kampus incaran',
                message: 'Simpan kampus dari halaman detail kampus.',
                actions: [
                  AppButton.tonal(
                    label: 'Jelajah kampus',
                    expand: false,
                    onPressed: () => context.go(Routes.negara),
                  ),
                ],
              ),
            ),
          ],
          UiSuccess() => [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 14),
              sliver: SliverToBoxAdapter(child: _HeroProgres(p)),
            ),
            SliverToBoxAdapter(
              child: ChipBar<StatusIncaran?>(
                options: const [null, ...StatusIncaran.values],
                selected: p.filter,
                labelOf: (s) => s?.label ?? 'Semua',
                onSelected: p.pilihFilter,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 14)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 24),
              sliver: list.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Belum ada kampus dengan status ini.',
                          style: AppText.caption.copyWith(color: AppColors.inkMuted),
                        ),
                      ),
                    )
                  : SliverList.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, i) => MunculBertahap(
                        urutan: i,
                        child: IncaranCard(
                          list[i],
                          onTap: () => showIncaranSheet(context, list[i].kampusId),
                        ),
                      ),
                    ),
            ),
          ],
        },
      ],
    );
  }
}

/// Kartu hero Incaran: satu-satunya elemen bergradient Rute di layar ini.
class _HeroProgres extends StatelessWidget {
  const _HeroProgres(this.p);

  final IncaranProvider p;

  @override
  Widget build(BuildContext context) {
    final putih = Colors.white;
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progres pendaftaran',
            style: AppText.label.copyWith(color: putih.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 12),
          AngkaBerjalan(
            p.jumlahSudahDaftar,
            builder: (n) => Text(
              '$n dari ${p.semua.length} sudah daftar',
              style: AppText.h2.copyWith(color: putih),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in StatusIncaran.values)
                if (p.jumlahStatus(s) > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: putih.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Text(
                      '${s.labelPendek} ${p.jumlahStatus(s)}',
                      style: AppText.label.copyWith(color: putih),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
