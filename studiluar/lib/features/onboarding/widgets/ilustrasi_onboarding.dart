import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../widgets/app_badge.dart';
import '../../../widgets/icon_box.dart';
import '../../../widgets/kode_box.dart';

/// Kartu putih melayang yang dipakai ketiga ilustrasi onboarding.
class _Kartu extends StatelessWidget {
  const _Kartu({required this.child, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

TextStyle get _muted => AppText.caption.copyWith(color: AppColors.inkMuted);

/// Slide 1: kartu negara + daftar kampus, dihubungkan garis rute.
class IlustrasiJelajah extends StatelessWidget {
  const IlustrasiJelajah({super.key});

  Widget _negaraKecil(String kode, String nama, String benua) => _Kartu(
    padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KodeBox(kode, size: 30),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nama, style: AppText.label),
            Text(benua, style: _muted),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 280,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _GarisRute())),
          Positioned(left: 0, top: 0, child: _negaraKecil('DE', 'Jerman', 'Eropa')),
          Positioned(
            right: 0,
            top: 60,
            width: 210,
            child: _Kartu(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const KodeBox('JP'),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Jepang', style: AppText.bodyStrong),
                          Text('572 kampus', style: _muted),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  for (final k in ['Kyoto University', 'Osaka University', 'Tohoku University'])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(k, style: AppText.caption),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(right: 6, bottom: 0, child: _negaraKecil('AU', 'Australia', 'Oseania')),
        ],
      ),
    );
  }
}

/// Garis rute dari kartu Jerman turun ke titik asal di kiri bawah.
class _GarisRute extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final garis = Paint()
      ..color = AppColors.periwinkle.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..moveTo(110, 120)
      ..quadraticBezierTo(10, 150, 18, size.height - 40);
    canvas.drawPath(path, garis);
    final titik = Offset(18, size.height - 40);
    canvas.drawCircle(titik, 8, Paint()..color = AppColors.primaryTint);
    canvas.drawCircle(titik, 4.5, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Slide 2: kartu beasiswa dan tiga pengingat. Amber hanya untuk "Besok ditutup".
class IlustrasiPengingat extends StatelessWidget {
  const IlustrasiPengingat({super.key});

  Widget _pengingat(String teks, {bool mendesak = false}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: mendesak ? AppColors.amberTint : AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.clock, size: 16, color: mendesak ? AppColors.amberInk : AppColors.inkMuted),
        const SizedBox(width: 6),
        Text(
          teks,
          style: AppText.label.copyWith(color: mendesak ? AppColors.amberInk : AppColors.ink),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconBox(AppIcons.cap, tone: IconBoxTone.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Beasiswa S2 Pemerintah Jepang', style: AppText.bodyStrong),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(AppIcons.calendar, size: 16, color: AppColors.inkMuted),
                    const SizedBox(width: 6),
                    Text('15 Apr 2027', style: _muted),
                    const Spacer(),
                    const AppBadge('137 hari lagi'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Align(alignment: const Alignment(-0.6, 0), child: _pengingat('Pengingat 30 hari')),
          const SizedBox(height: 10),
          Align(alignment: const Alignment(-0.3, 0), child: _pengingat('Pengingat 7 hari')),
          const SizedBox(height: 10),
          Align(alignment: Alignment.center, child: _pengingat('Besok ditutup', mendesak: true)),
        ],
      ),
    );
  }
}

/// Slide 3: kartu kampus incaran dengan langkah pendaftaran.
class IlustrasiTracker extends StatelessWidget {
  const IlustrasiTracker({super.key});

  @override
  Widget build(BuildContext context) {
    const langkah = [
      ('Riset', 'Selesai', 2),
      ('Siapkan berkas', '2 dari 4 dokumen siap', 1),
      ('Sudah daftar', null, 0),
      ('Diterima', null, 0),
    ];
    return SizedBox(
      width: 260,
      child: _Kartu(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const KodeBox('KU'),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kyoto University', style: AppText.bodyStrong),
                    Text('Jepang', style: _muted),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            for (final (i, (judul, sub, tahap)) in langkah.indexed)
              _Langkah(
                judul: judul,
                keterangan: sub,
                tahap: tahap,
                garisBawah: i < langkah.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

/// [tahap]: 2 = selesai, 1 = sedang berjalan, 0 = belum.
class _Langkah extends StatelessWidget {
  const _Langkah({
    required this.judul,
    required this.keterangan,
    required this.tahap,
    required this.garisBawah,
  });

  final String judul;
  final String? keterangan;
  final int tahap;
  final bool garisBawah;

  @override
  Widget build(BuildContext context) {
    final aktif = tahap > 0;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tahap == 2 ? AppColors.primary : AppColors.surface,
                  border: Border.all(
                    color: aktif ? AppColors.primary : AppColors.line,
                    width: tahap == 1 ? 5 : 1.5,
                  ),
                ),
                child: tahap == 2
                    ? const Icon(AppIcons.check, size: 12, color: Colors.white)
                    : null,
              ),
              if (garisBawah)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: tahap == 2 ? AppColors.primary : AppColors.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: aktif
                      ? AppText.bodyStrong
                      : AppText.body.copyWith(color: AppColors.inkMuted),
                ),
                if (keterangan != null) Text(keterangan!, style: _muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
