import 'dart:convert';

import 'package:http/http.dart' as http;

/// Foto utama artikel Wikipedia (REST API ringkasan, tanpa key). Dipakai untuk foto
/// ibu kota di Detail negara. Lisensi foto Creative Commons, jadi UI menampilkan sumbernya.
class WikipediaApi {
  WikipediaApi(this._client);

  final http.Client _client;

  // Wikimedia meminta User-Agent yang menjelaskan aplikasi.
  static const _header = {'Api-User-Agent': 'StudiLuar/1.0 (aplikasi tugas kuliah, Flutter)'};

  /// URL foto artikel [judul], atau null kalau artikel tidak ada, halaman disambiguasi,
  /// atau tanpa foto.
  Future<String?> foto(String judul) async {
    final path = '/api/rest_v1/page/summary/${Uri.encodeComponent(judul.replaceAll(' ', '_'))}';
    final res = await _client
        .get(Uri.https('en.wikipedia.org', path), headers: _header)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) throw http.ClientException('Wikipedia ${res.statusCode}');
    return urlFotoDariRingkasan(jsonDecode(res.body) as Map<String, dynamic>);
  }
}

final _lebarThumbnail = RegExp(r'/\d+px-');

/// Thumbnail ringkasan Wikipedia lebarnya kecil (±320 px); minta 960 px supaya tajam
/// di header selebar layar. 960 termasuk ukuran standar thumbnail Wikimedia.
String? urlFotoDariRingkasan(Map<String, dynamic> j) {
  if (j['type'] == 'disambiguation') return null;
  final thumb = j['thumbnail'] as Map<String, dynamic>?;
  final asli = j['originalimage'] as Map<String, dynamic>?;
  final src = thumb?['source'] as String?;
  if (src == null) return null;
  final lebarAsli = (asli?['width'] as num?) ?? 0;
  // Foto asli yang lebih kecil dari 960 px tidak bisa diperbesar lewat thumbnail.
  if (lebarAsli > 0 && lebarAsli <= 960) return asli!['source'] as String?;
  return src.replaceFirst(_lebarThumbnail, '/960px-');
}
