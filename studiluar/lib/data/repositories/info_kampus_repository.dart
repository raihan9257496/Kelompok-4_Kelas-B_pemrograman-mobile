import '../models/info_kampus.dart';
import '../models/kampus.dart';
import '../sources/info_kampus_api.dart';

/// Info kampus dari Wikipedia/Wikidata, disimpan di memori selama aplikasi hidup.
class InfoKampusRepository {
  InfoKampusRepository(this._api);

  final InfoKampusApi _api;
  final _cache = <String, InfoKampus?>{};

  /// Null kalau kampus tidak punya artikel yang cocok atau datanya kosong.
  Future<InfoKampus?> info(Kampus kampus) async {
    if (_cache.containsKey(kampus.id)) return _cache[kampus.id];
    final info = await _api.cari(nama: kampus.nama, domain: kampus.id);
    return _cache[kampus.id] = (info == null || info.kosong) && info?.foto == null ? null : info;
  }
}
