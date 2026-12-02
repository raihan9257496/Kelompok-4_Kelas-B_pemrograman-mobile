import '../models/negara.dart';
import '../sources/wikipedia_api.dart';

/// Foto ibu kota per negara, disimpan di memori selama aplikasi hidup.
/// File gambarnya sendiri di-cache di disk oleh cached_network_image.
class FotoKotaRepository {
  FotoKotaRepository(this._api);

  final WikipediaApi _api;
  final _cache = <String, String?>{};

  /// URL foto ibu kota [negara], atau null kalau tidak ditemukan.
  /// Nama kota yang ambigu (misalnya "Kingston") dicoba lagi dengan nama negaranya.
  Future<String?> ibuKota(Negara negara) async {
    final kota = negara.ibuKota;
    if (kota == null || kota.isEmpty) return null;
    if (_cache.containsKey(negara.kode)) return _cache[negara.kode];
    final url = await _api.foto(kota) ?? await _api.foto('$kota, ${negara.namaInggris}');
    return _cache[negara.kode] = url;
  }
}
