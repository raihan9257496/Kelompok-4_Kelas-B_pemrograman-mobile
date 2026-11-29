import 'package:material_ui/material_ui.dart';

import '../models/air_quality_model.dart';
import '../models/search_history_model.dart';
import '../models/station_model.dart';
import '../services/aqi_service.dart';
import '../services/storage_service.dart';
import '../widgets/aqi_category_bar.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  /// Kota dari halaman Welcome/Riwayat. Jika null, pakai kota terakhir.
  final String? initialCity;

  /// Stasiun dari daftar kategori (dimuat berdasarkan koordinat).
  final StationSummary? initialStation;

  const HomeScreen({super.key, this.initialCity, this.initialStation});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AqiService _aqiService = AqiService();
  final StorageService _storageService = StorageService();
  final TextEditingController _searchController = TextEditingController();

  late Future<AirQuality> _futureAqi;
  String _currentCity = StorageService.defaultCity;

  /// Terisi jika sedang menampilkan stasiun dari daftar kategori.
  StationSummary? _station;

  @override
  void initState() {
    super.initState();
    _station = widget.initialStation;
    _futureAqi = _loadInitial();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Urutan prioritas data awal:
  /// 1. Stasiun dari daftar kategori.
  /// 2. Kota dari halaman Welcome/Riwayat (disimpan bila berhasil).
  /// 3. Kota terakhir dari SharedPreferences.
  Future<AirQuality> _loadInitial() async {
    final station = _station;
    if (station != null) {
      return _aqiService.fetchByGeo(station.lat, station.lon);
    }
    final fromArgs = widget.initialCity?.trim();
    if (fromArgs != null && fromArgs.isNotEmpty) {
      _currentCity = fromArgs;
      _searchController.text = fromArgs;
      return _fetchAndSave(fromArgs);
    }
    final city = await _storageService.getLastCity();
    _currentCity = city;
    _searchController.text = city;
    return _aqiService.fetchAirQuality(city);
  }

  /// Ambil data AQI kota; jika berhasil, simpan sebagai kota terakhir
  /// dan tambahkan ke riwayat pencarian.
  Future<AirQuality> _fetchAndSave(String city) async {
    final result = await _aqiService.fetchAirQuality(city);
    await _storageService.saveLastCity(city);
    await _storageService.addToHistory(
      SearchHistoryItem(
        city: city,
        stationName: result.stationName,
        aqi: result.aqi,
        searchedAt: DateTime.now(),
      ),
    );
    return result;
  }

  void _searchCity(String city) {
    FocusScope.of(context).unfocus();
    _searchController.text = city;
    setState(() {
      _station = null;
      _currentCity = city;
      _futureAqi = _fetchAndSave(city);
    });
  }

  void _search() {
    final city = _searchController.text.trim();
    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nama kota terlebih dahulu.')),
      );
      return;
    }
    _searchCity(city);
  }

  void _retry() {
    final station = _station;
    setState(() {
      _futureAqi = station != null
          ? _aqiService.fetchByGeo(station.lat, station.lon)
          : _fetchAndSave(_currentCity);
    });
  }

  Future<void> _openHistory() async {
    final city = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
    if (city != null && mounted) _searchCity(city);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Air Quality App'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Riwayat pencarian',
            icon: const Icon(Icons.history),
            onPressed: _openHistory,
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        child: Material(elevation: 8, child: AqiCategoryBar()),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: FutureBuilder<AirQuality>(
                future: _futureAqi,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _buildError(snapshot.error);
                  }
                  if (snapshot.hasData) {
                    return _buildSuccess(snapshot.data!);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Search Bar ----------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Cari kota (mis. Jakarta)',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _search,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            child: const Text('Cari'),
          ),
        ],
      ),
    );
  }

  // ---------------- Error State ----------------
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
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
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

  // ---------------- Success State ----------------
  Widget _buildSuccess(AirQuality data) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildAqiCard(data),
        const SizedBox(height: 16),
        _buildPollutantCard(data),
      ],
    );
  }

  Widget _buildAqiCard(AirQuality data) {
    final color = data.color;
    // Teks gelap untuk warna latar terang (kuning), terang untuk lainnya.
    final textColor =
        color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;

    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        color: color,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: textColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    data.stationName,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (data.nearestFor != null) ...[
              const SizedBox(height: 6),
              Text(
                'Stasiun terdekat dari ${data.nearestFor} '
                '(belum ada stasiun di kota ini)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              data.aqi < 0 ? '-' : '${data.aqi}',
              style: TextStyle(
                color: textColor,
                fontSize: 72,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'AQI',
              style: TextStyle(color: textColor, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: textColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                data.category,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Polutan dominan: '
              '${AirQuality.pollutantLabel(data.dominantPollutant)}',
              style: TextStyle(color: textColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Diperbarui: ${data.updatedAt}',
              style: TextStyle(color: textColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollutantCard(AirQuality data) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Parameter Polutan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            if (data.pollutants.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Data polutan tidak tersedia.'),
              )
            else
              ...data.pollutants.entries.map(
                (e) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.blur_on),
                  title: Text(AirQuality.pollutantLabel(e.key)),
                  trailing: Text(
                    e.value.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
