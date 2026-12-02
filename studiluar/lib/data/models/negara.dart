import '../sources/nama_indonesia.dart';

/// Kelompok chip "Jelajah per benua". Amerika menggabungkan Amerika Utara dan Selatan.
enum Benua {
  asia('Asia', {'AS'}),
  eropa('Eropa', {'EU'}),
  amerika('Amerika', {'NA', 'SA'}),
  afrika('Afrika', {'AF'}),
  oseania('Oseania', {'OC'});

  const Benua(this.label, this.kode);

  final String label;
  final Set<String> kode;

  bool memuat(Negara n) => kode.contains(n.kodeBenua);
}

const _namaBenua = {
  'AF': 'Afrika',
  'AN': 'Antarktika',
  'AS': 'Asia',
  'EU': 'Eropa',
  'NA': 'Amerika Utara',
  'OC': 'Oseania',
  'SA': 'Amerika Selatan',
};

/// Negara dari Countries GraphQL, dengan nama dalam Bahasa Indonesia.
class Negara {
  const Negara({
    required this.kode,
    required this.nama,
    required this.namaInggris,
    required this.namaAsli,
    required this.ibuKota,
    required this.mataUang,
    required this.kodeBenua,
    required this.kodeBahasa,
  });

  factory Negara.fromApi(Map<String, dynamic> j) {
    final kode = j['code'] as String;
    final currency = (j['currency'] as String?)?.split(',').first.trim();
    return Negara(
      kode: kode,
      nama: namaNegaraId[kode] ?? j['name'] as String,
      namaInggris: j['name'] as String,
      namaAsli: (j['native'] as String?) ?? '',
      ibuKota: j['capital'] as String?,
      mataUang: (currency == null || currency.isEmpty) ? null : currency,
      kodeBenua: (j['continent'] as Map<String, dynamic>)['code'] as String,
      kodeBahasa: [
        for (final l in (j['languages'] as List)) (l as Map<String, dynamic>)['code'] as String,
      ],
    );
  }

  /// ISO 3166-1 alpha-2, sama dengan `alpha_two_code` di dataset kampus.
  final String kode;
  final String nama;
  final String namaInggris;
  final String namaAsli;
  final String? ibuKota;

  /// Kode mata uang pertama, misalnya "USD" dari "USD,USN,USS".
  final String? mataUang;
  final String kodeBenua;
  final List<String> kodeBahasa;

  String get benua => _namaBenua[kodeBenua] ?? kodeBenua;

  List<String> get bahasa => [for (final k in kodeBahasa) namaBahasaId[k] ?? k];

  /// Cocok dengan nama Indonesia, Inggris, nama asli, atau kode.
  bool cocok(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nama.toLowerCase().contains(q) ||
        namaInggris.toLowerCase().contains(q) ||
        namaAsli.toLowerCase().contains(q) ||
        kode.toLowerCase() == q;
  }
}
