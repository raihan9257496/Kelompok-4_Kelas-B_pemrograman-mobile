import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Kotak ikon 56 bergradient Rute di atas judul layar (logo login, verifikasi email).
/// Hitung sebagai satu-satunya elemen hero di layar itu.
class HeroIconBox extends StatelessWidget {
  const HeroIconBox(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: AppGradients.rute,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }
}
