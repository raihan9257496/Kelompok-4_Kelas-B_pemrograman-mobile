import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/info_kampus.dart';

/// Info kampus dari Wikipedia (ringkasan, foto) dan Wikidata (fakta), tanpa key.
///
/// Alur: cari 3 kandidat artikel Wikipedia dengan nama kampus → ambil fakta ketiganya
/// dari Wikidata dalam satu query → pakai kandidat yang situs resminya (P856) cocok
/// dengan domain kampus di dataset. Tidak ada yang cocok = null, supaya artikel kampus
/// lain yang namanya mirip tidak pernah ditampilkan.
class InfoKampusApi {
  InfoKampusApi(this._client);

  final http.Client _client;

  // Wikimedia menolak User-Agent bawaan; minta yang menjelaskan aplikasi.
  static const _header = {
    'User-Agent': 'StudiLuar/1.0 (aplikasi tugas kuliah, Flutter)',
    'Accept': 'application/json',
  };
  static const _batas = Duration(seconds: 20);

  Future<InfoKampus?> cari({required String nama, required String domain}) async {
    final kandidat = await _kandidat(nama);
    if (kandidat.isEmpty) return null;
    final fakta = await _fakta([for (final k in kandidat) k.qid]);
    for (final k in kandidat) {
      final f = fakta[k.qid];
      if (f == null || !situsCocok(f['situs'], domain)) continue;
      final judulId = f['judulId'];
      final ringkasan = (judulId == null ? null : await _ringkasanId(judulId)) ?? k.ringkasan;
      final koordinat = parseKoordinat(f['koordinat']);
      return InfoKampus(
        foto: fotoCommons(f['foto']) ?? k.foto,
        ringkasan: ringkasan,
        didirikan: int.tryParse((f['didirikan'] ?? '').split('-').first),
        mahasiswa: double.tryParse(f['mahasiswa'] ?? '')?.round(),
        jenis: jenisDari(f['jenis']),
        afiliasi: daftarAfiliasi(f['afiliasi']),
        fakultas: daftarFakultas(f['fakultas']),
        lat: koordinat?.$1,
        lng: koordinat?.$2,
        artikel:
            'https://en.wikipedia.org/wiki/${Uri.encodeComponent(k.judul.replaceAll(' ', '_'))}',
      );
    }
    return null;
  }

  Future<List<({String qid, String judul, String? ringkasan, String? foto})>> _kandidat(
    String nama,
  ) async {
    final uri = Uri.https('en.wikipedia.org', '/w/api.php', {
      'action': 'query',
      'format': 'json',
      'formatversion': '2',
      'generator': 'search',
      'gsrsearch': nama,
      'gsrlimit': '3',
      'prop': 'pageprops|extracts|pageimages',
      'ppprop': 'wikibase_item',
      'exintro': '1',
      'explaintext': '1',
      'exsentences': '3',
      'exlimit': '3',
      'piprop': 'thumbnail',
      'pithumbsize': '960',
    });
    final res = await _client.get(uri, headers: _header).timeout(_batas);
    if (res.statusCode != 200) throw http.ClientException('Wikipedia ${res.statusCode}', uri);
    final pages = ((jsonDecode(res.body) as Map)['query']?['pages'] as List?) ?? const [];
    final hasil = [
      for (final p in pages.cast<Map<String, dynamic>>())
        if (p['pageprops']?['wikibase_item'] case final String qid)
          (
            indeks: p['index'] as int? ?? 99,
            qid: qid,
            judul: p['title'] as String,
            ringkasan: (p['extract'] as String?)?.trim(),
            // Gambar SVG biasanya lambang atau logo, bukan foto kampus.
            foto: switch (p['thumbnail']?['source']) {
              final String s when !s.contains('.svg') => s,
              _ => null,
            },
          ),
    ]..sort((a, b) => a.indeks.compareTo(b.indeks));
    return [
      for (final h in hasil) (qid: h.qid, judul: h.judul, ringkasan: h.ringkasan, foto: h.foto),
    ];
  }

