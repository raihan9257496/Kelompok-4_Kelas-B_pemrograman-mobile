import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/incaran.dart';
import 'firestore_repository.dart';

/// Kampus incaran milik satu pengguna: `users/{uid}/incaran`.
class IncaranRepository {
  IncaranRepository(FirebaseFirestore db, String uid)
    : _repo = FirestoreRepository<Incaran>(
        db: db,
        path: 'users/$uid/incaran',
        fromMap: Incaran.fromMap,
        toMap: (i) => i.toMap(),
      );

  final FirestoreRepository<Incaran> _repo;

  static Map<String, Object?> get _diperbarui => {'diperbaruiPada': FieldValue.serverTimestamp()};

  Stream<List<Incaran>> watchSemua() =>
      _repo.watch((c) => c.orderBy('diperbaruiPada', descending: true));

  Future<void> simpan(Incaran incaran) => _repo.set(
    incaran.kampusId,
    incaran,
    extra: {'dibuatPada': FieldValue.serverTimestamp(), ..._diperbarui},
  );

  Future<void> ubahStatus(String kampusId, StatusIncaran status) =>
      _repo.update(kampusId, {'status': status.name, ..._diperbarui});

  Future<void> setDokumen(String kampusId, String kunci, bool siap) =>
      _repo.update(kampusId, {'dokumen.$kunci': siap, ..._diperbarui});

  Future<void> hapus(String kampusId) => _repo.delete(kampusId);
}
