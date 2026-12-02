/// Info tambahan kampus dari Wikipedia dan Wikidata. Semua field opsional karena
/// kelengkapan data tiap kampus berbeda.
class InfoKampus {
  const InfoKampus({
    this.foto,
    this.ringkasan,
    this.didirikan,
    this.mahasiswa,
    this.jenis,
    this.afiliasi = const [],
    this.fakultas = const [],
    this.lat,
    this.lng,
    this.artikel,
  });

  final String? foto;
  final String? ringkasan;
  final int? didirikan;
  final int? mahasiswa;

  /// "Negeri" atau "Swasta".
  final String? jenis;

  /// Keanggotaan asosiasi, misalnya "Russell Group".
  final List<String> afiliasi;
  final List<String> fakultas;
  final double? lat;
  final double? lng;

  /// Alamat artikel Wikipedia untuk "Baca selengkapnya".
  final String? artikel;

  bool get kosong =>
      ringkasan == null &&
      didirikan == null &&
      mahasiswa == null &&
      jenis == null &&
      afiliasi.isEmpty &&
      fakultas.isEmpty;
}
