import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../prefs/app_prefs.dart';
import 'notifikasi_service.dart';
import 'tujuan_notifikasi.dart';

/// Nama topic FCM untuk satu negara, misalnya `negara_JP`.
String topikNegara(String kode) => 'negara_$kode';

/// Selisih langganan: negara yang perlu di-subscribe dan yang perlu di-unsubscribe.
({Set<String> tambah, Set<String> hapus}) bedaTopik(Set<String> lama, Set<String> baru) =>
    (tambah: baru.difference(lama), hapus: lama.difference(baru));

/// Topic FCM per negara. Broadcast dikirim admin dari Firebase Console (tanpa Cloud Functions).
class FcmService {
  FcmService(this._messaging, this._notifikasi, this._prefs);

  final FirebaseMessaging _messaging;
  final NotifikasiService _notifikasi;
  final AppPrefs _prefs;
  Future<void> _antrian = Future.value();

  /// Saat aplikasi terbuka, Android tidak menampilkan notifikasi FCM sendiri,
  /// jadi pesannya ditampilkan lewat notifikasi lokal. Notifikasi yang diketuk
  /// membuka beasiswa atau negara yang dibawa pesan (lihat [lokasiDariPesan]).
  Future<void> init() async {
    FirebaseMessaging.onMessage.listen((pesan) {
      final n = pesan.notification;
      if (n == null) return;
      unawaited(
        _notifikasi.tampilkanInfo(
          id: (pesan.messageId ?? '${pesan.sentTime}').hashCode & 0x7FFFFFFF,
          judul: n.title,
          isi: n.body,
          lokasi: lokasiDariPesan(pesan.data, pesan.from),
        ),
      );
    });
    // Notifikasi sistem diketuk saat aplikasi di latar belakang.
    FirebaseMessaging.onMessageOpenedApp.listen(_bukaTujuan);
    // Aplikasi dibuka dari keadaan mati lewat notifikasi FCM.
    final awal = await _messaging.getInitialMessage();
    if (awal != null) _bukaTujuan(awal);
  }

  void _bukaTujuan(RemoteMessage pesan) {
    final lokasi = lokasiDariPesan(pesan.data, pesan.from);
    if (lokasi != null) _notifikasi.tujuan.value = lokasi;
  }

  /// Samakan langganan topic dengan negara kampus incaran. Dijalankan berurutan
  /// supaya dua perubahan cepat tidak saling menimpa.
  Future<void> sinkronkanTopik(Set<String> kodeNegara) =>
      _antrian = _antrian.then((_) => _sinkronkan(kodeNegara));

  Future<void> _sinkronkan(Set<String> kodeNegara) async {
    final terdaftar = {..._prefs.topikFcm};
    final beda = bedaTopik(terdaftar, kodeNegara);
    for (final kode in beda.tambah) {
      try {
        await _messaging.subscribeToTopic(topikNegara(kode));
        terdaftar.add(kode);
      } catch (_) {
        // Offline: dicoba lagi saat sinkronisasi berikutnya.
      }
    }
    for (final kode in beda.hapus) {
      try {
        await _messaging.unsubscribeFromTopic(topikNegara(kode));
        terdaftar.remove(kode);
      } catch (_) {}
    }
    await _prefs.setTopikFcm(terdaftar);
  }
}
