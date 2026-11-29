/// Satu entri riwayat pencarian kota.
class SearchHistoryItem {
  final String city;
  final String stationName;
  final int aqi;
  final DateTime searchedAt;

  const SearchHistoryItem({
    required this.city,
    required this.stationName,
    required this.aqi,
    required this.searchedAt,
  });

  factory SearchHistoryItem.fromJson(Map<String, dynamic> json) {
    return SearchHistoryItem(
      city: json['city'] as String,
      stationName: (json['stationName'] ?? json['city']) as String,
      aqi: (json['aqi'] as num?)?.toInt() ?? -1,
      searchedAt: DateTime.tryParse('${json['searchedAt']}') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'stationName': stationName,
        'aqi': aqi,
        'searchedAt': searchedAt.toIso8601String(),
      };
}
