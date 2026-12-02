import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:studiluar/core/di/locator.dart';
import 'package:studiluar/core/notifikasi/notifikasi_service.dart';
import 'package:studiluar/core/theme/app_theme.dart';
import 'package:studiluar/data/models/app_user.dart';
import 'package:studiluar/features/auth/auth_provider.dart';
import 'package:studiluar/features/auth/auth_state.dart';

/// AuthProvider tanpa Firebase: state diatur langsung, panggilan login dicatat.
class FakeAuthProvider extends ChangeNotifier implements AuthProvider {
  FakeAuthProvider(this._state);

  final AuthState _state;
  final masuk = <(String, String)>[];

  @override
  AuthState get state => _state;

  @override
  AppUser? get user => switch (_state) {
    AuthSignedIn(:final user) => user,
    _ => null,
  };

  @override
  bool get isAdmin => user?.isAdmin ?? false;

  @override
  Future<void> signIn(String email, String password) async => masuk.add((email, password));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Izin notifikasi dianggap sudah diberikan; tidak menyentuh plugin.
class FakeNotifikasiService implements NotifikasiService {
  @override
  Future<bool> get diizinkan async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Font diambil dari jaringan di aplikasi; di tes pakai font bawaan. Tanggal pakai locale id_ID.
Future<void> siapkanLingkunganTes() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  Intl.defaultLocale = 'id_ID';
  await initializeDateFormatting('id_ID');
  if (!getIt.isRegistered<NotifikasiService>()) {
    getIt.registerSingleton<NotifikasiService>(FakeNotifikasiService());
  }
}

extension PasangWidget on WidgetTester {
  /// Ukuran layar HP 360×800 dp, tema aplikasi, dan [auth] di atas pohon widget.
  Future<void> pasang(Widget child, {AuthProvider? auth}) async {
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    await pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: auth ?? FakeAuthProvider(const AuthGuest()),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: child),
        ),
      ),
    );
  }
}
