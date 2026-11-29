import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:air_quality_app/models/air_quality_model.dart';
import 'package:air_quality_app/models/search_history_model.dart';
import 'package:air_quality_app/services/aqi_service.dart';
import 'package:air_quality_app/services/storage_service.dart';

void main() {
  group('Riwayat pencarian', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    SearchHistoryItem item(String city, int aqi) => SearchHistoryItem(
          city: city,
          stationName: '$city station',
          aqi: aqi,
          searchedAt: DateTime(2026, 11, 29),
        );

    test('terbaru di atas dan tanpa duplikat', () async {
      final storage = StorageService();
      await storage.addToHistory(item('Jakarta', 120));
      await storage.addToHistory(item('Bandung', 40));
      await storage.addToHistory(item('jakarta', 90)); // duplikat

      final history = await storage.getHistory();
      expect(history.map((e) => e.city), ['jakarta', 'Bandung']);
      expect(history.first.aqi, 90);
    });

    test('hapus satu dan hapus semua', () async {
      final storage = StorageService();
      await storage.addToHistory(item('Jakarta', 120));
      await storage.addToHistory(item('Bandung', 40));

      await storage.removeFromHistory('Jakarta');
      expect((await storage.getHistory()).map((e) => e.city), ['Bandung']);

      await storage.clearHistory();
      expect(await storage.getHistory(), isEmpty);
    });
  });

  test('AqiCategory memetakan rentang dengan benar', () {
    expect(AqiCategory.fromAqi(-1), isNull);
    expect(AqiCategory.fromAqi(0), AqiCategory.baik);
    expect(AqiCategory.fromAqi(50), AqiCategory.baik);
    expect(AqiCategory.fromAqi(51), AqiCategory.sedang);
    expect(AqiCategory.fromAqi(150), AqiCategory.sensitif);
    expect(AqiCategory.fromAqi(200), AqiCategory.tidakSehat);
    expect(AqiCategory.fromAqi(300), AqiCategory.sangatTidakSehat);
    expect(AqiCategory.fromAqi(301), AqiCategory.berbahaya);
  });

  test('fetchStations mengabaikan stasiun tanpa AQI', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/v2/map/bounds');
      return http.Response(
        jsonEncode({
          'status': 'ok',
          'data': [
            {
              'lat': -5.44,
              'lon': 105.25,
              'aqi': '82',
              'station': {'name': 'Bandar Lampung', 'time': 't'},
            },
            {
              'lat': 1.0,
              'lon': 2.0,
              'aqi': '-',
              'station': {'name': 'Rusak', 'time': 't'},
            },
          ],
        }),
        200,
      );
    });

    final stations = await AqiService(client: client).fetchStations();
    expect(stations.length, 1);
    expect(stations.first.name, 'Bandar Lampung');
    expect(stations.first.aqi, 82);
  });
}
