import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/negara.dart';

/// Countries GraphQL API (tanpa key).
class CountriesApi {
  CountriesApi(this._client);

  final http.Client _client;

  static final _url = Uri.parse('https://countries.trevorblades.com/graphql');
  static const _query =
      '{ countries { code name native capital currency continent { code } languages { code } } }';

  /// Body mentah, disimpan apa adanya sebagai cache.
  Future<String> fetchRaw() async {
    final res = await _client
        .post(
          _url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'query': _query}),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw http.ClientException('Countries API ${res.statusCode}', _url);
    }
    return res.body;
  }

  static List<Negara> parse(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    if (json['errors'] != null) throw const FormatException('Countries API mengembalikan error');
    final list = (json['data'] as Map<String, dynamic>)['countries'] as List;
    return [for (final c in list) Negara.fromApi(c as Map<String, dynamic>)];
  }
}
