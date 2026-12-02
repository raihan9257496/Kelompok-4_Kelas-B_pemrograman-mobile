import '../router/routes.dart';
import 'jadwal_pengingat.dart';

const _awalanBuka = 'buka:';

/// Payload notifikasi lokal yang membuka [lokasi] saat diketuk.
String payloadBuka(String lokasi) => '$_awalanBuka$lokasi';

/// Lokasi route yang dibuka saat notifikasi lokal diketuk, atau null kalau tidak ada.
/// Pengingat (`pengingat:<id>`) membuka detail beasiswa; info FCM membawa `buka:<lokasi>`.
String? lokasiDariPayload(String? payload) {
  final beasiswa = beasiswaDariPayload(payload);
  if (beasiswa != null) return Routes.detailBeasiswa(beasiswa);
  if (payload == null || !payload.startsWith(_awalanBuka)) return null;
  final lokasi = payload.substring(_awalanBuka.length);
  return lokasi.startsWith('/') ? lokasi : null;
}

final _kodeNegara = RegExp(r'^[A-Z]{2}$');
final _topikNegara = RegExp(r'^/topics/negara_([A-Z]{2})$');

/// Kode negara dari pengirim pesan topic FCM, misalnya `/topics/negara_JP` → `JP`.
String? kodeDariTopik(String? from) => _topikNegara.firstMatch(from ?? '')?.group(1);

/// Tujuan pesan FCM. Custom data `beasiswaId` (diisi admin di Console atau skrip kirim-info)
/// membuka detail beasiswa; tanpa itu, tab Beasiswa difilter negara dari data `negara`
/// atau dari topic pengirim.
String? lokasiDariPesan(Map<String, dynamic> data, String? from) {
  final id = data['beasiswaId']?.toString().trim() ?? '';
  if (id.isNotEmpty) return Routes.detailBeasiswa(id);
  final kode = data['negara']?.toString().trim().toUpperCase() ?? kodeDariTopik(from);
  if (kode != null && _kodeNegara.hasMatch(kode)) return Routes.beasiswaNegara(kode);
  return null;
}
