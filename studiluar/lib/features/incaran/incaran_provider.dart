import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/notifikasi/fcm_service.dart';
import '../../core/state/ui_state.dart';
import '../../core/utils/pesan_error.dart';
import '../../data/models/incaran.dart';
import '../../data/models/kampus.dart';
import '../../data/repositories/incaran_repository.dart';
import '../auth/auth_provider.dart';

/// Kampus incaran pengguna yang login. Mengikuti perubahan akun di [AuthProvider],
/// dan menyamakan topic FCM `negara_<KODE>` dengan negara kampus incaran.
class IncaranProvider extends ChangeNotifier {
  IncaranProvider(this._auth, this._db, this._fcm) {
    _auth.addListener(_onAuth);
    _onAuth();
  }

  final AuthProvider _auth;
  final FirebaseFirestore _db;
  final FcmService _fcm;
  String? _uid;
  IncaranRepository? _repo;
  StreamSubscription<List<Incaran>>? _sub;

  UiState<List<Incaran>> _state = const UiSuccess([]);
  StatusIncaran? _filter;

  UiState<List<Incaran>> get state => _state;
  List<Incaran> get semua => _state.dataOrNull ?? const [];
  StatusIncaran? get filter => _filter;

  List<Incaran> get terfilter =>
      _filter == null ? semua : [...semua.where((i) => i.status == _filter)];

  int get jumlahSudahDaftar => semua.where((i) => i.status.sudahDaftar).length;

  int jumlahStatus(StatusIncaran s) => semua.where((i) => i.status == s).length;

  Incaran? byKampusId(String id) {
    for (final i in semua) {
      if (i.kampusId == id) return i;
    }
    return null;
  }

  void _onAuth() {
    final uid = _auth.user?.uid;
    if (uid == _uid) return;
    final sebelumnya = _uid;
    _uid = uid;
    _sub?.cancel();
    _filter = null;
    if (uid == null) {
      _repo = null;
      _state = const UiSuccess([]);
      notifyListeners();
      // Keluar dari akun: berhenti menerima info negara milik akun itu.
      if (sebelumnya != null) unawaited(_fcm.sinkronkanTopik(const {}));
      return;
    }
    _repo = IncaranRepository(_db, uid);
    _state = const UiLoading();
    notifyListeners();
    _langganan();
  }

  void _langganan() {
    _sub?.cancel();
    _sub = _repo!.watchSemua().listen(
      (list) {
        _state = UiSuccess(list);
        notifyListeners();
        unawaited(_fcm.sinkronkanTopik({for (final i in list) i.kodeNegara}));
      },
      onError: (Object e) {
        _state = UiError(pesanError(e));
        notifyListeners();
      },
    );
  }

  void muatUlang() {
    if (_repo == null) return;
    _state = const UiLoading();
    notifyListeners();
    _langganan();
  }

  void pilihFilter(StatusIncaran? s) {
    _filter = s;
    notifyListeners();
  }

  IncaranRepository get _repoWajib {
    final repo = _repo;
    if (repo == null) throw StateError('Belum login');
    return repo;
  }

  Future<void> simpan(Kampus kampus, {required String namaNegara}) => _repoWajib.simpan(
    Incaran(
      kampusId: kampus.id,
      nama: kampus.nama,
      kodeNegara: kampus.kodeNegara,
      namaNegara: namaNegara,
      situs: kampus.situs,
      status: StatusIncaran.riset,
    ),
  );

  Future<void> ubahStatus(String kampusId, StatusIncaran status) =>
      _repoWajib.ubahStatus(kampusId, status);

  Future<void> setDokumen(String kampusId, String kunci, bool siap) =>
      _repoWajib.setDokumen(kampusId, kunci, siap);

  Future<void> hapus(String kampusId) => _repoWajib.hapus(kampusId);

  @override
  void dispose() {
    _auth.removeListener(_onAuth);
    _sub?.cancel();
    super.dispose();
  }
}
