import 'package:material_ui/material_ui.dart';

import '../../core/di/locator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_button.dart';
import 'onboarding_status.dart';
import 'widgets/ilustrasi_onboarding.dart';

class _Slide {
  const _Slide(this.judul, this.isi, this.ilustrasi);

  final String judul;
  final String isi;
  final Widget ilustrasi;
}

/// Onboarding 3 slide, tampil sekali per instalasi sebelum login.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _slides = [
    _Slide(
      'Temukan kampus di 250 negara',
      'Jelajahi lebih dari 10 ribu kampus, lengkap dengan situs resminya.',
      IlustrasiJelajah(),
    ),
    _Slide(
      'Jangan lewatkan deadline beasiswa',
      'Ikuti beasiswa, lalu kami ingatkan 30, 7, dan 1 hari sebelum ditutup, juga di hari terakhir.',
      IlustrasiPengingat(),
    ),
    _Slide(
      'Pantau setiap langkah pendaftaran',
      'Catat status tiap kampus incaran, dari riset sampai diterima.',
      IlustrasiTracker(),
    ),
  ];

  final _controller = PageController();
  int _halaman = 0;

  bool get _terakhir => _halaman == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _lanjut() {
    if (_terakhir) {
      _selesai();
      return;
    }
    final tanpaAnimasi = MediaQuery.disableAnimationsOf(context);
    _controller.animateToPage(
      _halaman + 1,
      duration: tanpaAnimasi ? const Duration(milliseconds: 1) : const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  /// Router otomatis pindah ke login (atau Beranda kalau sudah login).
  void _selesai() => getIt<OnboardingStatus>().selesaikan();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.fajar),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 4, 8, 0),
                  child: AnimatedOpacity(
                    opacity: _terakhir ? 0 : 1,
                    duration: const Duration(milliseconds: 150),
                    child: TextButton(
                      onPressed: _terakhir ? null : _selesai,
                      style: TextButton.styleFrom(foregroundColor: AppColors.inkMuted),
                      child: const Text('Lewati'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _halaman = i),
                  itemBuilder: (_, i) => _HalamanSlide(_slides[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.form, 8, AppSpacing.form, 24),
                child: Row(
                  children: [
                    _Titik(jumlah: _slides.length, aktif: _halaman),
                    const Spacer(),
                    AppButton(
                      label: _terakhir ? 'Mulai' : 'Lanjut',
                      onPressed: _lanjut,
                      expand: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HalamanSlide extends StatelessWidget {
  const _HalamanSlide(this.slide);

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.form),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Center(child: slide.ilustrasi)),
          const SizedBox(height: 24),
          Text(slide.judul, style: AppText.display),
          const SizedBox(height: 12),
          Text(slide.isi, style: AppText.body.copyWith(color: AppColors.inkMuted)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Indikator halaman: pil 20×6 untuk yang aktif, titik 6×6 untuk lainnya.
class _Titik extends StatelessWidget {
  const _Titik({required this.jumlah, required this.aktif});

  final int jumlah;
  final int aktif;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Halaman ${aktif + 1} dari $jumlah',
      child: Row(
        children: [
          for (var i = 0; i < jumlah; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 6),
              width: i == aktif ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == aktif ? AppColors.primary : AppColors.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}
