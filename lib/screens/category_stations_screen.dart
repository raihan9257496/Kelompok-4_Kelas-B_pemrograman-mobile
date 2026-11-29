import 'package:material_ui/material_ui.dart';

import '../models/air_quality_model.dart';
import '../models/station_model.dart';
import '../services/aqi_service.dart';
import 'home_screen.dart';

/// Daftar lokasi/stasiun (Indonesia & sekitarnya) yang AQI-nya masuk
/// ke kategori yang dipilih.
class CategoryStationsScreen extends StatefulWidget {
  final AqiCategory initialCategory;

  const CategoryStationsScreen({super.key, required this.initialCategory});

  @override
  State<CategoryStationsScreen> createState() => _CategoryStationsScreenState();
}

class _CategoryStationsScreenState extends State<CategoryStationsScreen> {
  final AqiService _aqiService = AqiService();
  late Future<List<StationSummary>> _futureStations;
  late AqiCategory _selected = widget.initialCategory;

  @override
  void initState() {
    super.initState();
    _futureStations = _aqiService.fetchStations();
  }

  void _retry() {
    setState(() => _futureStations = _aqiService.fetchStations());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kualitas Udara: ${_selected.label}'),
        backgroundColor: _selected.color,
        foregroundColor: _selected.onColor,
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _retry,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategorySelector(),
          Expanded(
            child: FutureBuilder<List<StationSummary>>(
              future: _futureStations,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return _buildError(snapshot.error);
                }
                return _buildList(snapshot.data ?? []);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Pilihan kategori agar bisa berganti tanpa kembali ke halaman sebelumnya.
  Widget _buildCategorySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        children: [
          for (final c in AqiCategory.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(c.label),
                selected: c == _selected,
                avatar: CircleAvatar(backgroundColor: c.color, radius: 7),
                showCheckmark: false,
                onSelected: (_) => setState(() => _selected = c),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildError(Object? error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<StationSummary> all) {
    final stations = all.where((s) => _selected.contains(s.aqi)).toList()
      ..sort((a, b) => b.aqi.compareTo(a.aqi));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            '${stations.length} lokasi dengan AQI ${_selected.range} '
            '(${_selected.fullLabel}) dari ${all.length} stasiun '
            'di Indonesia & sekitarnya.',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
        Expanded(
          child: stations.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Saat ini tidak ada lokasi dengan kategori '
                      '"${_selected.label}".',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: stations.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => _buildTile(stations[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildTile(StationSummary s) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _selected.color,
        child: Text(
          '${s.aqi}',
          style: TextStyle(
            color: _selected.onColor,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
      title: Text(s.name),
      subtitle: Text(
        '${s.lat.toStringAsFixed(3)}, ${s.lon.toStringAsFixed(3)}',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => HomeScreen(initialStation: s)),
      ),
    );
  }
}
