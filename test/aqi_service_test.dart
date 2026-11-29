import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:air_quality_app/services/aqi_service.dart';

void main() {
  test('falls back to nearest station when city is unknown', () async {
    final client = MockClient((request) async {
      final url = request.url.toString();
      if (url.contains('feed/Makassar')) {
        return http.Response(
          jsonEncode({'status': 'error', 'data': 'Unknown station'}),
          200,
        );
      }
      if (url.contains('geocoding-api')) {
        return http.Response(
          jsonEncode({
            'results': [
              {'latitude': -5.14861, 'longitude': 119.43194},
            ],
          }),
          200,
        );
      }
      if (url.contains('feed/geo:-5.14861;119.43194')) {
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'data': {
              'aqi': 64,
              'city': {'name': 'Maros, Indonesia'},
              'iaqi': {
                'pm25': {'v': 64},
              },
            },
          }),
          200,
        );
      }
      return http.Response('not found', 404);
    });

    final result = await AqiService(client: client).fetchAirQuality('Makassar');
    expect(result.aqi, 64);
    expect(result.stationName, 'Maros, Indonesia');
    expect(result.nearestFor, 'Makassar');
  });

  test('throws not found when geocoding has no result', () async {
    final client = MockClient((request) async {
      if (request.url.host == 'api.waqi.info') {
        return http.Response(
          jsonEncode({'status': 'error', 'data': 'Unknown station'}),
          200,
        );
      }
      return http.Response(jsonEncode({'generationtime_ms': 0.1}), 200);
    });

    expect(
      () => AqiService(client: client).fetchAirQuality('Xyzabc'),
      throwsA(predicate((e) => e.toString().contains('tidak ditemukan'))),
    );
  });
}
