import 'package:material_ui/material_ui.dart';

import '../../core/state/ui_state.dart';
import '../../core/utils/pesan_error.dart';
import '../../data/models/info_kampus.dart';
import '../../data/models/kampus.dart';
import '../../data/repositories/info_kampus_repository.dart';
import '../../data/repositories/kampus_repository.dart';

class DetailKampusProvider extends ChangeNotifier {
  DetailKampusProvider(this.id, this._repo, this._infoRepo) {
    muat();
  }

  final String id;
  final KampusRepository _repo;
  final InfoKampusRepository _infoRepo;
  bool _dibuang = false;

  /// Sukses dengan null = kampus tidak ada di dataset.
  UiState<Kampus?> _kampus = const UiLoading();
  UiState<Kampus?> get kampus => _kampus;

  /// Foto, ringkasan, dan fakta dari Wikipedia/Wikidata. Sukses dengan null = tidak ada
  /// data yang cocok; bagian ini disembunyikan, tanpa pesan error (hanya pelengkap).
  UiState<InfoKampus?> _info = const UiLoading();
  UiState<InfoKampus?> get info => _info;

  Future<void> muat() async {
    _kampus = const UiLoading();
    notifyListeners();
    try {
      await _repo.pastikanDataset();
      _kampus = UiSuccess(await _repo.byId(id));
    } catch (e) {
      _kampus = UiError(pesanError(e));
    }
    notifyListeners();
    final k = _kampus.dataOrNull;
    if (k != null) await _muatInfo(k);
  }

  Future<void> _muatInfo(Kampus k) async {
    try {
      _info = UiSuccess(await _infoRepo.info(k));
    } catch (_) {
      _info = const UiSuccess(null);
    }
    if (!_dibuang) notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }
}
