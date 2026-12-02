import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'motion.dart';

/// Versi lazy dari `ListCard` untuk daftar panjang (ribuan kampus) di dalam CustomScrollView.
/// Tiap baris punya Material sendiri supaya efek sentuh tetap terlihat.
class SliverListCard extends StatelessWidget {
  const SliverListCard({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.dividerIndent = 16,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(AppRadius.card);
    return SliverList.builder(
      itemCount: itemCount,
      itemBuilder: (context, i) {
        final first = i == 0;
        final last = i == itemCount - 1;
        return Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: first ? r : Radius.zero,
            bottom: last ? r : Radius.zero,
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.only(top: first ? 4 : 0, bottom: last ? 4 : 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!first) Divider(indent: dividerIndent, endIndent: 16),
                // Hanya isi baris yang dianimasikan; latar kartu tetap utuh.
                MunculBertahap(urutan: i, child: itemBuilder(context, i)),
              ],
            ),
          ),
        );
      },
    );
  }
}
