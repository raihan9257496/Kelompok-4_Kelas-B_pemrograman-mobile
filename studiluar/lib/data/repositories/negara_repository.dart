import '../local/app_database.dart';
import '../models/negara.dart';
import '../sources/countries_api.dart';

/// Daftar negara dari Countries GraphQL, di-cache di SQLite supaya tetap tampil saat offline.
class NegaraRepository {
  NegaraRepository(this._api, this._db);

  final CountriesApi _api;
  final AppDatabase _db;

  static const _kunciData = 'negara_json';
  static const _kunciWaktu = 'negara_waktu';
  static const _umurCache = Duration(days: 7);

  Future<List<Negara>> getAll({bool paksaSegarkan = false}) async {
    final cache = await _db.getMeta(_kunciData);
    final waktu = DateTime.tryParse(await _db.getMeta(_kunciWaktu) ?? '');
    final segar = waktu != null && DateTime.now().difference(waktu) < _umurCache;

    if (cache != null && segar && !paksaSegarkan) return CountriesApi.parse(cache);

    try {
      final body = await _api.fetchRaw();
      final negara = CountriesApi.parse(body);
      await _db.setMeta(_kunciData, body);
      await _db.setMeta(_kunciWaktu, DateTime.now().toIso8601String());
      return negara;
    } catch (_) {
      // Offline: pakai cache lama kalau ada.
      if (cache != null) return CountriesApi.parse(cache);
      rethrow;
    }
  }
}
