import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/state/ui_state.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/list_row.dart';
import '../../widgets/search_field.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/sliver_list_card.dart';
import 'beranda_screen.dart';
import 'jelajah_provider.dart';
import 'widgets/negara_row.dart';

/// "Lihat semua": semua negara, bisa difilter benua dan dicari.
class NegaraListScreen extends StatefulWidget {
  const NegaraListScreen({super.key});

  @override
  State<NegaraListScreen> createState() => _NegaraListScreenState();
}

class _NegaraListScreenState extends State<NegaraListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final jelajah = context.watch<JelajahProvider>();
    final list = jelajah.cari(_query);

    return Scaffold(
      appBar: const AppTopBar(title: 'Semua negara'),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 12),
              child: SearchField(hint: 'Cari negara', onChanged: (q) => setState(() => _query = q)),
            ),
          ),
          const SliverToBoxAdapter(child: BenuaChipBar()),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 24),
            sliver: switch (jelajah.negara) {
              UiLoading() => const SliverToBoxAdapter(
                child: ListCard(children: [SkeletonRow(), SkeletonRow(), SkeletonRow()]),
              ),
              UiError(:final pesan) => SliverToBoxAdapter(
                child: EmptyState.error(pesan: pesan, onRetry: jelajah.muatNegara),
              ),
              UiSuccess() when list.isEmpty => const SliverToBoxAdapter(
                child: EmptyState(
                  icon: AppIcons.searchX,
                  title: 'Tidak ditemukan',
                  message: 'Coba kata kunci atau benua lain.',
                ),
              ),
              UiSuccess() => SliverListCard(
                itemCount: list.length,
                itemBuilder: (_, i) => NegaraRow(list[i]),
              ),
            },
          ),
        ],
      ),
    );
  }
}
