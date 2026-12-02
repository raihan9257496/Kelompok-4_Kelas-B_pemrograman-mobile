import '../../data/models/app_user.dart';

sealed class AuthState {
  const AuthState();
}

/// Sesi tersimpan sedang dicek (layar splash).
final class AuthChecking extends AuthState {
  const AuthChecking();
}

/// Belum login dan belum memilih mode tamu.
final class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

/// Menjelajah tanpa akun. Simpan dan ikuti diarahkan ke ajakan login.
final class AuthGuest extends AuthState {
  const AuthGuest();
}

/// Sudah login tapi link verifikasi email belum diklik.
final class AuthUnverified extends AuthState {
  const AuthUnverified(this.email);

  final String email;
}

final class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.user);

  final AppUser user;
}
