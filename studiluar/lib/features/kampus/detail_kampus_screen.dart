import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di/locator.dart';
import '../../core/extensions/context_ext.dart';
import '../../core/router/routes.dart';
import '../../core/state/ui_state.dart';
import '../../core/extensions/string_ext.dart';
import '../../core/utils/gambar.dart';
import '../../core/utils/pesan_error.dart';
import '../../widgets/kode_box.dart';
import '../../data/models/incaran.dart';
import '../../widgets/status_badge.dart';
import '../incaran/incaran_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/kampus.dart';
import '../../widgets/app_button.dart';
import '../../core/extensions/format_ext.dart';
import '../../data/models/info_kampus.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/app_card.dart';
import '../../widgets/foto_header.dart';
import '../../widgets/info_tile.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/login_prompt_sheet.dart';
import '../../widgets/skeleton.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_state.dart';
import '../negara/jelajah_provider.dart';
import 'detail_kampus_provider.dart';
import '../beasiswa/widgets/beasiswa_negara_card.dart';

class DetailKampusScreen extends StatelessWidget {
  const DetailKampusScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DetailKampusProvider(id, getIt(), getIt()),
      child: Scaffold(
        appBar: const AppTopBar(title: 'Detail kampus'),
        body: Consumer<DetailKampusProvider>(
          builder: (context, p, _) => switch (p.kampus) {
            UiLoading() => const Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 0),
              child: SkeletonBox(height: 184, radius: AppRadius.card),
            ),
            UiError(:final pesan) => EmptyState.error(pesan: pesan, onRetry: p.muat),
            UiSuccess(data: null) => const EmptyState(
              icon: AppIcons.searchX,
              title: 'Kampus tidak ditemukan',
              message: 'Kampus ini tidak ada di dataset.',
            ),
            UiSuccess(:final data?) => _Isi(data),
          },
        ),
      ),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi(this.kampus);

  final Kampus kampus;

  Future<void> _bukaSitus(BuildContext context) =>
      _bukaLuar(context, Uri.tryParse(kampus.situs ?? 'https://${kampus.domain}'));

  /// Titik koordinat dari Wikidata kalau ada; selain itu cari nama kampus di peta.
  Future<void> _bukaPeta(BuildContext context, InfoKampus? info, String namaNegara) {
    final (lat, lng) = (info?.lat, info?.lng);
    final q = lat != null && lng != null ? '$lat,$lng' : '${kampus.nama}, $namaNegara';
    return _bukaLuar(
      context,
      Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': q}),
    );
  }

  /// Pencarian web dibatasi ke situs kampus, jadi hasilnya selalu halaman resmi terbaru.
  Future<void> _cariPendaftaran(BuildContext context) => _bukaLuar(
    context,
    Uri.https('www.google.com', '/search', {
      'q': 'site:${kampus.domain} admission international students',
    }),
  );

  @override
  Widget build(BuildContext context) {
    final namaNegara = context.select<JelajahProvider, String>(
      (j) => j.byKode(kampus.kodeNegara)?.nama ?? kampus.negara,
    );
    final info = context.select<DetailKampusProvider, UiState<InfoKampus?>>((p) => p.info);
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);
    final UiState<String?> foto = switch (info) {
      UiLoading() => const UiLoading(),
      _ => UiSuccess(info.dataOrNull?.foto),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 24),
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FotoHeader(foto: foto),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KodeBox(kampus.nama.initials, size: 56, gambar: Gambar.logoKampus(kampus.id)),
                    const SizedBox(height: 14),
                    Text(kampus.nama, style: AppText.h1),
                    const SizedBox(height: 10),
                    Text(
                      [kampus.provinsi, namaNegara].whereType<String>().join(', '),
                      style: muted,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(AppIcons.globe, size: 17, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            kampus.domain,
                            style: AppText.label.copyWith(color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AppButton.tonal(
                      label: 'Buka situs resmi',
                      onPressed: () => _bukaSitus(context),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton.text(
                            label: 'Lihat peta',
                            onPressed: () => _bukaPeta(context, info.dataOrNull, namaNegara),
                          ),
                        ),
                        Expanded(
                          child: AppButton.text(
                            label: 'Cara daftar',
                            onPressed: () => _cariPendaftaran(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _KartuTentang(info),
        const SizedBox(height: 16),
        _KartuIncaran(kampus: kampus, namaNegara: namaNegara),
        const SizedBox(height: 16),
        BeasiswaNegaraCard(kodeNegara: kampus.kodeNegara, namaNegara: namaNegara),
      ],
    );
  }
}

/// Simpan ke incaran, atau tampilkan statusnya kalau sudah tersimpan.
class _KartuIncaran extends StatefulWidget {
  const _KartuIncaran({required this.kampus, required this.namaNegara});

  final Kampus kampus;
  final String namaNegara;

  @override
  State<_KartuIncaran> createState() => _KartuIncaranState();
}

class _KartuIncaranState extends State<_KartuIncaran> {
  bool _menyimpan = false;

  Future<void> _simpan() async {
    if (context.read<AuthProvider>().state is AuthGuest) {
      showLoginPrompt(context, message: 'Masuk untuk menyimpan kampus ke daftar incaranmu.');
      return;
    }
    setState(() => _menyimpan = true);
    try {
      await context.read<IncaranProvider>().simpan(widget.kampus, namaNegara: widget.namaNegara);
      if (mounted) context.showSnack('Tersimpan di incaran.');
    } catch (e) {
      if (mounted) context.showSnack(pesanError(e));
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final incaran = context.select<IncaranProvider, Incaran?>(
      (p) => p.byKampusId(widget.kampus.id),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  incaran == null ? 'Simpan ke incaran' : 'Tersimpan di incaran',
                  style: AppText.h3,
                ),
              ),
              if (incaran != null) StatusBadge(incaran.status),
            ],
          ),
          const SizedBox(height: 10),
          if (incaran == null)
            AppButton(label: 'Simpan ke incaran', onPressed: _simpan, loading: _menyimpan)
          else
            AppButton.tonal(label: 'Lihat di incaran', onPressed: () => context.go(Routes.incaran)),
          const SizedBox(height: 10),
          InfoBanner(
            icon: AppIcons.bell,
            message: 'Kamu juga akan menerima info beasiswa baru untuk ${widget.namaNegara}.',
          ),
        ],
      ),
    );
  }
}

