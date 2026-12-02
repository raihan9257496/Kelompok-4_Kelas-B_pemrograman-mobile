import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/kurs.dart';

/// Kurs harian dari Frankfurter (data ECB, tanpa key).
class FrankfurterApi {
  FrankfurterApi(this._client);

  final http.Client _client;

  Future<Kurs> latest(String dari, {String ke = 'IDR'}) async {
    final url = Uri.https('api.frankfurter.dev', '/v1/latest', {'from': dari, 'to': ke});
    final res = await _client.get(url).timeout(const Duration(seconds: 15));
    if (res.statusCode == 404 || res.statusCode == 422) throw KursTidakTersedia(dari);
    if (res.statusCode != 200) throw http.ClientException('Frankfurter ${res.statusCode}', url);

    final j = jsonDecode(res.body) as Map<String, dynamic>;
    final rates = j['rates'] as Map<String, dynamic>;
    return Kurs(
      dari: dari,
      ke: ke,
      nilai: (rates[ke] as num).toDouble(),
      tanggal: DateTime.parse(j['date'] as String),
    );
  }
}
