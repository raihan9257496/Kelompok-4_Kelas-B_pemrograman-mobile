import 'package:cloud_firestore/cloud_firestore.dart';

/// Dokumen `users/{uid}/ikuti/{beasiswaId}`. Nama dan deadline disalin dari beasiswa
/// supaya pengingat bisa dijadwalkan ulang tanpa query tambahan.
class Ikuti {
  const Ikuti({required this.beasiswaId, required this.nama, required this.deadline});

  factory Ikuti.fromMap(String id, Map<String, dynamic> d) => Ikuti(
    beasiswaId: id,
    nama: d['nama'] as String,
    deadline: (d['deadline'] as Timestamp).toDate(),
  );

  final String beasiswaId;
  final String nama;
  final DateTime deadline;

  Map<String, dynamic> toMap() => {
    'beasiswaId': beasiswaId,
    'nama': nama,
    'deadline': Timestamp.fromDate(deadline),
  };
}
