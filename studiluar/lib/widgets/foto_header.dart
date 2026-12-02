import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../core/state/ui_state.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';

/// Foto 16:9 di bagian atas kartu (ibu kota di Detail negara, kampus di Detail kampus),
/// dengan [judul] dan sumber foto. Tidak tampil kalau fotonya tidak ada.
class FotoHeader extends StatelessWidget {
  const FotoHeader({super.key, required this.foto, this.judul});

  final UiState<String?> foto;
  final String? judul;

  static const _sudut = BorderRadius.vertical(top: Radius.circular(AppRadius.card));

  @override
  Widget build(BuildContext context) {
    // Sudut dibulatkan lewat decoration, bukan ClipRRect: di emulator Impeller
    // ClipRRect tidak memotong gambar.
    const skeleton = DecoratedBox(
      decoration: BoxDecoration(color: AppColors.neutralTint, borderRadius: _sudut),
    );
    if (foto is UiLoading) return const AspectRatio(aspectRatio: 16 / 9, child: skeleton);
    final url = foto.dataOrNull;
    if (url == null) return const SizedBox.shrink();
    const putih = Colors.white;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: url,
            imageBuilder: (_, img) => DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: _sudut,
                image: DecorationImage(image: img, fit: BoxFit.cover),
              ),
            ),
            placeholder: (_, _) => skeleton,
            errorWidget: (_, _, _) => const DecoratedBox(
              decoration: BoxDecoration(color: AppColors.neutralTint, borderRadius: _sudut),
              child: Icon(AppIcons.globe, color: AppColors.inkMuted),
            ),
          ),
          // Lapisan gelap netral supaya teks putih terbaca (bukan gradient Rute).
          const DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: _sudut,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.45, 1],
                colors: [Color(0x00000000), Color(0x99000000)],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(judul ?? '', style: AppText.h3.copyWith(color: putih)),
                ),
                Text(
                  'Foto: Wikipedia',
                  style: AppText.caption.copyWith(color: putih.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
