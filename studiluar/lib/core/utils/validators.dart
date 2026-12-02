typedef Validator = String? Function(String? value);

abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static Validator wajib(String label) =>
      (v) => (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  static String? nama(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Nama wajib diisi';
    if (t.length > 80) return 'Nama maksimal 80 karakter';
    return null;
  }

  static String? email(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Email wajib diisi';
    if (!_email.hasMatch(t)) return 'Format email tidak valid';
    return null;
  }

  static String? passwordBaru(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    if (v.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  static Validator samaDengan(String Function() password) =>
      (v) => v != password() ? 'Password tidak sama' : null;

  /// Email valid dan berbeda dari [sekarang] (tanpa beda huruf besar/kecil).
  static Validator emailBaru(String sekarang) => (v) {
    final format = email(v);
    if (format != null) return format;
    return v!.trim().toLowerCase() == sekarang.toLowerCase()
        ? 'Email baru sama dengan email sekarang'
        : null;
  };

  /// Password baru minimal 6 karakter dan berbeda dari password [lama].
  static Validator passwordPengganti(String Function() lama) => (v) {
    final dasar = passwordBaru(v);
    if (dasar != null) return dasar;
    return v == lama() ? 'Password baru harus berbeda dari password sekarang' : null;
  };

  /// Panjang teks wajib [min]–[max] karakter (setelah trim).
  static Validator panjang(String label, {required int min, required int max}) => (v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty && min > 0) return '$label wajib diisi';
    if (t.length < min) return '$label minimal $min karakter';
    if (t.length > max) return '$label maksimal $max karakter';
    return null;
  };

  /// Link wajib https:// (sama dengan Security Rules).
  static String? linkHttps(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Link resmi wajib diisi';
    final uri = Uri.tryParse(t);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Link harus diawali https://';
    }
    return null;
  }
}
