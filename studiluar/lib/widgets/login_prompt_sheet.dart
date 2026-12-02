import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';
import 'app_sheet.dart';
import 'auth_cta.dart';
import 'icon_box.dart';

/// Ajakan login untuk tamu yang menekan Simpan atau Ikuti.
Future<void> showLoginPrompt(BuildContext context, {String? message}) {
  return showAppSheet<void>(
    context,
    builder: (sheetContext) => AppSheetContent(
      padding: const EdgeInsets.fromLTRB(AppSpacing.form, 0, AppSpacing.form, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconBox(AppIcons.user, size: 48, tone: IconBoxTone.primary, circle: true),
          const SizedBox(height: 16),
          Text('Masuk untuk melanjutkan', style: AppText.h2),
          const SizedBox(height: 8),
          Text(
            message ?? 'Simpan kampus incaran dan ikuti beasiswa dengan akun StudiLuar.',
            style: AppText.body.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 24),
          AuthCtaButtons(beforeNavigate: () => Navigator.pop(sheetContext)),
        ],
      ),
    ),
  );
}
