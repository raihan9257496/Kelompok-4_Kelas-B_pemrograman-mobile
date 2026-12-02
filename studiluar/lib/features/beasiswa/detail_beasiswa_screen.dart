import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di/locator.dart';
import '../../core/extensions/context_ext.dart';
import '../../core/notifikasi/notifikasi_service.dart';
import '../../core/prefs/app_prefs.dart';
import '../../core/utils/pesan_error.dart';
import '../../core/extensions/format_ext.dart';
import '../../core/state/ui_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/beasiswa.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/deadline_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/icon_box.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/login_prompt_sheet.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_state.dart';
import 'beasiswa_provider.dart';
import 'ikuti_provider.dart';
import 'widgets/izin_notifikasi_sheet.dart';

class DetailBeasiswaScreen extends StatelessWidget {
  const DetailBeasiswaScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BeasiswaProvider>();
    final b = p.byId(id);

    return Scaffold(
      appBar: const AppTopBar(title: 'Detail beasiswa'),
      body: switch (p.semua) {
        UiLoading() => const Center(child: CircularProgressIndicator()),
        UiError(:final pesan) => EmptyState.error(pesan: pesan, onRetry: p.muatUlang),
        UiSuccess() when b == null => const EmptyState(
          icon: AppIcons.searchX,
          title: 'Beasiswa tidak ditemukan',
          message: 'Mungkin sudah dihapus admin.',
        ),
        UiSuccess() => _Isi(b!),
      },
      bottomNavigationBar: b == null ? null : _TombolBawah(b),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi(this.b);

  final Beasiswa b;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 16),
      children: [
        Text(b.nama, style: AppText.h1),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            AppBadge(b.namaNegara),
            AppBadge(b.jenjang),
            if (b.cakupan != null) AppBadge(b.cakupan!, tone: BadgeTone.success),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Row(
            children: [
              const IconBox(AppIcons.calendar, size: 44, tone: IconBoxTone.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Deadline', style: muted),
                    Text(b.deadline.tanggalPanjang, style: AppText.h3),
                  ],
                ),
              ),
              DeadlineBadge(deadline: b.deadline),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (b.persyaratan.isNotEmpty) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Persyaratan', style: AppText.h3),
                const SizedBox(height: 12),
                for (final (i, syarat) in b.persyaratan.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(AppIcons.check, size: 18, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(syarat, style: AppText.body)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (!b.ditutup)
          const InfoBanner(
            icon: AppIcons.bell,
            message: 'Pengingat otomatis 30, 7, dan 1 hari sebelum deadline, serta di hari terakhir, pukul 08.00.',
          ),
      ],
    );
  }
}

class _TombolBawah extends StatefulWidget {
  const _TombolBawah(this.b);

  final Beasiswa b;

  @override
  State<_TombolBawah> createState() => _TombolBawahState();
}

class _TombolBawahState extends State<_TombolBawah> {
  bool _proses = false;

  Beasiswa get b => widget.b;

  Future<void> _bukaSitus() async {
    final url = Uri.tryParse(b.linkResmi);
    final ok = url != null && await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!ok && mounted) context.showSnack('Tidak bisa membuka link resmi.');
  }

  Future<void> _ikuti() async {
    if (context.read<AuthProvider>().state is AuthGuest) {
      showLoginPrompt(
        context,
        message: 'Masuk untuk mengikuti beasiswa dan dapat pengingat deadline.',
      );
      return;
    }
    final notifikasi = getIt<NotifikasiService>();
    final prefs = getIt<AppPrefs>();
    var diizinkan = await notifikasi.diizinkan;
    // Permission priming: hanya sekali, saat pertama menekan "Ikuti beasiswa".
    if (!diizinkan && !prefs.izinNotifSudahDitanya && mounted) {
      await prefs.tandaiIzinNotifDitanya();
      if (!mounted) return;
      diizinkan = await showIzinNotifikasiSheet(context);
    }
    if (!mounted) return;
    await _jalankan(
      () => context.read<IkutiProvider>().ikuti(b),
      diizinkan
          ? 'Kamu mengikuti beasiswa ini. Pengingat sudah dijadwalkan.'
          : 'Kamu mengikuti beasiswa ini. Aktifkan notifikasi di Profil untuk dapat pengingat.',
    );
  }

  Future<void> _berhenti() => _jalankan(
    () => context.read<IkutiProvider>().berhenti(b.id),
    'Berhenti mengikuti. Pengingat dibatalkan.',
  );

  Future<void> _jalankan(Future<void> Function() aksi, String pesanBerhasil) async {
    setState(() => _proses = true);
    try {
      await aksi();
      if (mounted) context.showSnack(pesanBerhasil);
    } catch (e) {
      if (mounted) context.showSnack(pesanError(e));
    } finally {
      if (mounted) setState(() => _proses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final diikuti = context.select<IkutiProvider, bool>((p) => p.isIkuti(b.id));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton.tonal(label: 'Buka situs resmi', onPressed: _bukaSitus),
            const SizedBox(height: 12),
            if (b.ditutup)
              const AppButton(label: 'Pendaftaran sudah ditutup', onPressed: null)
            else if (diikuti)
              AppButton.text(label: 'Berhenti mengikuti', onPressed: _berhenti, loading: _proses)
            else
              AppButton(label: 'Ikuti beasiswa', onPressed: _ikuti, loading: _proses),
          ],
        ),
      ),
    );
  }
}
