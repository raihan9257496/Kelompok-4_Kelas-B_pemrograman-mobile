import 'dart:async';
import 'dart:ui' show PathMetric;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_state.dart';
import 'splash_gate.dart';

/// Animasi splash "Rute" (±1,2 detik, sekali per cold start).
///
/// Frame pertama identik dengan splash sistem: latar #2E4BD6 dan logo 72 dp di tengah.
/// - 0–350 ms: logo naik 60 dp, kurva Cubic(0.05, 0.7, 0.1, 1); latar memudar ke gradient Rute
/// - 150–300 ms: titik asal muncul di kiri bawah
/// - 250–700 ms: garis rute tergambar dan titik berjalan di atasnya
/// - 700–920 ms: logo berdenyut 1,00 → 1,06 → 1,00
/// - 680–960 ms: nama dan tagline muncul sambil naik 12 dp
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const _total = 1200.0;
  static const _logo = 72.0;
  static const _naik = 60.0;

  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  late final _logoNaik = _interval(0, 350, const Cubic(0.05, 0.7, 0.1, 1));
  late final _latar = _interval(0, 350, Curves.easeOut);
  late final _titikAsal = _interval(150, 300, Curves.easeOutBack);
  late final _rute = _interval(250, 700, Curves.easeInOutCubic);
  late final _teks = _interval(680, 960, Curves.easeOut);
  late final _denyut = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.06), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1.06, end: 1), weight: 1),
  ]).animate(_interval(700, 920, Curves.easeInOut));

  Timer? _timerProgres;
  bool _tampilProgres = false;

  Animation<double> _interval(double mulai, double akhir, Curve kurva) => CurvedAnimation(
    parent: _c,
    curve: Interval(mulai / _total, akhir / _total, curve: kurva),
  );

  @override
  void initState() {
    super.initState();
    // Cek sesi yang lebih lama dari 1,5 detik ditandai progress tipis.
    _timerProgres = Timer(const Duration(milliseconds: 1500), () {
      if (mounted && context.read<AuthProvider>().state is AuthChecking) {
        setState(() => _tampilProgres = true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Hormati pengaturan aksesibilitas: langsung frame akhir.
      _c.value = 1;
      getIt<SplashGate>().selesai();
    } else {
      _c.forward().whenComplete(getIt<SplashGate>().selesai);
    }
  }

  @override
  void dispose() {
    _timerProgres?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayLight,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: LayoutBuilder(
          builder: (context, box) {
            final tengah = Offset(box.maxWidth / 2, box.maxHeight / 2);
            final logoAkhir = tengah.translate(0, -_naik);
            final asal = Offset(box.maxWidth * 0.12, box.maxHeight * 0.8);

            return AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final logoY = tengah.dy - _naik * _logoNaik.value;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: _latar.value,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(gradient: AppGradients.rute),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RutePainter(
                          asal: asal,
                          tujuan: logoAkhir.translate(-_logo / 2 - 6, 0),
                          titikAsal: _titikAsal.value,
                          rute: _rute.value,
                        ),
                      ),
                    ),
                    Positioned(
                      left: tengah.dx - _logo / 2,
                      top: logoY - _logo / 2,
                      child: Transform.scale(scale: _denyut.value, child: const _Logo()),
                    ),
                    Positioned(
                      left: 32,
                      right: 32,
                      top: logoAkhir.dy + _logo / 2 + 20,
                      child: Opacity(
                        opacity: _teks.value,
                        child: Transform.translate(
                          offset: Offset(0, 12 * (1 - _teks.value)),
                          child: const _NamaDanTagline(),
                        ),
                      ),
                    ),
                    if (_tampilProgres)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: MediaQuery.paddingOf(context).bottom,
                        child: LinearProgressIndicator(
                          minHeight: 2,
                          color: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Sama persis dengan assets/splash/logo.png yang dipakai splash sistem.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: const Icon(AppIcons.cap, color: AppColors.primary, size: 36),
    );
  }
}

class _NamaDanTagline extends StatelessWidget {
  const _NamaDanTagline();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('StudiLuar', style: AppText.h1.copyWith(color: Colors.white)),
        const SizedBox(height: 8),
        // Lebar dibatasi seperti di Figma supaya garis rute tidak memotong teks.
        SizedBox(
          width: 240,
          child: Text(
            'Kampus incaran, beasiswa, dan deadline-nya dalam satu aplikasi.',
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: Colors.white.withValues(alpha: 0.85)),
          ),
        ),
      ],
    );
  }
}

/// Garis rute dari titik asal (kiri bawah) ke sisi kiri logo.
class _RutePainter extends CustomPainter {
  _RutePainter({
    required this.asal,
    required this.tujuan,
    required this.titikAsal,
    required this.rute,
  });

  final Offset asal;
  final Offset tujuan;
  final double titikAsal;
  final double rute;

  @override
  void paint(Canvas canvas, Size size) {
    if (titikAsal > 0) {
      canvas.drawCircle(
        asal,
        10 * titikAsal,
        Paint()..color = Colors.white.withValues(alpha: 0.25),
      );
      canvas.drawCircle(asal, 5 * titikAsal, Paint()..color = Colors.white);
    }
    if (rute <= 0) return;

    final path = Path()
      ..moveTo(asal.dx, asal.dy)
      ..cubicTo(
        asal.dx,
        tujuan.dy + (asal.dy - tujuan.dy) * 0.25,
        asal.dx + (tujuan.dx - asal.dx) * 0.3,
        tujuan.dy,
        tujuan.dx,
        tujuan.dy,
      );
    final PathMetric metric = path.computeMetrics().first;
    final panjang = metric.length * rute;

    canvas.drawPath(
      metric.extractPath(0, panjang),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // Titik berjalan di ujung garis, hilang saat sampai di logo.
    if (rute < 1) {
      final posisi = metric.getTangentForOffset(panjang)?.position;
      if (posisi != null) canvas.drawCircle(posisi, 4, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_RutePainter old) =>
      old.titikAsal != titikAsal || old.rute != rute || old.asal != asal || old.tujuan != tujuan;
}
