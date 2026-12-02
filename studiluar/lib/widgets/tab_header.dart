import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';

/// Header tab dengan gradient Fajar yang memudar ke kanvas.
class TabHeader extends StatelessWidget {
  const TabHeader({
    super.key,
    required this.title,
    this.greeting,
    this.subtitle,
    this.trailing,
    this.child,
  });

  final String title;

  /// Teks kecil di atas judul, misalnya "Halo, Irgi".
  final String? greeting;
  final String? subtitle;
  final Widget? trailing;

  /// Konten tambahan di bawah judul (kartu profil, kolom cari).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.fajar),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 12, AppSpacing.page, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (greeting != null)
                          Text(
                            greeting!,
                            style: AppText.caption.copyWith(color: AppColors.inkMuted),
                          ),
                        Text(title, style: AppText.h1),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style: AppText.caption.copyWith(color: AppColors.inkMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
              if (child != null) ...[const SizedBox(height: 16), child!],
            ],
          ),
        ),
      ),
    );
  }
}
