import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/router/routes.dart';
import 'app_button.dart';

/// Pasangan tombol "Masuk" + "Daftar akun" untuk tamu.
class AuthCtaButtons extends StatelessWidget {
  const AuthCtaButtons({super.key, this.beforeNavigate});

  /// Dipanggil sebelum pindah layar, misalnya untuk menutup bottom sheet.
  final VoidCallback? beforeNavigate;

  void _go(BuildContext context, String route) {
    beforeNavigate?.call();
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton(label: 'Masuk', onPressed: () => _go(context, Routes.login)),
        const SizedBox(height: 12),
        AppButton.tonal(label: 'Daftar akun', onPressed: () => _go(context, Routes.register)),
      ],
    );
  }
}
