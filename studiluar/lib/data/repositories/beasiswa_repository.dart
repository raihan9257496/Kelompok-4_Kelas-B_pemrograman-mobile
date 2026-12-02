import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/beasiswa.dart';
import 'firestore_repository.dart';

class BeasiswaRepository {
  BeasiswaRepository(this._db)
    : _repo = FirestoreRepository<Beasiswa>(
        db: _db,
        path: 'beasiswa',
        fromMap: Beasiswa.fromMap,
        toMap: (b) => b.toMap(),
      );

  final FirebaseFirestore _db;
  final FirestoreRepository<Beasiswa> _repo;

  /// Semua beasiswa (koleksi kecil, dikurasi admin). Filter dilakukan di aplikasi.
  Stream<List<Beasiswa>> watchSemua() => _repo.watch((c) => c.orderBy('deadline'));

  /// Beasiswa yang masih buka dengan deadline paling dekat (kartu hero Beranda).
  Stream<Beasiswa?> watchDeadlineTerdekat() => _repo
      .watch(
        (c) => c
            .where('deadline', isGreaterThanOrEqualTo: Timestamp.now())
            .orderBy('deadline')
            .limit(1),
      )
      .map((list) => list.isEmpty ? null : list.first);

  /// Beasiswa yang masih buka untuk satu negara (index kodeNegara + deadline).
  Stream<List<Beasiswa>> watchByNegara(String kodeNegara) => _repo.watch(
    (c) => c
        .where('kodeNegara', isEqualTo: kodeNegara)
        .where('deadline', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('deadline'),
  );

  Stream<Beasiswa?> watchById(String id) => _repo.watchDoc(id);

  // ---- Khusus admin (dijaga Security Rules) ----

  Future<String> tambah(Beasiswa b) => _repo.add(
    b,
    extra: {
      'dibuatPada': FieldValue.serverTimestamp(),
      'diperbaruiPada': FieldValue.serverTimestamp(),
    },
  );

  /// `dibuatOleh` dan `dibuatPada` tidak berubah. Cakupan kosong dihapus dari dokumen.
  Future<void> ubah(Beasiswa b) => _repo.update(b.id, {
    ...b.toMap(),
    'cakupan': b.cakupan ?? FieldValue.delete(),
    'diperbaruiPada': FieldValue.serverTimestamp(),
  });

  Future<void> hapus(String id) => _repo.delete(id);

  /// Jumlah pelajar yang mengikuti (collection group `ikuti`, hanya boleh untuk admin).
  Future<int> jumlahPengikut(String id) async {
    final snap = await _db
        .collectionGroup('ikuti')
        .where('beasiswaId', isEqualTo: id)
        .count()
        .get();
    return snap.count ?? 0;
  }
}
