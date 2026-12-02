import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/extensions/context_ext.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/pesan_error.dart';
import '../../../data/models/incaran.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_chip.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/check_row.dart';
import '../../../widgets/confirm_dialog.dart';
import '../incaran_provider.dart';

/// Ubah status, centang dokumen, atau hapus kampus dari incaran.
Future<void> showIncaranSheet(BuildContext context, String kampusId) {
  return showAppSheet<void>(
    context,
    builder: (_) => ChangeNotifierProvider.value(
      value: context.read<IncaranProvider>(),
      child: _Sheet(kampusId: kampusId, pageContext: context),
    ),
  );
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.kampusId, required this.pageContext});

  final String kampusId;

  /// Context halaman, untuk snackbar dan navigasi setelah sheet ditutup.
  final BuildContext pageContext;

  Future<void> _jalankan(Future<void> Function() aksi) async {
    try {
      await aksi();
    } catch (e) {
      if (pageContext.mounted) pageContext.showSnack(pesanError(e));
    }
  }

  Future<void> _hapus(BuildContext context, Incaran i) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus dari incaran?',
      message: '${i.nama} dan catatan statusnya akan dihapus.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    Navigator.pop(context);
    await _jalankan(() => pageContext.read<IncaranProvider>().hapus(i.kampusId));
    if (pageContext.mounted) pageContext.showSnack('Dihapus dari incaran.');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<IncaranProvider>();
    final i = p.byKampusId(kampusId);
    if (i == null) return const SizedBox(height: 120);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.form, 0, AppSpacing.form, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(i.nama, style: AppText.h2),
            if (i.namaNegara != null)
              Text(i.namaNegara!, style: AppText.caption.copyWith(color: AppColors.inkMuted)),
            const SizedBox(height: 20),
            Text('Status', style: AppText.h3),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in StatusIncaran.values)
                  AppChip(
                    label: s.label,
                    selected: s == i.status,
                    onTap: () => _jalankan(() => p.ubahStatus(i.kampusId, s)),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Dokumen', style: AppText.h3),
            const SizedBox(height: 4),
            for (final d in dokumenIncaran.entries)
              CheckRow(
                label: d.value,
                value: i.dokumen[d.key] ?? false,
                onChanged: (v) => _jalankan(() => p.setDokumen(i.kampusId, d.key, v)),
              ),
            const SizedBox(height: 20),
            AppButton.tonal(
              label: 'Lihat detail kampus',
              onPressed: () {
                Navigator.pop(context);
                pageContext.push(Routes.detailKampus(i.kodeNegara, i.kampusId));
              },
            ),
            const SizedBox(height: 12),
            AppButton.danger(label: 'Hapus dari incaran', onPressed: () => _hapus(context, i)),
          ],
        ),
      ),
    );
  }
}
