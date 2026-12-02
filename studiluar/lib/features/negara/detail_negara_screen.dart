import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/extensions/format_ext.dart';
import '../../core/state/ui_state.dart';
import '../../core/utils/gambar.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/kurs.dart';
import '../../data/models/negara.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/foto_header.dart';
import '../../widgets/info_tile.dart';
import '../../widgets/kode_box.dart';
import '../../widgets/list_row.dart';
import '../../widgets/search_field.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/sliver_list_card.dart';
import '../beasiswa/widgets/beasiswa_negara_card.dart';
import '../kampus/widgets/kampus_row.dart';
import 'detail_negara_provider.dart';
import 'jelajah_provider.dart';

class DetailNegaraScreen extends StatelessWidget {
  const DetailNegaraScreen({super.key, required this.kode});

  final String kode;

  @override
  Widget build(BuildContext context) {
    final jelajah = context.watch<JelajahProvider>();
    final negara = jelajah.byKode(kode);

    if (negara == null) {
      return Scaffold(
        appBar: const AppTopBar(title: 'Negara'),
        body: switch (jelajah.negara) {
          UiLoading() => const Center(child: CircularProgressIndicator()),
          UiError(:final pesan) => EmptyState.error(pesan: pesan, onRetry: jelajah.muatNegara),
          UiSuccess() => const EmptyState(
            icon: AppIcons.searchX,
            title: 'Negara tidak ditemukan',
            message: 'Kode negara ini tidak ada di daftar.',
          ),
        },
      );
    }

    return ChangeNotifierProvider(
      create: (_) => DetailNegaraProvider(negara, getIt(), getIt(), getIt()),
      child: _Isi(negara),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi(this.negara);

  final Negara negara;

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<DetailNegaraProvider>();
    final jumlah = context.select<JelajahProvider, String>((j) => j.labelJumlahKampus(negara.kode));

    return Scaffold(
      appBar: AppTopBar(title: negara.nama),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 0),
            sliver: SliverList.list(
              children: [
                _KartuInfo(negara: negara, kurs: detail.kurs, foto: detail.foto),
                const SizedBox(height: 16),
                BeasiswaNegaraCard(kodeNegara: negara.kode, namaNegara: negara.nama),
                const SizedBox(height: 24),
                SectionHeader(title: 'Kampus di ${negara.nama}', trailing: jumlah),
                const SizedBox(height: 16),
                SearchField(hint: 'Cari kampus', onChanged: detail.cariKampus),
                const SizedBox(height: 16),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 24),
            sliver: switch (detail.kampus) {
              UiLoading() => const SliverToBoxAdapter(
                child: ListCard(children: [SkeletonRow(), SkeletonRow(), SkeletonRow()]),
              ),
              UiError(:final pesan) => SliverToBoxAdapter(
                child: EmptyState.error(pesan: pesan, onRetry: detail.muatUlangKampus),
              ),
              UiSuccess(:final data) when data.isEmpty => SliverToBoxAdapter(
                child: EmptyState(
                  icon: detail.query.isEmpty ? AppIcons.kampus : AppIcons.searchX,
                  title: detail.query.isEmpty ? 'Belum ada data kampus' : 'Tidak ditemukan',
                  message: detail.query.isEmpty
                      ? 'Dataset belum punya kampus untuk ${negara.nama}.'
                      : 'Coba kata kunci lain.',
                ),
              ),
              UiSuccess(:final data) => SliverListCard(
                itemCount: data.length,
                itemBuilder: (_, i) => KampusRow(data[i]),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _KartuInfo extends StatelessWidget {
  const _KartuInfo({required this.negara, required this.kurs, required this.foto});

  final Negara negara;
  final UiState<Kurs?> kurs;
  final UiState<String?> foto;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);
    final mataUang = negara.mataUang;
    final kursData = kurs.dataOrNull;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FotoHeader(foto: foto, judul: negara.ibuKota),
          Padding(padding: const EdgeInsets.all(18), child: _isi(muted, mataUang, kursData)),
        ],
      ),
    );
  }

  Widget _isi(TextStyle muted, String? mataUang, Kurs? kursData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            KodeBox(
              negara.kode,
              size: 56,
              gambar: Gambar.bendera(negara.kode),
              penuh: true,
              heroTag: Gambar.heroBendera(negara.kode),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(negara.nama, style: AppText.h1),
                  Text(negara.benua, style: muted),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        InfoTileRow(
          left: InfoTile(label: 'Ibu kota', value: negara.ibuKota ?? '—'),
          right: InfoTile(label: 'Mata uang', value: mataUang ?? '—'),
        ),
        const SizedBox(height: 8),
        InfoTileRow(
          left: InfoTile(
            label: 'Bahasa',
            value: negara.bahasa.isEmpty ? '—' : negara.bahasa.take(2).join(', '),
          ),
          right: InfoTile(
            label: mataUang == null || mataUang == 'IDR' ? 'Kurs' : 'Kurs 1 $mataUang',
            valueWidget: switch (kurs) {
              UiLoading() => const Padding(
                padding: EdgeInsets.symmetric(vertical: 3),
                child: SkeletonBox(width: 80, height: 17),
              ),
              UiError() => Text('Gagal dimuat', style: AppText.h3),
              UiSuccess(:final data) => Text(
                data != null
                    ? data.nilai.rupiah
                    : (mataUang == 'IDR' ? 'Mata uang lokal' : 'Tidak tersedia'),
                style: AppText.h3,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            },
          ),
        ),
        if (kursData != null) ...[
          const SizedBox(height: 14),
          Text('Kurs dari Frankfurter, ${kursData.tanggal.tanggal}', style: muted),
        ],
      ],
    );
  }
}
