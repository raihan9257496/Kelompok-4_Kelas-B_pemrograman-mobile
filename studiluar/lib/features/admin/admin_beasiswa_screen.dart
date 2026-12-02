import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/extensions/context_ext.dart';
import '../../core/extensions/format_ext.dart';
import '../../core/router/routes.dart';
import '../../core/state/ui_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/pesan_error.dart';
import '../../data/models/beasiswa.dart';
import '../../data/repositories/beasiswa_repository.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/cached_stream_builder.dart';
import '../../widgets/circle_icon_button.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/search_field.dart';
import '../../widgets/skeleton.dart';
import '../beasiswa/beasiswa_provider.dart';
import '../beasiswa/widgets/beasiswa_card.dart';

/// Panel admin "Kelola beasiswa": daftar, cari, edit, hapus, dan tambah.
class AdminBeasiswaScreen extends StatefulWidget {
  const AdminBeasiswaScreen({super.key});

  @override
  State<AdminBeasiswaScreen> createState() => _AdminBeasiswaScreenState();
}

class _AdminBeasiswaScreenState extends State<AdminBeasiswaScreen> {
  String _query = '';

  Future<void> _hapus(Beasiswa b) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus beasiswa?',
      message: '"${b.nama}" akan hilang untuk semua pelajar. Tindakan ini tidak bisa dibatalkan.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (!ok) return;
    try {
      await getIt<BeasiswaRepository>().hapus(b.id);
      if (mounted) context.showSnack('Beasiswa dihapus.');
    } catch (e) {
      if (mounted) context.showSnack(pesanError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BeasiswaProvider>();
    final list = [
      for (final b in p.terurut)
        if (cocokFilter(b, query: _query)) b,
    ];

    return Scaffold(
      appBar: const AppTopBar(title: 'Kelola beasiswa'),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah beasiswa',
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => context.push(Routes.adminTambah),
        child: const Icon(AppIcons.plus),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 0),
            sliver: SliverList.list(
              children: [
                const InfoBanner(
                  icon: AppIcons.shield,
                  message: 'Hanya admin yang bisa menambah, mengedit, dan menghapus beasiswa.',
                ),
                const SizedBox(height: 16),
                SearchField(hint: 'Cari beasiswa', onChanged: (q) => setState(() => _query = q)),
                const SizedBox(height: 16),
                if (p.semua is UiSuccess)
                  Text(
                    '${list.length} beasiswa',
                    style: AppText.label.copyWith(color: AppColors.inkMuted),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          SliverPadding(
            // Ruang bawah untuk tombol tambah.
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 96),
            sliver: switch (p.semua) {
              UiLoading() => const SliverToBoxAdapter(
                child: SkeletonBox(height: 124, radius: AppRadius.card),
              ),
              UiError(:final pesan) => SliverToBoxAdapter(
                child: EmptyState.error(pesan: pesan, onRetry: p.muatUlang),
              ),
              UiSuccess() when list.isEmpty => SliverToBoxAdapter(
                child: EmptyState(
                  icon: _query.isEmpty ? AppIcons.cap : AppIcons.searchX,
                  title: _query.isEmpty ? 'Belum ada beasiswa' : 'Tidak ditemukan',
                  message: _query.isEmpty
                      ? 'Tekan tombol + untuk menambah beasiswa pertama.'
                      : 'Coba kata kunci lain.',
                ),
              ),
              UiSuccess() => SliverList.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  final b = list[i];
                  return BeasiswaCard(
                    b,
                    key: ValueKey(b.id),
                    redupkanDitutup: false,
                    subtitle: '${b.namaNegara}, ${b.jenjang}, ${b.deadline.tanggal}',
                    footer: _JumlahPengikut(b.id),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleIconButton(
                          icon: AppIcons.edit,
                          tooltip: 'Edit',
                          onPressed: () => context.push(Routes.adminEdit(b.id)),
                        ),
                        const SizedBox(width: 8),
                        CircleIconButton(
                          icon: AppIcons.trash,
                          tooltip: 'Hapus',
                          tone: CircleIconTone.danger,
                          onPressed: () => _hapus(b),
                        ),
                      ],
                    ),
                  );
                },
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _JumlahPengikut extends StatelessWidget {
  const _JumlahPengikut(this.id);

  final String id;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.caption.copyWith(color: AppColors.inkMuted);
    return CachedStreamBuilder<int>(
      create: () => Stream.fromFuture(getIt<BeasiswaRepository>().jumlahPengikut(id)),
      builder: (context, snap) => switch (snap) {
        AsyncSnapshot(hasData: true, :final data?) => Text('$data pelajar mengikuti', style: muted),
        AsyncSnapshot(hasError: true) => const SizedBox.shrink(),
        _ => const SkeletonBox(width: 110, height: 12),
      },
    );
  }
}
