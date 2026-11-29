import 'package:material_ui/material_ui.dart';

import '../models/air_quality_model.dart';
import '../models/search_history_model.dart';
import '../services/storage_service.dart';

/// Halaman daftar riwayat pencarian kota.
///
/// Saat sebuah item ditekan, halaman ini ditutup dan mengembalikan
/// nama kota (String) ke halaman pemanggil.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final StorageService _storageService = StorageService();
  late Future<List<SearchHistoryItem>> _futureHistory;

  @override
  void initState() {
    super.initState();
    _futureHistory = _storageService.getHistory();
  }

  void _reload() {
    setState(() => _futureHistory = _storageService.getHistory());
  }

  /// Hapus langsung dari list yang tampil (tanpa reload), lalu simpan.
  void _remove(SearchHistoryItem item, List<SearchHistoryItem> items) {
    setState(() => items.remove(item));
    _storageService.removeFromHistory(item.city);
  }

  Future<void> _clearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua riwayat?'),
        content: const Text('Daftar pencarian yang tersimpan akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _storageService.clearHistory();
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SearchHistoryItem>>(
      future: _futureHistory,
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Pencarian'),
            actions: [
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Hapus semua',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: _clearAll,
                ),
            ],
          ),
          body: _buildBody(snapshot, items),
        );
      },
    );
  }

  Widget _buildBody(
    AsyncSnapshot<List<SearchHistoryItem>> snapshot,
    List<SearchHistoryItem> items,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(child: Text('Gagal memuat riwayat: ${snapshot.error}'));
    }
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history_toggle_off, size: 64, color: Colors.grey),
              SizedBox(height: 12),
              Text(
                'Belum ada riwayat pencarian.\n'
                'Cari sebuah kota untuk mulai.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == items.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Geser item ke samping untuk menghapus.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          );
        }
        final item = items[index];
        return Dismissible(
          key: ValueKey(item.city),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _remove(item, items),
          child: _HistoryTile(
            item: item,
            onTap: () => Navigator.pop(context, item.city),
          ),
        );
      },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final SearchHistoryItem item;
  final VoidCallback onTap;

  const _HistoryTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final category = AqiCategory.fromAqi(item.aqi);
    final color = category?.color ?? Colors.grey;
    final onColor = category?.onColor ?? Colors.white;

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color,
        child: Text(
          item.aqi < 0 ? '-' : '${item.aqi}',
          style: TextStyle(
            color: onColor,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
      title: Text(item.city, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        '${item.stationName}\n'
        '${category?.label ?? 'Tidak tersedia'} • ${_formatDate(item.searchedAt)}',
      ),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
    );
  }

  static String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} '
        '${two(d.hour)}:${two(d.minute)}';
  }
}
