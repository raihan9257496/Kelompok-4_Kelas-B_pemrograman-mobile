import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/di/locator.dart';
import 'core/notifikasi/notifikasi_service.dart';
import 'core/router/app_router.dart';
import 'core/router/redirect.dart';
import 'core/router/routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/beasiswa/beasiswa_provider.dart';
import 'features/beasiswa/ikuti_provider.dart';
import 'features/incaran/incaran_provider.dart';
import 'features/negara/jelajah_provider.dart';

class StudiLuarApp extends StatefulWidget {
  const StudiLuarApp({super.key});

  @override
  State<StudiLuarApp> createState() => _StudiLuarAppState();
}

class _StudiLuarAppState extends State<StudiLuarApp> {
  late final AuthProvider _auth = AuthProvider(getIt());
  late final GoRouter _router = createRouter(_auth, getIt(), getIt());
  final _tujuanNotifikasi = getIt<NotifikasiService>().tujuan;

  @override
  void initState() {
    super.initState();
    _tujuanNotifikasi.addListener(_bukaTujuanNotifikasi);
    _router.routerDelegate.addListener(_bukaTujuanNotifikasi);
  }

  /// Membuka layar dari notifikasi yang diketuk (pengingat atau FCM). Kalau aplikasi baru
  /// dibuka, tunggu sampai splash, onboarding, dan login selesai.
  void _bukaTujuanNotifikasi() {
    final lokasi = _tujuanNotifikasi.value;
    final posisi = _router.routerDelegate.currentConfiguration;
    if (lokasi == null || posisi.isEmpty || !siapBukaDariNotifikasi(posisi.uri.path)) return;
    _tujuanNotifikasi.value = null;
    // Jangan navigasi di tengah notifikasi router.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Routes.diLuarShell(lokasi)) {
        _router.push(lokasi);
      } else {
        _router.go(lokasi);
      }
    });
  }

  @override
  void dispose() {
    _tujuanNotifikasi.removeListener(_bukaTujuanNotifikasi);
    _router.routerDelegate.removeListener(_bukaTujuanNotifikasi);
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        // Provider di bawah dibuat saat pertama kali dibaca (lazy).
        ChangeNotifierProvider(create: (_) => JelajahProvider(getIt(), getIt())..muat()),
        ChangeNotifierProvider(create: (_) => BeasiswaProvider(getIt())),
        // Tidak lazy: topic FCM dan pengingat lokal disinkronkan begitu pengguna login.
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => IncaranProvider(_auth, getIt(), getIt()),
        ),
        ChangeNotifierProvider(lazy: false, create: (_) => IkutiProvider(_auth, getIt(), getIt())),
      ],
      child: MaterialApp.router(
        title: 'StudiLuar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
        // Ikon status bar gelap di semua layar; splash menimpanya dengan ikon terang.
        builder: (context, child) =>
            AnnotatedRegion<SystemUiOverlayStyle>(value: AppTheme.overlayDark, child: child!),
        locale: const Locale('id'),
        supportedLocales: const [Locale('id'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      ),
    );
  }
}
