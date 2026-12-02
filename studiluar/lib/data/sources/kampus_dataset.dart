import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/kampus.dart';

/// Dataset kampus dunia (JSON ±2,25 MB, ±10 ribu entri).
class KampusDataset {
  KampusDataset(this._client);

  final http.Client _client;

  static final url = Uri.parse(
    'https://raw.githubusercontent.com/Hipo/university-domains-list/master/world_universities_and_domains.json',
  );

  Future<String> download() async {
    final res = await _client.get(url).timeout(const Duration(seconds: 60));
    if (res.statusCode != 200) throw http.ClientException('Dataset ${res.statusCode}', url);
    return utf8.decode(res.bodyBytes);
  }
}

/// Fungsi top-level untuk `compute()`: parse JSON besar di isolate terpisah.
/// Entri tanpa domain dilewati karena domain dipakai sebagai ID.
List<Kampus> parseKampus(String body) {
  final list = jsonDecode(body) as List;
  return [
    for (final e in list)
      if (((e as Map<String, dynamic>)['domains'] as List?)?.isNotEmpty ?? false)
        Kampus.fromDataset(e),
  ];
}
