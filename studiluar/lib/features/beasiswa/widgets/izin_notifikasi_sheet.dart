import 'package:material_ui/material_ui.dart';

import '../../../core/di/locator.dart';
import '../../../core/notifikasi/notifikasi_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/icon_box.dart';

/// Permission priming (frame "Izin notifikasi"): jelaskan dulu, lalu panggil dialog sistem
/// POST_NOTIFICATIONS hanya kalau pengguna menekan "Izinkan notifikasi".
/// Mengembalikan true kalau izin akhirnya diberikan.
Future<bool> showIzinNotifikasiSheet(BuildContext context) async {
  final hasil = await showAppSheet<bool>(
    context,
    builder: (sheetContext) => AppSheetContent(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconBox(AppIcons.bell, size: 48, tone: IconBoxTone.amber, circle: true),
          const SizedBox(height: 16),
          Text('Izinkan pengingat deadline?', style: AppText.h3),
          const SizedBox(height: 8),
          Text(
            'Kami hanya mengirim notifikasi untuk beasiswa yang kamu ikuti, '
            'yaitu 30, 7, dan 1 hari sebelum ditutup, serta di hari terakhir.',
            style: AppText.body.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Izinkan notifikasi',
            onPressed: () async {
              final ok = await getIt<NotifikasiService>().mintaIzin();
              if (sheetContext.mounted) Navigator.pop(sheetContext, ok);
            },
          ),
          const SizedBox(height: 4),
          AppButton.text(label: 'Nanti saja', onPressed: () => Navigator.pop(sheetContext, false)),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: Text(
              'Bisa diubah kapan saja di halaman Profil.',
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: AppColors.inkMuted),
            ),
          ),
        ],
      ),
    ),
  );
  return hasil ?? false;
}
