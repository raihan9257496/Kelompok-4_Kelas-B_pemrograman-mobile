import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';
import 'app_button.dart';
import 'icon_box.dart';

/// Keadaan kosong atau error: ikon dalam lingkaran, judul, pesan, dan aksi opsional.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actions = const [],
  });

  /// Keadaan error standar dengan tombol "Coba lagi".
  EmptyState.error({super.key, required String pesan, required VoidCallback onRetry})
    : icon = AppIcons.wifiOff,
      title = 'Gagal memuat',
      message = pesan,
      actions = [AppButton.tonal(label: 'Coba lagi', onPressed: onRetry, expand: false)];

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBox(icon, size: 64, tone: IconBoxTone.primary, circle: true),
            const SizedBox(height: 16),
            Text(title, style: AppText.h3, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              message,
              style: AppText.caption.copyWith(color: AppColors.inkMuted),
              textAlign: TextAlign.center,
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 24),
              for (final (i, action) in actions.indexed) ...[
                if (i > 0) const SizedBox(height: 12),
                action,
              ],
            ],
          ],
        ),
      ),
    );
  }
}
