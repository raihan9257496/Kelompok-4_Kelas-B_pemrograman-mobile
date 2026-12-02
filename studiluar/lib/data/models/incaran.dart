import 'package:cloud_firestore/cloud_firestore.dart';

/// Status pendaftaran kampus incaran, urut sesuai langkahnya.
enum StatusIncaran {
  riset('Riset', 'Riset'),
  berkas('Siapkan berkas', 'Berkas'),
  daftar('Sudah daftar', 'Daftar'),
  diterima('Diterima', 'Diterima'),
  ditolak('Ditolak', 'Ditolak');

  const StatusIncaran(this.label, this.labelPendek);

  final String label;
  final String labelPendek;

  /// Jumlah segmen bar progres yang terisi (dari 4).
  int get langkah => switch (this) {
    riset => 1,
    berkas => 2,
    daftar => 3,
    diterima => 4,
    ditolak => 3,
  };

  /// Sudah mengirim pendaftaran (termasuk yang sudah ada hasilnya).
  bool get sudahDaftar => this == daftar || this == diterima || this == ditolak;

  static StatusIncaran parse(Object? v) =>
      values.firstWhere((s) => s.name == v, orElse: () => riset);
}

/// Checklist dokumen pendaftaran (fitur bonus). Kunci disimpan di field `dokumen`.
const dokumenIncaran = {
  'transkrip': 'Transkrip nilai',
  'bahasa': 'Sertifikat bahasa',
  'rekomendasi': 'Surat rekomendasi',
  'esai': 'Esai atau rencana studi',
};

/// Dokumen `users/{uid}/incaran/{kampusId}`. Skema di firebase/README.md.
class Incaran {
  const Incaran({
    required this.kampusId,
    required this.nama,
    required this.kodeNegara,
    required this.status,
    this.namaNegara,
    this.situs,
    this.dokumen = const {},
    this.diperbaruiPada,
  });

  factory Incaran.fromMap(String id, Map<String, dynamic> d) => Incaran(
    kampusId: id,
    nama: d['nama'] as String,
    kodeNegara: d['kodeNegara'] as String,
    namaNegara: d['namaNegara'] as String?,
    situs: d['situs'] as String?,
    status: StatusIncaran.parse(d['status']),
    dokumen: Map<String, bool>.from(d['dokumen'] as Map? ?? const {}),
    diperbaruiPada: (d['diperbaruiPada'] as Timestamp?)?.toDate(),
  );

  final String kampusId;
  final String nama;
  final String kodeNegara;
  final String? namaNegara;
  final String? situs;
  final StatusIncaran status;
  final Map<String, bool> dokumen;
  final DateTime? diperbaruiPada;

  int get dokumenSiap => dokumenIncaran.keys.where((k) => dokumen[k] ?? false).length;

  /// Keterangan di bawah bar progres kartu incaran.
  String get keterangan => switch (status) {
    StatusIncaran.riset || StatusIncaran.berkas =>
      dokumenSiap == 0
          ? 'Belum ada dokumen'
          : 'Dokumen $dokumenSiap dari ${dokumenIncaran.length} siap',
    StatusIncaran.daftar => 'Menunggu pengumuman',
    StatusIncaran.diterima => 'Selamat, kamu diterima',
    StatusIncaran.ditolak => 'Belum berhasil kali ini',
  };

  /// Field yang ditulis aplikasi. Timestamp diisi repository.
  Map<String, dynamic> toMap() => {
    'nama': nama,
    'kodeNegara': kodeNegara,
    if (namaNegara != null) 'namaNegara': namaNegara,
    if (situs != null) 'situs': situs,
    'status': status.name,
    'dokumen': dokumen,
  };
}
