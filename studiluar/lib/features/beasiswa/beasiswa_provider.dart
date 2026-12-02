import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

import '../../core/state/ui_state.dart';
import '../../core/utils/pesan_error.dart';
import '../../data/models/beasiswa.dart';
import '../../data/repositories/beasiswa_repository.dart';

/// Yang masih buka dulu (deadline terdekat di atas), lalu yang sudah ditutup (terbaru di atas).
List<Beasiswa> urutkanBeasiswa(Iterable<Beasiswa> list, DateTime sekarang) {
  final buka = [...list.where((b) => !b.deadline.isBefore(sekarang))]
    ..sort((a, b) => a.deadline.compareTo(b.deadline));
  final tutup = [...list.where((b) => b.deadline.isBefore(sekarang))]
    ..sort((a, b) => b.deadline.compareTo(a.deadline));
  return [...buka, ...tutup];
}

/// Cocok dengan filter negara, jenjang, dan kata kunci (nama atau negara).
bool cocokFilter(Beasiswa b, {String? kodeNegara, String? jenjang, String query = ''}) {
  if (kodeNegara != null && b.kodeNegara != kodeNegara) return false;
  if (jenjang != null && b.jenjang != jenjang) return false;
  final q = query.trim().toLowerCase();
  return q.isEmpty || b.nama.toLowerCase().contains(q) || b.namaNegara.toLowerCase().contains(q);
}

/// Semua beasiswa dari Firestore (satu stream untuk tab Beasiswa, detail, dan admin).
class BeasiswaProvider extends ChangeNotifier {
  BeasiswaProvider(this._repo) {
    _langganan();
    _querySub = _query.stream
        .debounceTime(const Duration(milliseconds: 300))
        .distinct()
        .listen(_terapkanQuery);
  }

  void _terapkanQuery(String q) {
    _q = q;
    notifyListeners();
  }

  static const jenjangTersedia = ['S1', 'S2', 'S3'];

  final BeasiswaRepository _repo;
  StreamSubscription<List<Beasiswa>>? _sub;
  late final StreamSubscription<String> _querySub;
  final _query = BehaviorSubject<String>.seeded('');

  UiState<List<Beasiswa>> _semua = const UiLoading();
  String? _negara;
  String? _jenjang;
  String _q = '';

  UiState<List<Beasiswa>> get semua => _semua;
  String? get negara => _negara;
  String? get jenjang => _jenjang;

  List<Beasiswa> get terurut => urutkanBeasiswa(_semua.dataOrNull ?? const [], DateTime.now());

  List<Beasiswa> get terfilter => [
    for (final b in terurut)
      if (cocokFilter(b, kodeNegara: _negara, jenjang: _jenjang, query: _q)) b,
  ];

  /// Negara yang punya beasiswa, untuk chip filter: (kode, nama).
  List<(String, String)> get pilihanNegara {
    final map = <String, String>{
      for (final b in _semua.dataOrNull ?? const <Beasiswa>[]) b.kodeNegara: b.namaNegara,
    };
    return map.entries.map((e) => (e.key, e.value)).toList()..sort((a, b) => a.$2.compareTo(b.$2));
  }

  Beasiswa? byId(String id) {
    for (final b in _semua.dataOrNull ?? const <Beasiswa>[]) {
      if (b.id == id) return b;
    }
    return null;
  }

  void cari(String q) => _query.add(q);

  void pilihNegara(String? kode) {
    _negara = kode;
    notifyListeners();
  }

  /// Dari notifikasi topic negara: tampilkan semua beasiswa negara itu, apa pun jenjangnya.
  void tampilkanNegara(String kode) {
    _negara = kode;
    _jenjang = null;
    notifyListeners();
  }

  void pilihJenjang(String? jenjang) {
    _jenjang = jenjang;
    notifyListeners();
  }

  void muatUlang() {
    _semua = const UiLoading();
    notifyListeners();
    _langganan();
  }

  void _langganan() {
    _sub?.cancel();
    _sub = _repo.watchSemua().listen(
      (list) {
        _semua = UiSuccess(list);
        notifyListeners();
      },
      onError: (Object e) {
        _semua = UiError(pesanError(e));
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    _querySub.cancel();
    _query.close();
    super.dispose();
  }
}
