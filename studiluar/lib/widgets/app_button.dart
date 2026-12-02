import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';

/// [danger] hanya untuk aksi merusak (hapus, keluar).
enum AppButtonVariant { primary, tonal, text, danger }

/// Tombol tinggi 52 radius 14 (HF/Button/Primary, Tonal, Text, Danger).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.expand = true,
  });

  const AppButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.text;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.danger;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      AppButtonVariant.primary => (AppColors.primary, Colors.white),
      AppButtonVariant.tonal => (AppColors.primaryTint, AppColors.primary),
      AppButtonVariant.text => (Colors.transparent, AppColors.primary),
      AppButtonVariant.danger => (AppColors.dangerTint, AppColors.danger),
    };
    final disabled = onPressed == null && !loading;

    final button = FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, AppTheme.controlHeight),
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: disabled && variant != AppButtonVariant.text
            ? bg.withValues(alpha: 0.5)
            : bg,
        disabledForegroundColor: disabled ? fg.withValues(alpha: 0.6) : fg,
        textStyle: AppText.bodyStrong,
        elevation: 0,
      ),
      child: loading
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          : Text(label),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
