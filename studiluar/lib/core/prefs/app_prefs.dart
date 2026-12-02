import 'package:shared_preferences/shared_preferences.dart';

/// Flag lokal kecil yang perlu bertahan antar sesi.
class AppPrefs {
  AppPrefs(this._prefs);

  static Future<AppPrefs> load() async => AppPrefs(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _izinNotifDitanya = 'izin_notif_ditanya';

  /// Permission priming hanya ditampilkan sekali, saat pertama menekan "Ikuti beasiswa".
  bool get izinNotifSudahDitanya => _prefs.getBool(_izinNotifDitanya) ?? false;
  Future<void> tandaiIzinNotifDitanya() => _prefs.setBool(_izinNotifDitanya, true);

  static const _onboardingSelesai = 'onboarding_selesai';

  /// Onboarding 3 slide hanya ditampilkan sekali per instalasi.
  bool get onboardingSelesai => _prefs.getBool(_onboardingSelesai) ?? false;
  Future<void> tandaiOnboardingSelesai() => _prefs.setBool(_onboardingSelesai, true);

  static const _topikFcm = 'topik_fcm';

  /// Kode negara yang topic FCM-nya sedang di-subscribe di HP ini.
  Set<String> get topikFcm => {...?_prefs.getStringList(_topikFcm)};
  Future<void> setTopikFcm(Set<String> kode) => _prefs.setStringList(_topikFcm, kode.toList());
}
