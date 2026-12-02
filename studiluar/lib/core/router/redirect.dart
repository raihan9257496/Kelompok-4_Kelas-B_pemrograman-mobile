import '../../features/auth/auth_state.dart';
import 'routes.dart';

/// True kalau pengguna sudah melewati splash, onboarding, dan layar masuk, sehingga
/// layar dari notifikasi boleh dibuka di atasnya.
bool siapBukaDariNotifikasi(String location) => !const {
  Routes.splash,
  Routes.onboarding,
  Routes.login,
  Routes.register,
  Routes.verifikasiEmail,
}.contains(location);

/// Aturan redirect go_router. Dipisah sebagai fungsi murni supaya bisa dites.
///
/// Urutan: splash sampai sesi dicek dan animasi selesai → onboarding (sekali per instalasi)
/// → aturan per status akun.
String? resolveRedirect(
  AuthState state,
  String location, {
  bool onboardingSelesai = true,
  bool splashSelesai = true,
}) {
  if (state is AuthChecking || !splashSelesai) {
    return location == Routes.splash ? null : Routes.splash;
  }
  if (!onboardingSelesai) return location == Routes.onboarding ? null : Routes.onboarding;

  final diLayarAuth = location == Routes.login || location == Routes.register;
  final diLayarPembuka =
      location == Routes.splash ||
      location == Routes.onboarding ||
      location == Routes.verifikasiEmail;
  final keAdmin = location == Routes.admin || location.startsWith('${Routes.admin}/');

  return switch (state) {
    AuthChecking() => null,
    AuthSignedOut() => diLayarAuth ? null : Routes.login,
    AuthUnverified() => location == Routes.verifikasiEmail ? null : Routes.verifikasiEmail,
    // Tamu boleh membuka login/register dari ajakan login.
    AuthGuest() => diLayarPembuka || keAdmin || location == Routes.akun ? Routes.negara : null,
    AuthSignedIn(:final user) =>
      diLayarAuth || diLayarPembuka || (keAdmin && !user.isAdmin) ? Routes.negara : null,
  };
}
