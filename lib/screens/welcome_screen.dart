import 'package:material_ui/material_ui.dart';

import '../models/air_quality_model.dart';
import '../services/storage_service.dart';
import '../widgets/aqi_category_bar.dart';
import 'history_screen.dart';
import 'home_screen.dart';

/// Halaman sambutan yang tampil pertama kali saat aplikasi dibuka.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final StorageService _storageService = StorageService();
  final TextEditingController _searchController = TextEditingController();
  late Future<String> _lastCity = _storageService.getLastCity();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openHome({String? city}) async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HomeScreen(initialCity: city)),
    );
    // Perbarui "Kota terakhir" setelah kembali dari HomeScreen.
    if (mounted) {
      setState(() => _lastCity = _storageService.getLastCity());
    }
  }

  Future<void> _openHistory() async {
    final city = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
    if (city != null && mounted) _openHome(city: city);
  }

  void _search() {
    final city = _searchController.text.trim();
    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ketik nama kota dulu, ya.')),
      );
      return;
    }
    _openHome(city: city);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [scheme.primary, scheme.primaryContainer],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    _buildHero(scheme),
                    const SizedBox(height: 32),
                    _buildActionCard(scheme),
                    const SizedBox(height: 24),
                    _buildLegend(scheme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero(ColorScheme scheme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: scheme.onPrimary.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.air, size: 72, color: scheme.onPrimary),
        ),
        const SizedBox(height: 20),
        Text(
          'Air Quality',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: scheme.onPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Pantau kualitas udara di kotamu secara real-time\n'
          'dan jaga kesehatan setiap hari.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: scheme.onPrimary.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(ColorScheme scheme) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tombol Mulai: langsung lihat kota terakhir.
            FutureBuilder<String>(
              future: _lastCity,
              builder: (context, snapshot) {
                final city = snapshot.data ?? StorageService.defaultCity;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openHome(),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Mulai'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 16, color: scheme.outline),
                        const SizedBox(width: 4),
                        Text(
                          'Kota terakhir: $city',
                          style: TextStyle(color: scheme.outline),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('atau cari kota lain'),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
            ),
            // Kolom cari kota.
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                      hintText: 'Mis. Jakarta, Bandung',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _search,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                  child: const Text('Cari'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Tombol riwayat pencarian.
            TextButton.icon(
              onPressed: _openHistory,
              icon: const Icon(Icons.manage_history),
              label: const Text('Lihat Riwayat Pencarian'),
            ),
          ],
        ),
      ),
    );
  }

  /// Tombol kategori AQI. Ditekan -> daftar lokasi dengan kategori tsb.
  Widget _buildLegend(ColorScheme scheme) {
    return Column(
      children: [
        Text(
          'Kategori Indeks Kualitas Udara (AQI)',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Ketuk kategori untuk melihat daftar lokasinya',
          style: TextStyle(
            fontSize: 12,
            color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in AqiCategory.values)
              ActionChip(
                avatar: CircleAvatar(backgroundColor: c.color, radius: 8),
                label: Text('${c.range}  ${c.label}'),
                visualDensity: VisualDensity.compact,
                onPressed: () => AqiCategoryBar.open(context, c),
              ),
          ],
        ),
      ],
    );
  }
}
