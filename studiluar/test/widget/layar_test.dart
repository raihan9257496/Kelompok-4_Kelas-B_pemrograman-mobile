import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studiluar/data/models/app_user.dart';
import 'package:studiluar/features/auth/auth_state.dart';
import 'package:studiluar/features/auth/login_screen.dart';
import 'package:studiluar/features/profil/profil_screen.dart';

import 'harness.dart';

const _pelajar = AppUser(
  uid: 'u1',
  nama: 'Irgi Pratama',
  email: 'irgi@demo.id',
  role: Role.pelajar,
);
const _admin = AppUser(uid: 'u2', nama: 'Admin', email: 'admin@demo.id', role: Role.admin);

void main() {
  setUpAll(siapkanLingkunganTes);

  group('Login', () {
    late FakeAuthProvider auth;

    setUp(() => auth = FakeAuthProvider(const AuthSignedOut()));

    Future<void> isi(WidgetTester t, {required String email, required String password}) async {
      await t.enterText(find.byType(TextFormField).at(0), email);
      await t.enterText(find.byType(TextFormField).at(1), password);
    }

    Future<void> tekanMasuk(WidgetTester t) async {
      await t.tap(find.text('Masuk'));
      await t.pump();
    }

    testWidgets('form kosong menampilkan error dan tidak mencoba login', (t) async {
      await t.pasang(const LoginScreen(), auth: auth);
      await tekanMasuk(t);
      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Password wajib diisi'), findsOneWidget);
      expect(auth.masuk, isEmpty);
    });

    testWidgets('format email salah ditolak sebelum menghubungi Firebase', (t) async {
      await t.pasang(const LoginScreen(), auth: auth);
      await isi(t, email: 'irgi@', password: 'rahasia');
      await tekanMasuk(t);
      expect(find.text('Format email tidak valid'), findsOneWidget);
      expect(auth.masuk, isEmpty);
    });

    testWidgets('form valid meneruskan email dan password ke AuthProvider', (t) async {
      await t.pasang(const LoginScreen(), auth: auth);
      await isi(t, email: 'irgi@demo.id', password: 'rahasia');
      await tekanMasuk(t);
      expect(auth.masuk, [('irgi@demo.id', 'rahasia')]);
    });

    testWidgets('password disembunyikan dan bisa ditampilkan', (t) async {
      await t.pasang(const LoginScreen(), auth: auth);
      EditableText field() => t.widget<EditableText>(find.byType(EditableText).at(1));
      expect(field().obscureText, isTrue);
      await t.tap(find.byTooltip('Tampilkan password'));
      await t.pump();
      expect(field().obscureText, isFalse);
    });
  });

  group('Profil', () {
    testWidgets('tamu melihat ajakan masuk, tanpa menu akun', (t) async {
      await t.pasang(const ProfilScreen(), auth: FakeAuthProvider(const AuthGuest()));
      expect(find.text('Tamu'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Daftar akun'), findsOneWidget);
      expect(find.text('Ubah email dan password'), findsNothing);
      expect(find.text('Keluar'), findsNothing);
    });

    testWidgets('pelajar melihat profil dan menu akun, tanpa panel admin', (t) async {
      await t.pasang(const ProfilScreen(), auth: FakeAuthProvider(const AuthSignedIn(_pelajar)));
      await t.pump();
      expect(find.text('Irgi Pratama'), findsOneWidget);
      expect(find.text('irgi@demo.id'), findsOneWidget);
      expect(find.text('Pelajar'), findsOneWidget);
      expect(find.text('IP'), findsOneWidget);
      expect(find.text('Aktif'), findsOneWidget);
      expect(find.text('Ubah email dan password'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);
      expect(find.text('Panel admin'), findsNothing);
    });

    testWidgets('admin melihat menu panel admin', (t) async {
      await t.pasang(const ProfilScreen(), auth: FakeAuthProvider(const AuthSignedIn(_admin)));
      expect(find.text('Admin'), findsWidgets);
      expect(find.text('Panel admin'), findsOneWidget);
    });
  });
}
