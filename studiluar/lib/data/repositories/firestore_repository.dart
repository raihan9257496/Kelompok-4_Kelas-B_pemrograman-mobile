import 'package:cloud_firestore/cloud_firestore.dart';

typedef QueryBuilder<T> = Query<T> Function(CollectionReference<T> col);

/// Repository generic untuk satu koleksi Firestore dengan konversi ke model [T].
/// Dipakai untuk `beasiswa`, `users/{uid}/incaran`, dan `users/{uid}/ikuti`.
class FirestoreRepository<T> {
  FirestoreRepository({
    required FirebaseFirestore db,
    required String path,
    required T Function(String id, Map<String, dynamic> data) fromMap,
    required Map<String, dynamic> Function(T value) toMap,
  }) : _raw = db.collection(path),
       _toMap = toMap,
       collection = db
           .collection(path)
           .withConverter<T>(
             fromFirestore: (snap, _) => fromMap(snap.id, snap.data()!),
             toFirestore: (value, _) => toMap(value),
           );

  final CollectionReference<Map<String, dynamic>> _raw;
  final Map<String, dynamic> Function(T value) _toMap;
  final CollectionReference<T> collection;

  Stream<List<T>> watch([QueryBuilder<T>? query]) {
    final q = query == null ? collection : query(collection);
    return q.snapshots().map((s) => [for (final d in s.docs) d.data()]);
  }

  Stream<T?> watchDoc(String id) => collection.doc(id).snapshots().map((s) => s.data());

  Future<T?> get(String id) async => (await collection.doc(id).get()).data();

  /// [extra] untuk field di luar model, misalnya `FieldValue.serverTimestamp()`.
  Future<void> set(String id, T value, {Map<String, Object?> extra = const {}}) =>
      _raw.doc(id).set({..._toMap(value), ...extra});

  Future<String> add(T value, {Map<String, Object?> extra = const {}}) async =>
      (await _raw.add({..._toMap(value), ...extra})).id;

  Future<void> update(String id, Map<String, Object?> data) => _raw.doc(id).update(data);

  Future<void> delete(String id) => _raw.doc(id).delete();
}
