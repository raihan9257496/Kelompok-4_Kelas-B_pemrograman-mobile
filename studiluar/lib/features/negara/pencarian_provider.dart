import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

import '../../core/state/ui_state.dart';
import '../../core/utils/pesan_error.dart';
import '../../data/models/kampus.dart';
import '../../data/models/negara.dart';
import '../../data/repositories/kampus_repository.dart';
import 'jelajah_provider.dart';

class HasilCari {
  const HasilCari(this.query, this.negara, this.kampus);

  static const kosong = HasilCari('', [], []);

  final String query;
  final List<Negara> negara;
  final List<Kampus> kampus;

  bool get tidakAda => negara.isEmpty && kampus.isEmpty;
}

/// Pencarian negara + kampus. Ketikan di-debounce 300 ms dengan RxDart, dan
/// `switchMap` membuang hasil query lama yang selesai belakangan.
class PencarianProvider extends ChangeNotifier {
  PencarianProvider(this._jelajah, this._kampusRepo) {
    _sub = _query.stream
        .map((q) => q.trim())
        .debounceTime(const Duration(milliseconds: 300))
        .distinct()
        .switchMap((q) => Stream.fromFuture(_cari(q)))
        .listen((hasil) {
          _hasil = hasil;
          notifyListeners();
        });
  }

  static const minHuruf = 2;

  final JelajahProvider _jelajah;
  final KampusRepository _kampusRepo;
  final _query = BehaviorSubject<String>.seeded('');
  late final StreamSubscription<UiState<HasilCari>> _sub;

  UiState<HasilCari> _hasil = const UiSuccess(HasilCari.kosong);
  UiState<HasilCari> get hasil => _hasil;

  void ubahQuery(String q) => _query.add(q);

  Future<UiState<HasilCari>> _cari(String q) async {
    if (q.length < minHuruf) return UiSuccess(HasilCari(q, const [], const []));
    try {
      final negara = _jelajah.cari(q, ikutBenua: false).take(10).toList();
      final kampus = _jelajah.datasetSiap ? await _kampusRepo.cari(q) : const <Kampus>[];
      return UiSuccess(HasilCari(q, negara, kampus));
    } catch (e) {
      return UiError(pesanError(e));
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    _query.close();
    super.dispose();
  }
}
