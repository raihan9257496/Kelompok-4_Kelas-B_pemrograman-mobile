abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const verifikasiEmail = '/verifikasi-email';

  static const negara = '/negara';
  static const negaraSemua = '/negara/semua';
  static const cari = '/negara/cari';
  static String detailNegara(String kode) => '/negara/$kode';
  static String detailKampus(String kodeNegara, String kampusId) =>
      '/negara/$kodeNegara/kampus/$kampusId';

  static const beasiswa = '/beasiswa';

  /// Tab Beasiswa dengan filter negara terpilih, misalnya dari notifikasi topic negara.
  static String beasiswaNegara(String kode) => '$beasiswa?negara=$kode';

  /// Di luar shell supaya tombol "Ikuti beasiswa" di bawah tidak tertutup bottom nav.
  static String detailBeasiswa(String id) => '/detail-beasiswa/$id';

  static const incaran = '/incaran';
  static const profil = '/profil';

  /// Ubah email dan password. Khusus akun yang login.
  static const akun = '/akun';

  static const admin = '/admin';
  static const adminTambah = '/admin/tambah';
  static String adminEdit(String id) => '/admin/edit/$id';

  /// Route di luar bottom nav dibuka dengan push supaya tombol kembali ke layar sebelumnya;
  /// route di dalam tab dibuka dengan go supaya tab-nya ikut berpindah.
  static bool diLuarShell(String lokasi) =>
      lokasi.startsWith('/detail-beasiswa/') ||
      lokasi == akun ||
      lokasi == admin ||
      lokasi.startsWith('$admin/');
}
