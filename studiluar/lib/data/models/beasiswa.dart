import 'package:cloud_firestore/cloud_firestore.dart';

/// Dokumen `beasiswa/{id}`. Skema di firebase/README.md.
class Beasiswa {
  const Beasiswa({
    required this.id,
    required this.nama,
    required this.kodeNegara,
    required this.namaNegara,
    required this.jenjang,
    required this.deadline,
    required this.persyaratan,
    required this.linkResmi,
    required this.dibuatOleh,
    this.cakupan,
  });

  factory Beasiswa.fromMap(String id, Map<String, dynamic> d) => Beasiswa(
    id: id,
    nama: d['nama'] as String,
    kodeNegara: d['kodeNegara'] as String,
    namaNegara: d['namaNegara'] as String,
    jenjang: d['jenjang'] as String,
    cakupan: d['cakupan'] as String?,
    deadline: (d['deadline'] as Timestamp).toDate(),
    persyaratan: List<String>.from(d['persyaratan'] as List? ?? const []),
    linkResmi: d['linkResmi'] as String,
    dibuatOleh: d['dibuatOleh'] as String,
  );

  final String id;
  final String nama;
  final String kodeNegara;
  final String namaNegara;

  /// "S1", "S2", atau "S3".
  final String jenjang;
  final String? cakupan;
  final DateTime deadline;
  final List<String> persyaratan;
  final String linkResmi;
  final String dibuatOleh;

  /// Status "ditutup" tidak disimpan; dihitung dari deadline.
  bool get ditutup => deadline.isBefore(DateTime.now());

  /// Field yang ditulis admin. Timestamp dibuat/diperbarui diisi repository.
  Map<String, dynamic> toMap() => {
    'nama': nama,
    'kodeNegara': kodeNegara,
    'namaNegara': namaNegara,
    'jenjang': jenjang,
    if (cakupan != null) 'cakupan': cakupan,
    'deadline': Timestamp.fromDate(deadline),
    'persyaratan': persyaratan,
    'linkResmi': linkResmi,
    'dibuatOleh': dibuatOleh,
  };
}
