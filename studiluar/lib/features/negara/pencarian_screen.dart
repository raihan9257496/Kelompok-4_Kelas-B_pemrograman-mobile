import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/state/ui_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/search_field.dart';
import '../../widgets/sliver_list_card.dart';
import '../kampus/widgets/kampus_row.dart';
import 'jelajah_provider.dart';
import 'pencarian_provider.dart';
import 'widgets/negara_row.dart';

/// Cari negara atau kampus dari Beranda.
class PencarianScreen extends StatelessWidget {
  const PencarianScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PencarianProvider(context.read<JelajahProvider>(), getIt()),
      child: const _Isi(),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi();

  @override
  Widget build(BuildContext context) {
    final cari = context.watch<PencarianProvider>();
    final jelajah = context.watch<JelajahProvider>();

    return Scaffold(
      appBar: AppTopBar(
        titleWidget: SearchField(
          hint: 'Cari negara atau kampus',
          autofocus: true,
          onChanged: cari.ubahQuery,
        ),
      ),
      body: switch (cari.hasil) {
        UiLoading() => const SizedBox.shrink(),
        UiError(:final pesan) => EmptyState.error(pesan: pesan, onRetry: () => cari.ubahQuery('')),
        UiSuccess(:final data) when data.query.length < PencarianProvider.minHuruf =>
          const EmptyState(
            icon: AppIcons.search,
            title: 'Cari negara atau kampus',
            message: 'Ketik minimal 2 huruf, misalnya "Jepang" atau "Kyoto".',
          ),
        UiSuccess(:final data) when data.tidakAda && jelajah.datasetSiap => const EmptyState(
          icon: AppIcons.searchX,
          title: 'Tidak ditemukan',
          message: 'Coba kata kunci lain.',
        ),
        UiSuccess(:final data) => CustomScrollView(
          slivers: [
            if (data.negara.isNotEmpty) ...[
              _judul('Negara'),
              _padded(
                SliverListCard(
                  itemCount: data.negara.length,
                  itemBuilder: (_, i) => NegaraRow(data.negara[i]),
                ),
              ),
            ],
            _judul('Kampus'),
            if (!jelajah.datasetSiap)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  child: Text(
                    'Data kampus masih disiapkan. Coba lagi sebentar.',
                    style: AppText.caption.copyWith(color: AppColors.inkMuted),
                  ),
                ),
              )
            else if (data.kampus.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  child: Text(
                    'Tidak ada kampus yang cocok.',
                    style: AppText.caption.copyWith(color: AppColors.inkMuted),
                  ),
                ),
              )
            else
              _padded(
                SliverListCard(
                  itemCount: data.kampus.length,
                  itemBuilder: (_, i) {
                    final k = data.kampus[i];
                    return KampusRow(k, subtitle: jelajah.byKode(k.kodeNegara)?.nama ?? k.negara);
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      },
    );
  }

  Widget _judul(String teks) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.page, 16, AppSpacing.page, 12),
    sliver: SliverToBoxAdapter(child: SectionHeader(title: teks)),
  );

  Widget _padded(Widget sliver) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
    sliver: sliver,
  );
}
