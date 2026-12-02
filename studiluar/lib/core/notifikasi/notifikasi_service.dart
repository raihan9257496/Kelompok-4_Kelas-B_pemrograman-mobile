import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/ikuti.dart';
import '../theme/app_colors.dart';
import 'jadwal_pengingat.dart';
import 'tujuan_notifikasi.dart';

/// Notifikasi lokal: pengingat deadline terjadwal, tes notifikasi, dan tampilan
/// pesan FCM saat aplikasi terbuka.
class NotifikasiService {
  final _plugin = FlutterLocalNotificationsPlugin();

  /// Lokasi route dari notifikasi yang diketuk (pengingat lokal atau FCM), menunggu dibuka
  /// oleh aplikasi setelah layar pembuka selesai.
  final tujuan = ValueNotifier<String?>(null);

  static const _ikon = 'ic_notifikasi';

  static const _kanalPengingat = AndroidNotificationDetails(
    'pengingat_beasiswa',
    'Pengingat beasiswa',
    channelDescription:
        'Pengingat 30, 7, dan 1 hari sebelum deadline beasiswa yang kamu ikuti, '
        'serta di hari terakhir.',
    importance: Importance.high,
    priority: Priority.high,
    icon: _ikon,
    color: AppColors.primary,
  );

  static const kanalInfo = AndroidNotificationDetails(
    'info_beasiswa',
    'Info beasiswa negara',
    channelDescription: 'Info beasiswa baru untuk negara kampus incaranmu.',
    importance: Importance.high,
    priority: Priority.high,
    icon: _ikon,
    color: AppColors.primary,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings(_ikon)),
      // Aplikasi masih hidup (terbuka atau di latar belakang) saat notifikasi diketuk.
      onDidReceiveNotificationResponse: (r) => _tandaiTujuan(r.payload),
    );
    // Aplikasi dibuka dari keadaan mati lewat notifikasi.
    final peluncuran = await _plugin.getNotificationAppLaunchDetails();
    if (peluncuran?.didNotificationLaunchApp ?? false) {
      _tandaiTujuan(peluncuran!.notificationResponse?.payload);
    }
    // Kanal ini juga dipakai FCM saat aplikasi di latar belakang (lihat AndroidManifest),
    // jadi harus sudah ada sebelum pesan pertama datang.
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        kanalInfo.channelId,
        kanalInfo.channelName,
        description: kanalInfo.channelDescription,
        importance: Importance.high,
      ),
    );
  }

  void _tandaiTujuan(String? payload) {
    final lokasi = lokasiDariPayload(payload);
    if (lokasi != null) tujuan.value = lokasi;
  }

  Future<bool> get diizinkan async => await _android?.areNotificationsEnabled() ?? false;

  /// Memanggil dialog sistem POST_NOTIFICATIONS (Android 13+).
  Future<bool> mintaIzin() async => await _android?.requestNotificationsPermission() ?? false;

  /// Samakan pengingat terjadwal dengan daftar beasiswa yang diikuti:
  /// jadwalkan yang belum ada, batalkan yang sudah tidak diikuti.
  Future<void> sinkronkanPengingat(List<Ikuti> diikuti) async {
    final sekarang = DateTime.now();
    final jadwal = [
      for (final i in diikuti)
        for (final j in hitungJadwal(
          beasiswaId: i.beasiswaId,
          nama: i.nama,
          deadline: i.deadline,
          sekarang: sekarang,
        ))
          (j, i.beasiswaId),
    ];
    final idDiinginkan = {for (final (j, _) in jadwal) j.id};

    final pending = await _plugin.pendingNotificationRequests();
    for (final p in pending) {
      if (payloadIsPengingat(p.payload) && !idDiinginkan.contains(p.id)) {
        await _plugin.cancel(id: p.id);
      }
    }
    for (final (j, beasiswaId) in jadwal) {
      await _plugin.zonedSchedule(
        id: j.id,
        title: j.judul,
        body: j.isi,
        scheduledDate: tz.TZDateTime(
          tz.local,
          j.waktu.year,
          j.waktu.month,
          j.waktu.day,
          j.waktu.hour,
        ),
        notificationDetails: const NotificationDetails(android: _kanalPengingat),
        // Pengingat tidak butuh exact alarm; meleset beberapa menit tidak masalah.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // Dibaca saat notifikasi diketuk untuk membuka detail beasiswa.
        payload: payloadPengingat(beasiswaId),
      );
    }
  }

  /// Tombol "Tes notifikasi (10 detik)" di Profil, untuk demo.
  Future<void> tesNotifikasi() async {
    await Future<void>.delayed(const Duration(seconds: 10));
    await _plugin.show(
      id: 1,
      title: 'Tes notifikasi StudiLuar',
      body: 'Notifikasi berjalan. Pengingat deadline akan muncul seperti ini.',
      notificationDetails: const NotificationDetails(android: _kanalPengingat),
    );
  }

  /// Menampilkan pesan FCM saat aplikasi sedang terbuka. [lokasi] dibuka saat diketuk.
  Future<void> tampilkanInfo({required int id, String? judul, String? isi, String? lokasi}) =>
      _plugin.show(
        id: id,
        title: judul,
        body: isi,
        notificationDetails: const NotificationDetails(android: kanalInfo),
        payload: lokasi == null ? null : payloadBuka(lokasi),
      );
}
