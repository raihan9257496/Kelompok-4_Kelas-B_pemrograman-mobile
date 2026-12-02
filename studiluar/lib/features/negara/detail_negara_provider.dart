import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

import '../../core/state/ui_state.dart';
import '../../core/utils/pesan_error.dart';
import '../../data/models/kampus.dart';
import '../../data/models/kurs.dart';
import '../../data/models/negara.dart';
import '../../data/repositories/foto_kota_repository.dart';
import '../../data/repositories/kampus_repository.dart';
import '../../data/repositories/kurs_repository.dart';

/// State Detail negara: kurs ke Rupiah dan daftar kampus yang bisa dicari.
class DetailNegaraProvider extends ChangeNotifier {
  DetailNegaraProvider(this.negara, this._kampusRepo, this._kursRepo, this._fotoRepo) {
    _sub = _query.stream
        .map((q) => q.trim())
        .debounceTime(const Duration(milliseconds: 300))
        .distinct()
        .switchMap((q) => Stream.fromFuture(_muatKampus(q)))
        .listen((s) {
          _kampus = s;
          notifyListeners();
        });
    muatKurs();
    _muatFoto();
  }

  final Negara negara;
  final KampusRepository _kampusRepo;
  final KursRepository _kursRepo;
  final FotoKotaRepository _fotoRepo;

  /// URL foto ibu kota. Null kalau tidak ada atau gagal: kartu tampil tanpa foto.
  UiState<String?> _foto = const UiLoading();
  UiState<String?> get foto => _foto;

  Future<void> _muatFoto() async {
    try {
      _foto = UiSuccess(await _fotoRepo.ibuKota(negara));
    } catch (_) {
      // Foto hanya hiasan; gagal dimuat tidak perlu pesan error.
      _foto = const UiSuccess(null);
    }
    if (!_dibuang) notifyListeners();
  }

  bool _dibuang = false;
  final _query = BehaviorSubject<String>.seeded('');
  late final StreamSubscription<UiState<List<Kampus>>> _sub;

  UiState<List<Kampus>> _kampus = const UiLoading();
  UiState<List<Kampus>> get kampus => _kampus;

  /// Null = mata uang tidak didukung Frankfurter atau negara tanpa mata uang.
  UiState<Kurs?> _kurs = const UiLoading();
  UiState<Kurs?> get kurs => _kurs;

  String get query => _query.value;

  void cariKampus(String q) => _query.add(q);

  /// Muat ulang daftar kampus dengan query yang sama (tombol "Coba lagi").
  Future<void> muatUlangKampus() async {
    _kampus = const UiLoading();
    notifyListeners();
    _kampus = await _muatKampus(_query.value.trim());
    notifyListeners();
  }

  Future<UiState<List<Kampus>>> _muatKampus(String q) async {
    try {
      await _kampusRepo.pastikanDataset();
      return UiSuccess(await _kampusRepo.byNegara(negara.kode, query: q));
    } catch (e) {
      return UiError(pesanError(e));
    }
  }

  Future<void> muatKurs() async {
    final mataUang = negara.mataUang;
    if (mataUang == null || mataUang == 'IDR') {
      _kurs = const UiSuccess(null);
      notifyListeners();
      return;
    }
    _kurs = const UiLoading();
    notifyListeners();
    try {
      _kurs = UiSuccess(await _kursRepo.keRupiah(mataUang));
    } on KursTidakTersedia {
      _kurs = const UiSuccess(null);
    } catch (e) {
      _kurs = UiError(pesanError(e));
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    _sub.cancel();
    _query.close();
    super.dispose();
  }
}
