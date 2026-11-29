import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/air_quality_model.dart';
import '../models/station_model.dart';

/// Service untuk mengambil data AQI dari API WAQI.
///
/// Alur pencarian kota:
/// 1. Coba `feed/{city}` langsung.
/// 2. Jika WAQI membalas "Unknown station" (kota tidak punya stasiun sendiri,
///    contoh: Makassar), cari koordinat kota via Open-Meteo Geocoding
///    (gratis, tanpa API key), lalu ambil stasiun terdekat lewat
///    `feed/geo:{lat};{lng}`.
class AqiService {
  static const String _waqiUrl = 'https://api.waqi.info';
  static const String _baseUrl = '$_waqiUrl/feed';
  static const String _token = '40d22bf38650b224b6ead128933518336d6a3486';
  static const String _geocodeUrl =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const Duration _timeout = Duration(seconds: 15);

  /// Batas wilayah Indonesia & sekitarnya (lat1,lng1,lat2,lng2).
  static const String indonesiaBounds = '-11,94,6.5,141.5';

  final http.Client _client;

  AqiService({http.Client? client}) : _client = client ?? http.Client();

  /// Ambil data AQI berdasarkan nama kota.
  Future<AirQuality> fetchAirQuality(String city) {
    final query = city.trim();
    if (query.isEmpty) {
      return Future.error(Exception('Nama kota tidak boleh kosong.'));
    }

    return _guard(() async {
      // 1) Cari berdasarkan nama kota.
      final body = await _getJson(
        Uri.parse('$_baseUrl/${Uri.encodeComponent(query)}/?token=$_token'),
      );
      if (body['status'] == 'ok') {
        return AirQuality.fromJson(body);
      }

      final msg = body['data']?.toString() ?? 'Unknown error';
      if (!msg.toLowerCase().contains('unknown station')) {
        throw Exception('Gagal memuat data: $msg');
      }

      // 2) Fallback: stasiun terdekat berdasarkan koordinat kota.
      final coords = await _geocode(query);
      if (coords == null) {
        throw Exception('Kota "$query" tidak ditemukan.');
      }

      final geoBody = await _getJson(
        Uri.parse('$_baseUrl/geo:${coords.lat};${coords.lng}/?token=$_token'),
      );
      if (geoBody['status'] != 'ok') {
        throw Exception('Tidak ada stasiun pemantau di sekitar "$query".');
      }
      return AirQuality.fromJson(geoBody, nearestFor: query);
    });
  }

  /// Ambil data AQI stasiun terdekat dari koordinat.
  Future<AirQuality> fetchByGeo(double lat, double lng) {
    return _guard(() async {
      final body = await _getJson(
        Uri.parse('$_baseUrl/geo:$lat;$lng/?token=$_token'),
      );
      if (body['status'] != 'ok') {
        throw Exception('Gagal memuat data stasiun: ${body['data']}');
      }
      return AirQuality.fromJson(body);
    });
  }

  /// Ambil semua stasiun (beserta AQI) di dalam batas wilayah.
  Future<List<StationSummary>> fetchStations({
    String bounds = indonesiaBounds,
  }) {
    return _guard(() async {
      final body = await _getJson(
        Uri.parse(
          '$_waqiUrl/v2/map/bounds?latlng=$bounds&networks=all&token=$_token',
        ),
      );
      if (body['status'] != 'ok' || body['data'] is! List) {
        throw Exception('Gagal memuat daftar stasiun: ${body['data']}');
      }
      return (body['data'] as List)
          .whereType<Map<String, dynamic>>()
          .map(StationSummary.tryParse)
          .whereType<StationSummary>()
          .toList();
    });
  }

  /// Ubah error teknis menjadi pesan yang ramah pengguna.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw Exception('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw Exception('Waktu permintaan habis. Coba lagi.');
    } on FormatException {
      throw Exception('Format respons tidak valid.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode}).');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Mengubah nama kota menjadi koordinat. Mengembalikan null jika tidak ada.
  Future<({double lat, double lng})?> _geocode(String city) async {
    final uri = Uri.parse(_geocodeUrl).replace(
      queryParameters: {'name': city, 'count': '1'},
    );
    final body = await _getJson(uri);
    final results = body['results'];
    if (results is! List || results.isEmpty) return null;

    final first = results.first as Map<String, dynamic>;
    final lat = first['latitude'];
    final lng = first['longitude'];
    if (lat is! num || lng is! num) return null;
    return (lat: lat.toDouble(), lng: lng.toDouble());
  }
}
