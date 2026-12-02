import '../models/kurs.dart';
import '../sources/frankfurter_api.dart';

/// Kurs ke Rupiah dengan cache di memori per mata uang per hari.
class KursRepository {
  KursRepository(this._api);

  final FrankfurterApi _api;
  final _cache = <String, (DateTime, Kurs)>{};

  Future<Kurs> keRupiah(String mataUang) async {
    final hit = _cache[mataUang];
    if (hit != null && DateTime.now().difference(hit.$1) < const Duration(hours: 6)) return hit.$2;
    final kurs = await _api.latest(mataUang);
    _cache[mataUang] = (DateTime.now(), kurs);
    return kurs;
  }
}
