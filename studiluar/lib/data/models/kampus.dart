/// Kampus dari dataset Hipo/university-domains-list.
class Kampus {
  const Kampus({
    required this.id,
    required this.nama,
    required this.kodeNegara,
    required this.negara,
    this.situs,
    this.provinsi,
  });

  /// Dari satu entri JSON dataset. `id` = `domains[0]`, juga ID dokumen incaran.
  factory Kampus.fromDataset(Map<String, dynamic> j) {
    final webPages = j['web_pages'] as List?;
    return Kampus(
      id: (j['domains'] as List).first as String,
      nama: (j['name'] as String).trim(),
      kodeNegara: j['alpha_two_code'] as String,
      negara: j['country'] as String,
      situs: (webPages == null || webPages.isEmpty) ? null : webPages.first as String,
      provinsi: j['state-province'] as String?,
    );
  }

  factory Kampus.fromRow(Map<String, Object?> r) => Kampus(
    id: r['id']! as String,
    nama: r['nama']! as String,
    kodeNegara: r['kode_negara']! as String,
    negara: r['negara']! as String,
    situs: r['situs'] as String?,
    provinsi: r['provinsi'] as String?,
  );

  final String id;
  final String nama;
  final String kodeNegara;

  /// Nama negara bahasa Inggris dari dataset (bisa beda dari Countries GraphQL).
  final String negara;
  final String? situs;
  final String? provinsi;

  /// Domain utama, misalnya "kyoto-u.ac.jp".
  String get domain => id;

  Map<String, Object?> toRow() => {
    'id': id,
    'nama': nama,
    'kode_negara': kodeNegara,
    'negara': negara,
    'situs': situs,
    'provinsi': provinsi,
  };
}
