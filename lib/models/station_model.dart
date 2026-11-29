/// Ringkasan stasiun dari endpoint WAQI `map/bounds`.
class StationSummary {
  final String name;
  final double lat;
  final double lon;
  final int aqi;
  final String time;

  const StationSummary({
    required this.name,
    required this.lat,
    required this.lon,
    required this.aqi,
    required this.time,
  });

  /// Mengembalikan null jika data tidak lengkap atau AQI tidak tersedia ("-").
  static StationSummary? tryParse(Map<String, dynamic> json) {
    final lat = json['lat'];
    final lon = json['lon'];
    final aqi = int.tryParse('${json['aqi']}');
    final station = json['station'];
    if (lat is! num || lon is! num || aqi == null || station is! Map) {
      return null;
    }
    return StationSummary(
      name: '${station['name'] ?? 'Tanpa nama'}',
      lat: lat.toDouble(),
      lon: lon.toDouble(),
      aqi: aqi,
      time: '${station['time'] ?? ''}',
    );
  }
}
