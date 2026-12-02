import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/notifikasi/notifikasi_service.dart';
import '../../data/models/beasiswa.dart';
import '../../data/models/ikuti.dart';
import '../../data/repositories/ikuti_repository.dart';
import '../auth/auth_provider.dart';

/// Beasiswa yang diikuti pengguna. Setiap perubahan daftar langsung menyinkronkan
/// pengingat lokal (juga setelah login di HP baru atau aplikasi dipasang ulang).
class IkutiProvider extends ChangeNotifier {
  IkutiProvider(this._auth, this._db, this._notifikasi) {
    _auth.addListener(_onAuth);
    _onAuth();
  }

  final AuthProvider _auth;
  final FirebaseFirestore _db;
  final NotifikasiService _notifikasi;
  String? _uid;
  IkutiRepository? _repo;
  StreamSubscription<List<Ikuti>>? _sub;
  Set<String> _ids = const {};

  bool isIkuti(String beasiswaId) => _ids.contains(beasiswaId);

  void _onAuth() {
    final uid = _auth.user?.uid;
    if (uid == _uid) return;
    final sebelumnya = _uid;
    _uid = uid;
    _sub?.cancel();
    _ids = const {};
    notifyListeners();
    if (uid == null) {
      _repo = null;
      // Keluar dari akun: hapus pengingat milik akun itu dari HP.
      if (sebelumnya != null) unawaited(_notifikasi.sinkronkanPengingat(const []));
      return;
    }
    _repo = IkutiRepository(_db, uid);
    _sub = _repo!.watchSemua().listen((list) {
      _ids = {for (final i in list) i.beasiswaId};
      notifyListeners();
      unawaited(_notifikasi.sinkronkanPengingat(list));
    }, onError: (Object _) {});
  }

  Future<void> ikuti(Beasiswa b) => _repoWajib.ikuti(b);

  Future<void> berhenti(String beasiswaId) => _repoWajib.berhenti(beasiswaId);

  IkutiRepository get _repoWajib {
    final repo = _repo;
    if (repo == null) throw StateError('Belum login');
    return repo;
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuth);
    _sub?.cancel();
    super.dispose();
  }
}
