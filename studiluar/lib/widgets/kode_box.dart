import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';

/// Kotak berisi kode negara atau inisial kampus ("JP", "KU").
///
/// Dengan [gambar], kotak menampilkan bendera ([penuh] true, memenuhi kotak) atau
/// logo kampus (di atas latar putih). Teks tetap jadi cadangan saat gambar dimuat,
/// offline, atau tidak ada.
class KodeBox extends StatelessWidget {
  const KodeBox(
    this.text, {
    super.key,
    this.size = 40,
    this.gambar,
    this.penuh = false,
    this.heroTag,
  });

  final String text;

  /// Kalau diisi, kotak "terbang" ke kotak dengan tag sama di layar berikutnya
  /// (bendera dari baris negara ke Detail negara).
  final Object? heroTag;

  /// 40 di baris daftar, 56 di kartu detail negara.
  final double size;
  final String? gambar;
  final bool penuh;

  @override
  Widget build(BuildContext context) {
    final kotak = _kotak(context);
    final tag = heroTag;
    return tag == null ? kotak : Hero(tag: tag, child: kotak);
  }

  Widget _kotak(BuildContext context) {
    final besar = size >= 56;
    final radius = BorderRadius.circular(besar ? 16 : 12);
    final cadangan = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: radius),
      child: Text(
        text,
        style: (besar ? AppText.h3 : AppText.label).copyWith(color: AppColors.primary),
      ),
    );
    final url = gambar;
    if (url == null) return cadangan;

    return Semantics(
      label: text,
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        // Ukuran decode sama untuk semua kotak (pakai yang terbesar, 56 dp), supaya bendera
        // di baris dan di Detail negara berbagi cache memori: transisi Hero tidak berkedip.
        memCacheWidth: (56 * MediaQuery.devicePixelRatioOf(context)).round(),
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, _) => cadangan,
        errorWidget: (_, _, _) => cadangan,
        // Wadah hanya dipakai kalau gambar berhasil dimuat; cadangan tetap ukuran penuh.
        imageBuilder: (_, img) => Container(
          width: size,
          height: size,
          padding: penuh ? null : EdgeInsets.all(size * 0.2),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: radius,
            // Garis tepi juga untuk bendera: bendera putih (Jepang) tidak menyatu dengan kartu.
            border: Border.all(color: AppColors.line),
            image: penuh ? DecorationImage(image: img, fit: BoxFit.cover) : null,
          ),
          child: penuh ? null : Image(image: img, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