  /// Fakta Wikidata per QID, nilai ganda digabung dengan "|".
  Future<Map<String, Map<String, String>>> _fakta(List<String> qid) async {
    final nilai = 'VALUES ?item { ${qid.map((q) => 'wd:$q').join(' ')} }';
    // Tiap daftar bernilai ganda di subquery sendiri. Kalau digabung dalam satu WHERE,
    // OPTIONAL-nya saling dikalikan (kampus besar: puluhan college × keanggotaan × jenis)
    // dan query bisa lewat batas waktu.
    String daftarLabel(String nama, String properti) =>
        '''
  OPTIONAL { SELECT ?item (GROUP_CONCAT(DISTINCT ?l; separator="|") AS ?$nama) WHERE {
    $nilai ?item $properti ?x . ?x rdfs:label ?l FILTER(LANG(?l) = "en") } GROUP BY ?item }''';
    final query =
        '''
SELECT ?item ?situs ?didirikan ?mahasiswa ?koordinat ?foto ?judulId ?jenis ?afiliasi ?fakultas
WHERE {
  $nilai
  OPTIONAL { SELECT ?item (SAMPLE(?w) AS ?situs) WHERE { $nilai ?item wdt:P856 ?w } GROUP BY ?item }
  OPTIONAL { SELECT ?item (MIN(?m) AS ?didirikan) WHERE { $nilai ?item wdt:P571 ?m } GROUP BY ?item }
  OPTIONAL { SELECT ?item (MAX(?s) AS ?mahasiswa) WHERE { $nilai ?item wdt:P2196 ?s } GROUP BY ?item }
  OPTIONAL { SELECT ?item (SAMPLE(?k) AS ?koordinat) WHERE { $nilai ?item wdt:P625 ?k } GROUP BY ?item }
  OPTIONAL { SELECT ?item (SAMPLE(?g) AS ?foto) WHERE { $nilai ?item wdt:P18 ?g } GROUP BY ?item }
  OPTIONAL { SELECT ?item (SAMPLE(?n) AS ?judulId) WHERE {
    $nilai ?art schema:about ?item ; schema:isPartOf <https://id.wikipedia.org/> ; schema:name ?n
  } GROUP BY ?item }
${daftarLabel('jenis', 'wdt:P31')}
${daftarLabel('afiliasi', 'wdt:P463')}
${daftarLabel('fakultas', 'wdt:P355|wdt:P527')}
}''';
    final uri = Uri.https('query.wikidata.org', '/sparql', {'query': query, 'format': 'json'});
    final res = await _client.get(uri, headers: _header).timeout(_batas);
    if (res.statusCode != 200) throw http.ClientException('Wikidata ${res.statusCode}', uri);
    final rows = (jsonDecode(res.body) as Map)['results']['bindings'] as List;
    return {
      for (final r in rows.cast<Map<String, dynamic>>())
        (r['item']['value'] as String).split('/').last: {
          for (final e in r.entries)
            if (e.key != 'item' && (e.value['value'] as String).isNotEmpty)
              e.key: e.value['value'] as String,
        },
    };
  }

  /// Ringkasan Wikipedia Bahasa Indonesia, kalau artikelnya ada.
  Future<String?> _ringkasanId(String judul) async {
    try {
      final path = '/api/rest_v1/page/summary/${Uri.encodeComponent(judul.replaceAll(' ', '_'))}';
      final res = await _client
          .get(Uri.https('id.wikipedia.org', path), headers: _header)
          .timeout(_batas);
      if (res.statusCode != 200) return null;
      final teks = ((jsonDecode(res.body) as Map)['extract'] as String?)?.trim();
      return (teks == null || teks.isEmpty) ? null : teks;
    } catch (_) {
      return null;
    }
  }
}

String _host(String s) {
  final h = (Uri.tryParse(s.contains('://') ? s : 'https://$s')?.host ?? '').toLowerCase();
  return h.startsWith('www.') ? h.substring(4) : h;
}

/// Situs resmi di Wikidata cocok dengan domain dataset, termasuk subdomain
/// (`www.kyoto-u.ac.jp/en` cocok dengan `kyoto-u.ac.jp`).
bool situsCocok(String? situs, String domain) {
  if (situs == null) return false;
  final a = _host(situs);
  final b = _host(domain);
  if (a.isEmpty || b.isEmpty) return false;
  return a == b || a.endsWith('.$b') || b.endsWith('.$a');
}

/// "Negeri" atau "Swasta" dari label jenis (P31) berbahasa Inggris.
String? jenisDari(String? labelJenis) {
  final s = (labelJenis ?? '').toLowerCase();
  if (s.contains('private')) return 'Swasta';
  if (s.contains('public') || s.contains('national') || s.contains('state')) return 'Negeri';
  return null;
}

/// "Point(135.78 35.02)" → (lat 35.02, lng 135.78).
(double, double)? parseKoordinat(String? wkt) {
  final m = RegExp(r'Point\(([-\d.]+) ([-\d.]+)\)').firstMatch(wkt ?? '');
  if (m == null) return null;
  return (double.parse(m.group(2)!), double.parse(m.group(1)!));
}

/// URL gambar Commons (P18) dalam ukuran 960 px, lewat https.
String? fotoCommons(String? url) {
  if (url == null || url.toLowerCase().endsWith('.svg')) return null;
  return '${url.replaceFirst('http://', 'https://')}?width=960';
}

List<String> daftar(String? gabungan, {required int maks}) => [
  for (final s in (gabungan ?? '').split('|'))
    if (s.trim().isNotEmpty) s.trim(),
].take(maks).toList();

final _fakultas = RegExp(r'\b(faculty|school|college)\b', caseSensitive: false);

/// Hanya bagian kampus yang memang fakultas atau sekolah (P355/P527 juga memuat lembaga
/// riset, rumah sakit, kampus cabang), tanpa akhiran ", Nama Kampus", maksimal 8.
List<String> daftarFakultas(String? gabungan) {
  final hasil = {
    for (final s in daftar(gabungan, maks: 100))
      if (_fakultas.hasMatch(s)) s.split(',').first.trim(),
  }.toList()..sort();
  return hasil.take(8).toList();
}

final _asosiasi = RegExp(
  r'universit|group|league|alliance|association|\bRU\d+\b|\bU\d+\b|\bGo8\b|\bC9\b',
  caseSensitive: false,
);
final _bukanAsosiasi = RegExp(r'orcid|crossref|datacite|iiif|\binc\b', caseSensitive: false);

/// Keanggotaan (P463) yang bermakna akademik, misalnya "RU11" atau "Russell Group".
/// Keanggotaan layanan seperti ORCID dibuang. Maksimal 3.
List<String> daftarAfiliasi(String? gabungan) => daftar(
  gabungan,
  maks: 100,
).where((s) => _asosiasi.hasMatch(s) && !_bukanAsosiasi.hasMatch(s)).take(3).toList();
