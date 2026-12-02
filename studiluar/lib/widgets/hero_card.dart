import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Kartu hero bergradient Rute dengan garis rute dekoratif.
/// Aturan: hanya satu elemen bergradient Rute per layar.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(gradient: AppGradients.rute),
        child: InkWell(
          onTap: onTap,
          child: CustomPaint(
            painter: _RuteDekor(),
            child: Padding(padding: const EdgeInsets.all(18), child: child),
          ),
        ),
      ),
    );
  }
}

/// Garis rute tipis di sisi kanan kartu (layer "Rute dekor" di Figma).
class _RuteDekor extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..moveTo(size.width * 0.62, size.height)
      ..quadraticBezierTo(size.width * 0.68, size.height * 0.2, size.width + 8, size.height * 0.12);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
