/// Error auth yang sudah diterjemahkan ke pesan untuk pengguna.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  factory AuthFailure.fromCode(String code) => AuthFailure(pesanUntukKode(code));

  final String message;

  static String pesanUntukKode(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'INVALID_LOGIN_CREDENTIALS' => 'Email atau password salah.',
    'invalid-email' => 'Format email tidak valid.',
    'user-disabled' => 'Akun ini dinonaktifkan.',
    'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
    'weak-password' => 'Password terlalu lemah. Gunakan minimal 6 karakter.',
    'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi beberapa menit lagi.',
    'network-request-failed' || 'unavailable' => 'Tidak ada koneksi internet.',
    'requires-recent-login' => 'Demi keamanan, masuk ulang dulu.',
    _ => 'Terjadi kesalahan. Coba lagi.',
  };

  @override
  String toString() => message;
}