Future<void> _bukaLuar(BuildContext context, Uri? url) async {
  final ok = url != null && await launchUrl(url, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) context.showSnack('Tidak bisa membuka tautan.');
}

/// "Tentang kampus": ringkasan Wikipedia dan fakta Wikidata. Disembunyikan kalau
/// kampus tidak punya artikel yang cocok, jadi tidak pernah ada kartu kosong.
class _KartuTentang extends StatelessWidget {
  const _KartuTentang(this.info);

  final UiState<InfoKampus?> info;

  @override
  Widget build(BuildContext context) {
    if (info is UiLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 16),
        child: SkeletonBox(height: 160, radius: AppRadius.card),
      );
    }
    final i = info.dataOrNull;
    if (i == null || i.kosong) return const SizedBox.shrink();
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);
    final fakta = [
      if (i.didirikan case final t?) InfoTile(label: 'Didirikan', value: '$t'),
      if (i.mahasiswa case final m?) InfoTile(label: 'Mahasiswa', value: '±${m.ribuan}'),
      if (i.jenis case final j?) InfoTile(label: 'Jenis', value: j),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Tentang kampus'),
            if (i.ringkasan case final r?) ...[
              const SizedBox(height: 10),
              Text(r, style: AppText.body.copyWith(color: AppColors.inkMuted)),
            ],
            for (var n = 0; n < fakta.length; n += 2) ...[
              const SizedBox(height: 10),
              InfoTileRow(
                left: fakta[n],
                right: n + 1 < fakta.length ? fakta[n + 1] : const SizedBox.shrink(),
              ),
            ],
            if (i.afiliasi.isNotEmpty) _Label('Anggota', i.afiliasi, BadgeTone.primary),
            if (i.fakultas.length >= 2) _Label('Fakultas', i.fakultas, BadgeTone.neutral),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text('Sumber: Wikipedia, Wikidata', style: muted)),
                if (i.artikel case final a?)
                  AppButton.text(
                    label: 'Baca selengkapnya',
                    expand: false,
                    onPressed: () => _bukaLuar(context, Uri.tryParse(a)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul kecil dengan deretan badge, untuk afiliasi dan fakultas.
class _Label extends StatelessWidget {
  const _Label(this.judul, this.isi, this.tone);

  final String judul;
  final List<String> isi;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: AppText.label.copyWith(color: AppColors.inkMuted)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final s in isi) AppBadge(s, tone: tone)]),
        ],
      ),
    );
  }
}
