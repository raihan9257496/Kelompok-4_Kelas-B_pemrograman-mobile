import 'package:flutter_test/flutter_test.dart';
import 'package:studiluar/core/extensions/string_ext.dart';
import 'package:studiluar/core/router/redirect.dart';
import 'package:studiluar/core/router/routes.dart';
import 'package:studiluar/core/utils/validators.dart';
import 'package:studiluar/data/models/app_user.dart';
import 'package:studiluar/data/repositories/auth_failure.dart';
import 'package:studiluar/features/auth/auth_state.dart';

const _pelajar = AppUser(uid: 'u1', nama: 'Irgi', email: 'irgi@demo.id', role: Role.pelajar);
const _admin = AppUser(uid: 'u2', nama: 'Admin', email: 'admin@demo.id', role: Role.admin);

void main() {
  group('resolveRedirect', () {
    test('cek sesi selalu ke splash', () {
      expect(resolveRedirect(const AuthChecking(), Routes.negara), Routes.splash);
      expect(resolveRedirect(const AuthChecking(), Routes.splash), isNull);
    });

    test('belum login hanya boleh di login dan register', () {
      const s = AuthSignedOut();
      expect(resolveRedirect(s, Routes.splash), Routes.login);
      expect(resolveRedirect(s, Routes.profil), Routes.login);
      expect(resolveRedirect(s, Routes.login), isNull);
      expect(resolveRedirect(s, Routes.register), isNull);
    });

    test('belum verifikasi dikunci di layar verifikasi email', () {
      const s = AuthUnverified('baru@demo.id');
      expect(resolveRedirect(s, Routes.negara), Routes.verifikasiEmail);
      expect(resolveRedirect(s, Routes.login), Routes.verifikasiEmail);
      expect(resolveRedirect(s, Routes.verifikasiEmail), isNull);
    });

    test('tamu bisa menjelajah dan membuka login, tapi bukan admin', () {
      const s = AuthGuest();
      expect(resolveRedirect(s, Routes.negara), isNull);
      expect(resolveRedirect(s, Routes.login), isNull);
      expect(resolveRedirect(s, Routes.splash), Routes.negara);
      expect(resolveRedirect(s, Routes.admin), Routes.negara);
    });

    test('pelajar diarahkan keluar dari layar masuk dan dari admin', () {
      const s = AuthSignedIn(_pelajar);
      expect(resolveRedirect(s, Routes.login), Routes.negara);
      expect(resolveRedirect(s, Routes.verifikasiEmail), Routes.negara);
      expect(resolveRedirect(s, Routes.admin), Routes.negara);
      expect(resolveRedirect(s, '${Routes.admin}/tambah'), Routes.negara);
      expect(resolveRedirect(s, Routes.profil), isNull);
    });

    test('admin boleh membuka panel admin', () {
      const s = AuthSignedIn(_admin);
      expect(resolveRedirect(s, Routes.admin), isNull);
      expect(resolveRedirect(s, '${Routes.admin}/tambah'), isNull);
    });

    test('layar ubah email dan password hanya untuk akun yang login', () {
      expect(resolveRedirect(const AuthGuest(), Routes.akun), Routes.negara);
      expect(resolveRedirect(const AuthSignedOut(), Routes.akun), Routes.login);
      expect(resolveRedirect(const AuthSignedIn(_pelajar), Routes.akun), isNull);
    });

    test('path yang hanya berawalan /admin tidak dianggap route admin', () {
      expect(resolveRedirect(const AuthGuest(), '/administrasi'), isNull);
    });

    test('onboarding belum selesai: semua status diarahkan ke onboarding setelah cek sesi', () {
      String? r(AuthState s, String loc) => resolveRedirect(s, loc, onboardingSelesai: false);
      expect(r(const AuthChecking(), Routes.negara), Routes.splash);
      expect(r(const AuthSignedOut(), Routes.splash), Routes.onboarding);
      expect(r(const AuthSignedIn(_pelajar), Routes.negara), Routes.onboarding);
      expect(r(const AuthSignedOut(), Routes.onboarding), isNull);
    });

    test('splash menunggu animasi selesai walau sesi sudah dicek', () {
      String? r(String loc, {required bool splash}) =>
          resolveRedirect(const AuthSignedIn(_pelajar), loc, splashSelesai: splash);
      expect(r(Routes.splash, splash: false), isNull);
      expect(r(Routes.splash, splash: true), Routes.negara);
    });

    test('onboarding selesai: keluar dari layar onboarding sesuai status akun', () {
      expect(resolveRedirect(const AuthSignedOut(), Routes.onboarding), Routes.login);
      expect(resolveRedirect(const AuthGuest(), Routes.onboarding), Routes.negara);
      expect(resolveRedirect(const AuthSignedIn(_pelajar), Routes.onboarding), Routes.negara);
    });
  });

  group('Role', () {
    test('nilai tak dikenal dianggap pelajar', () {
      expect(Role.parse('admin'), Role.admin);
      expect(Role.parse('pelajar'), Role.pelajar);
      expect(Role.parse('superadmin'), Role.pelajar);
      expect(Role.parse(null), Role.pelajar);
    });
  });

  group('StringX', () {
    test('initials', () {
      expect('Irgi'.initials, 'IR');
      expect('Muhammad Irgi'.initials, 'MI');
      expect('  budi  santoso  putra '.initials, 'BS');
      expect('A'.initials, 'A');
      expect(''.initials, '?');
    });

    test('firstWord', () {
      expect('Muhammad Irgi'.firstWord, 'Muhammad');
      expect(' Irgi '.firstWord, 'Irgi');
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('irgi@'), isNotNull);
      expect(Validators.email(' irgi@demo.id '), isNull);
    });

    test('password baru minimal 6 karakter', () {
      expect(Validators.passwordBaru('12345'), isNotNull);
      expect(Validators.passwordBaru('123456'), isNull);
    });

    test('nama 1 sampai 80 karakter', () {
      expect(Validators.nama('  '), isNotNull);
      expect(Validators.nama('a' * 81), isNotNull);
      expect(Validators.nama('Irgi'), isNull);
    });

    test('konfirmasi password harus sama', () {
      final v = Validators.samaDengan(() => 'rahasia');
      expect(v('rahasia'), isNull);
      expect(v('lain'), isNotNull);
    });

    test('email baru harus valid dan beda dari email sekarang', () {
      final v = Validators.emailBaru('irgi@demo.id');
      expect(v('irgi@'), 'Format email tidak valid');
      expect(v(' IRGI@demo.id '), contains('sama dengan email sekarang'));
      expect(v('irgi.baru@demo.id'), isNull);
    });

    test('password pengganti minimal 6 karakter dan beda dari password lama', () {
      final v = Validators.passwordPengganti(() => 'rahasia');
      expect(v('12345'), contains('minimal 6'));
      expect(v('rahasia'), contains('berbeda'));
      expect(v('rahasia2'), isNull);
    });
  });

  group('AuthFailure', () {
    test('kode Firebase diterjemahkan', () {
      expect(AuthFailure.fromCode('invalid-credential').message, 'Email atau password salah.');
      expect(AuthFailure.fromCode('email-already-in-use').message, contains('sudah terdaftar'));
      expect(AuthFailure.fromCode('kode-aneh').message, 'Terjadi kesalahan. Coba lagi.');
    });
  });
}
