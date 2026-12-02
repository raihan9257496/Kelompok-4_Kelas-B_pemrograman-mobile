import 'package:material_ui/material_ui.dart';

import '../../core/extensions/format_ext.dart';
import '../../core/state/ui_state.dart';
import '../../core/utils/pesan_error.dart';
import '../../data/models/negara.dart';
import '../../data/repositories/kampus_repository.dart';
import '../../data/repositories/negara_repository.dart';

/// Data bersama tab Negara: daftar negara, jumlah kampus per negara, dan filter benua.
class JelajahProvider extends ChangeNotifier {
  JelajahProvider(this._negaraRepo, this._kampusRepo);

  final NegaraRepository _negaraRepo;
  final KampusRepository _kampusRepo;

  /// Tujuan studi favorit pelajar Indonesia, tampil paling atas di "Negara populer".
  static const _populer = [
    'JP', 'US', 'GB', 'AU', 'DE', 'NL', 'KR', 'CN', 'MY', 'SG', //
    'CA', 'FR', 'TW', 'NZ', 'IE', 'CH', 'TR', 'SE', 'IT', 'ES',
  ];

  UiState<List<Negara>> _negara = const UiLoading();
  UiState<Map<String, int>> _jumlahKampus = const UiLoading();
  Map<String, Negara> _byKode = const {};
  Benua? _benua;

  UiState<List<Negara>> get negara => _negara;
  UiState<Map<String, int>> get jumlahKampusState => _jumlahKampus;
  bool get datasetSiap => _jumlahKampus is UiSuccess;
  Benua? get benua => _benua;

  Negara? byKode(String kode) => _byKode[kode];

  /// Null selama dataset kampus belum siap.
  int? jumlahKampus(String kode) => switch (_jumlahKampus) {
    UiSuccess(:final data) => data[kode] ?? 0,
    _ => null,
  };

  /// Negara dalam benua terpilih: populer dulu, lalu yang kampusnya paling banyak.
  List<Negara> get terurutPopuler {
    final list = [...?_negara.dataOrNull?.where((n) => _benua?.memuat(n) ?? true)];
    int peringkat(Negara n) {
      final i = _populer.indexOf(n.kode);
      return i == -1 ? _populer.length : i;
    }

    list.sort((a, b) {
      final p = peringkat(a).compareTo(peringkat(b));
      if (p != 0) return p;
      final k = (jumlahKampus(b.kode) ?? 0).compareTo(jumlahKampus(a.kode) ?? 0);
      return k != 0 ? k : a.nama.compareTo(b.nama);
    });
    return list;
  }

  /// Negara dalam benua terpilih yang cocok dengan [query], urut abjad.
  List<Negara> cari(String query, {bool ikutBenua = true}) => [
    ...?_negara.dataOrNull?.where(
      (n) => n.cocok(query) && (!ikutBenua || (_benua?.memuat(n) ?? true)),
    ),
  ];

  String labelJumlahKampus(String kode) {
    final n = jumlahKampus(kode);
    if (n == null) return '';
    return n == 0 ? 'Belum ada data kampus' : '${n.ribuan} kampus';
  }

  Future<void> muat({bool segarkan = false}) =>
      Future.wait([muatNegara(segarkan: segarkan), muatKampus()]);

  Future<void> muatNegara({bool segarkan = false}) async {
    if (_negara is! UiSuccess) {
      _negara = const UiLoading();
      notifyListeners();
    }
    try {
      final list = await _negaraRepo.getAll(paksaSegarkan: segarkan);
      list.sort((a, b) => a.nama.compareTo(b.nama));
      _byKode = {for (final n in list) n.kode: n};
      _negara = UiSuccess(list);
    } catch (e) {
      if (_negara is! UiSuccess) _negara = UiError(pesanError(e));
    }
    notifyListeners();
  }

  Future<void> muatKampus() async {
    if (_jumlahKampus is! UiSuccess) {
      _jumlahKampus = const UiLoading();
      notifyListeners();
    }
    try {
      await _kampusRepo.pastikanDataset();
      _jumlahKampus = UiSuccess(await _kampusRepo.jumlahPerNegara());
    } catch (e) {
      _jumlahKampus = UiError(pesanError(e));
    }
    notifyListeners();
  }

  void pilihBenua(Benua? benua) {
    if (_benua == benua) return;
    _benua = benua;
    notifyListeners();
  }
}
