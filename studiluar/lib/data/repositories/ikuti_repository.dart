import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/beasiswa.dart';
import '../models/ikuti.dart';
import 'firestore_repository.dart';

/// Beasiswa yang diikuti satu pengguna: `users/{uid}/ikuti`.
class IkutiRepository {
  IkutiRepository(FirebaseFirestore db, String uid)
    : _repo = FirestoreRepository<Ikuti>(
        db: db,
        path: 'users/$uid/ikuti',
        fromMap: Ikuti.fromMap,
        toMap: (i) => i.toMap(),
      );

  final FirestoreRepository<Ikuti> _repo;

  Stream<List<Ikuti>> watchSemua() => _repo.watch();

  Future<void> ikuti(Beasiswa b) => _repo.set(
    b.id,
    Ikuti(beasiswaId: b.id, nama: b.nama, deadline: b.deadline),
    extra: {'dibuatPada': FieldValue.serverTimestamp()},
  );

  Future<void> berhenti(String beasiswaId) => _repo.delete(beasiswaId);
}
