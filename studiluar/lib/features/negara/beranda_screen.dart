import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/string_ext.dart';
import '../../core/router/routes.dart';
import '../../core/state/ui_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../data/models/negara.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/list_row.dart';
import '../../widgets/motion.dart';
import '../../widgets/search_field.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/tab_header.dart';
import '../auth/auth_provider.dart';
import 'jelajah_provider.dart';
import 'widgets/deadline_hero.dart';
import 'widgets/negara_row.dart';

/// Layar utama tab Negara (frame "Beranda · Negara").
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  static const _jumlahPopuler = 5;

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthProvider, AppUser?>((a) => a.user);
    final jelajah = context.watch<JelajahProvider>();

    return RefreshIndicator(
      onRefresh: () => jelajah.muat(segarkan: true),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          TabHeader(
            greeting: user == null ? null : 'Halo, ${user.nama.firstWord}',
            title: 'Mau kuliah di mana?',
            trailing: user == null ? null : InitialsAvatar(initials: user.nama.initials),
            child: SearchField(
              hint: 'Cari negara atau kampus',
              onTap: () => context.push(Routes.cari),
            ),
          ),
          const DeadlineHero(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: SectionHeader(title: 'Jelajah per benua'),
          ),
          const SizedBox(height: 12),
          const BenuaChipBar(),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Column(
              children: [
                SectionHeader(
                  title: 'Negara populer',
                  trailing: 'Lihat semua',
                  onTrailingTap: () => context.push(Routes.negaraSemua),
                ),
                const SizedBox(height: 12),
                switch (jelajah.negara) {
                  UiLoading() => const ListCard(
                    children: [SkeletonRow(), SkeletonRow(), SkeletonRow()],
                  ),
                  UiError(:final pesan) => EmptyState.error(
                    pesan: pesan,
                    onRetry: () => jelajah.muatNegara(),
                  ),
                  UiSuccess() => _DaftarPopuler(
                    jelajah.terurutPopuler.take(_jumlahPopuler).toList(),
                  ),
                },
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DaftarPopuler extends StatelessWidget {
  const _DaftarPopuler(this.negara);

  final List<Negara> negara;

  @override
  Widget build(BuildContext context) {
    if (negara.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Belum ada negara di benua ini.',
          style: AppText.caption.copyWith(color: AppColors.inkMuted),
        ),
      );
    }
    return ListCard(
      children: [
        for (final (i, n) in negara.indexed) MunculBertahap(urutan: i, child: NegaraRow(n)),
      ],
    );
  }
}

/// Chip "Semua" + benua, terhubung ke filter di [JelajahProvider].
class BenuaChipBar extends StatelessWidget {
  const BenuaChipBar({super.key});

  @override
  Widget build(BuildContext context) {
    final jelajah = context.watch<JelajahProvider>();
    return ChipBar<Benua?>(
      options: const [null, ...Benua.values],
      selected: jelajah.benua,
      labelOf: (b) => b?.label ?? 'Semua',
      onSelected: jelajah.pilihBenua,
    );
  }
}
