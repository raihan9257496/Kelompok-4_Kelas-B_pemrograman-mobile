import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/state/ui_state.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/motion.dart';
import '../../widgets/search_field.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/tab_header.dart';
import '../../data/models/beasiswa.dart';
import '../../widgets/app_badge.dart';
import 'beasiswa_provider.dart';
import 'ikuti_provider.dart';
import 'widgets/beasiswa_card.dart';

/// Kartu beasiswa dengan badge "Diikuti" kalau pengguna mengikutinya.
class _Kartu extends StatelessWidget {
  const _Kartu(this.b);

  final Beasiswa b;

  @override
  Widget build(BuildContext context) {
    final diikuti = context.select<IkutiProvider, bool>((p) => p.isIkuti(b.id));
    return BeasiswaCard(
      b,
      trailing: diikuti ? const AppBadge('Diikuti', tone: BadgeTone.primary) : null,
      onTap: () => context.push(Routes.detailBeasiswa(b.id)),
    );
  }
}

/// Tab Beasiswa: cari, filter negara dan jenjang, lalu buka detail.
/// [negara] dari route (`/beasiswa?negara=JP`, misalnya dari notifikasi) langsung jadi filter.
class BeasiswaScreen extends StatefulWidget {
  const BeasiswaScreen({super.key, this.negara});

  final String? negara;

  @override
  State<BeasiswaScreen> createState() => _BeasiswaScreenState();
}

class _BeasiswaScreenState extends State<BeasiswaScreen> {
  @override
  void initState() {
    super.initState();
    _terapkanNegara();
  }

  @override
  void didUpdateWidget(BeasiswaScreen old) {
    super.didUpdateWidget(old);
    if (widget.negara != old.negara) _terapkanNegara();
  }

  void _terapkanNegara() {
    final kode = widget.negara;
    if (kode == null) return;
    // Setelah frame: provider tidak boleh memberi tahu pendengar di tengah build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BeasiswaProvider>().tampilkanNegara(kode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BeasiswaProvider>();
    final list = p.terfilter;
    // Filter hanya berguna kalau sudah ada beasiswa.
    final adaData = p.semua.dataOrNull?.isNotEmpty ?? false;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: TabHeader(
            title: 'Beasiswa',
            subtitle: 'Dikurasi admin. Ikuti untuk dapat pengingat deadline.',
            child: SearchField(hint: 'Cari beasiswa', onChanged: p.cari),
          ),
        ),
        if (adaData) ...[
          SliverToBoxAdapter(
            child: ChipBar<String?>(
              options: [null, ...p.pilihanNegara.map((n) => n.$1)],
              selected: p.negara,
              labelOf: (kode) =>
                  kode == null ? 'Semua' : p.pilihanNegara.firstWhere((n) => n.$1 == kode).$2,
              onSelected: p.pilihNegara,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverToBoxAdapter(
            child: ChipBar<String?>(
              options: const [null, ...BeasiswaProvider.jenjangTersedia],
              selected: p.jenjang,
              labelOf: (j) => j ?? 'Semua jenjang',
              onSelected: p.pilihJenjang,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 24),
          sliver: switch (p.semua) {
            UiLoading() => SliverList.list(
              children: const [
                SkeletonBox(height: 124, radius: AppRadius.card),
                SizedBox(height: 14),
                SkeletonBox(height: 124, radius: AppRadius.card),
              ],
            ),
            UiError(:final pesan) => SliverToBoxAdapter(
              child: EmptyState.error(pesan: pesan, onRetry: p.muatUlang),
            ),
            UiSuccess(:final data) when data.isEmpty => const SliverToBoxAdapter(
              child: EmptyState(
                icon: AppIcons.cap,
                title: 'Belum ada beasiswa',
                message: 'Admin belum menambahkan beasiswa. Cek lagi nanti.',
              ),
            ),
            UiSuccess() when list.isEmpty => const SliverToBoxAdapter(
              child: EmptyState(
                icon: AppIcons.searchX,
                title: 'Tidak ditemukan',
                message: 'Coba ubah filter atau kata kunci.',
              ),
            ),
            UiSuccess() => SliverList.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) => MunculBertahap(urutan: i, child: _Kartu(list[i])),
            ),
          },
        ),
      ],
    );
  }
}
