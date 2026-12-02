import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';

/// Chip tinggi 36 radius 18. Terpilih = isi ink, teks putih (HF/Chip).
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.ink : AppColors.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.ink : AppColors.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // widthFactor 1: lebar chip mengikuti teks, tidak melebar di dalam Wrap.
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: AppText.label.copyWith(color: selected ? Colors.white : AppColors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Deretan chip yang bisa digeser horizontal, rata dengan padding halaman.
/// Chip terpilih otomatis digeser ke tengah kalau berada di luar layar, misalnya
/// saat filter dipasang dari notifikasi.
class ChipBar<T> extends StatefulWidget {
  const ChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.page),
  });

  final List<T> options;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  /// Default rata dengan padding halaman. Di dalam form yang sudah ber-padding, isi zero.
  final EdgeInsets padding;

  @override
  State<ChipBar<T>> createState() => _ChipBarState<T>();
}

class _ChipBarState<T> extends State<ChipBar<T>> {
  final _scroll = ScrollController();
  final _kunciTerpilih = GlobalKey();

  @override
  void initState() {
    super.initState();
    _tampilkanTerpilih(animasi: false);
  }

  @override
  void didUpdateWidget(ChipBar<T> old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _tampilkanTerpilih();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Hanya menggeser deretan chip; `Scrollable.ensureVisible` ikut menggulir halaman.
  void _tampilkanTerpilih({bool animasi = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _kunciTerpilih.currentContext?.findRenderObject();
      if (!mounted || chip == null || !_scroll.hasClients) return;
      final pos = _scroll.position;
      final tujuan = RenderAbstractViewport.of(chip)
          .getOffsetToReveal(chip, 0.5)
          .offset
          .clamp(pos.minScrollExtent, pos.maxScrollExtent);
      if (animasi) {
        _scroll.animateTo(
          tujuan,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(tujuan);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    // Row (bukan ListView) supaya semua chip ter-build dan chip terpilih bisa dicari posisinya.
    return SizedBox(
      height: 36,
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: w.padding,
        child: Row(
          children: [
            for (final (i, o) in w.options.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              AppChip(
                key: o == w.selected ? _kunciTerpilih : null,
                label: w.labelOf(o),
                selected: o == w.selected,
                onTap: () => w.onSelected(o),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
