import 'package:material_ui/material_ui.dart';

/// Model data kualitas udara dari API WAQI.
class AirQuality {
  final int aqi;
  final String stationName;
  final String dominantPollutant;
  final String updatedAt;
  final Map<String, double> pollutants;

  /// Diisi jika kota yang dicari tidak punya stasiun sendiri, sehingga
  /// data diambil dari stasiun terdekat. Berisi nama kota yang dicari.
  final String? nearestFor;

  const AirQuality({
    required this.aqi,
    required this.stationName,
    required this.dominantPollutant,
    required this.updatedAt,
    required this.pollutants,
    this.nearestFor,
  });

  factory AirQuality.fromJson(Map<String, dynamic> json, {String? nearestFor}) {
    final data = json['data'] as Map<String, dynamic>;

    // Parsing parameter polutan (iaqi), contoh: {"pm25": {"v": 57}}
    final iaqi = (data['iaqi'] as Map<String, dynamic>?) ?? {};
    final pollutants = <String, double>{};
    iaqi.forEach((key, value) {
      final v = (value is Map) ? value['v'] : null;
      if (v is num) pollutants[key] = v.toDouble();
    });

    final rawAqi = data['aqi'];
    final aqi = rawAqi is num ? rawAqi.toInt() : int.tryParse('$rawAqi') ?? -1;

    return AirQuality(
      aqi: aqi,
      stationName: (data['city']?['name'] ?? 'Tidak diketahui').toString(),
      dominantPollutant: (data['dominentpol'] ?? '-').toString(),
      updatedAt: (data['time']?['s'] ?? '-').toString(),
      pollutants: pollutants,
      nearestFor: nearestFor,
    );
  }

  /// Kategori kualitas udara (null jika AQI tidak tersedia).
  AqiCategory? get aqiCategory => AqiCategory.fromAqi(aqi);

  /// Nama kategori kualitas udara berdasarkan standar US EPA.
  String get category => aqiCategory?.fullLabel ?? 'Tidak Tersedia';

  /// Warna indikator sesuai kategori.
  Color get color => aqiCategory?.color ?? Colors.grey;

  /// Nama polutan yang mudah dibaca.
  static String pollutantLabel(String key) {
    const labels = {
      'pm25': 'PM2.5',
      'pm10': 'PM10',
      'o3': 'O₃',
      'no2': 'NO₂',
      'so2': 'SO₂',
      'co': 'CO',
      't': 'Suhu (°C)',
      'h': 'Kelembapan (%)',
      'p': 'Tekanan (hPa)',
      'w': 'Angin (m/s)',
      'wg': 'Hembusan Angin',
      'dew': 'Titik Embun',
      'r': 'Curah Hujan',
    };
    return labels[key] ?? key.toUpperCase();
  }
}


/// Kategori Indeks Kualitas Udara (standar US EPA).
enum AqiCategory {
  baik('Baik', 'Baik', 0, 50, Color(0xFF009966)),
  sedang('Sedang', 'Sedang', 51, 100, Color(0xFFFFDE33)),
  sensitif('Sensitif', 'Tidak Sehat bagi Kelompok Sensitif', 101, 150,
      Color(0xFFFF9933)),
  tidakSehat('Tidak Sehat', 'Tidak Sehat', 151, 200, Color(0xFFCC0033)),
  sangatTidakSehat('Sangat Tidak Sehat', 'Sangat Tidak Sehat', 201, 300,
      Color(0xFF660099)),
  berbahaya('Berbahaya', 'Berbahaya', 301, null, Color(0xFF7E0023));

  final String label;
  final String fullLabel;
  final int min;
  final int? max;
  final Color color;

  const AqiCategory(this.label, this.fullLabel, this.min, this.max, this.color);

  String get range => max == null ? '$min+' : '$min-$max';

  /// Warna teks yang kontras dengan [color].
  Color get onColor =>
      color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;

  bool contains(int aqi) => aqi >= min && (max == null || aqi <= max!);

  static AqiCategory? fromAqi(int aqi) {
    if (aqi < 0) return null;
    for (final c in values) {
      if (c.contains(aqi)) return c;
    }
    return null;
  }
}
