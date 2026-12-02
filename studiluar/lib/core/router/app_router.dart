import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Listenable;

import '../../features/admin/admin_beasiswa_form_screen.dart';
import '../../features/admin/admin_beasiswa_screen.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/verify_email_screen.dart';
import '../../features/beasiswa/beasiswa_screen.dart';
import '../../features/beasiswa/detail_beasiswa_screen.dart';
import '../../features/incaran/incaran_screen.dart';
import '../../features/kampus/detail_kampus_screen.dart';
import '../../features/negara/beranda_screen.dart';
import '../../features/negara/detail_negara_screen.dart';
import '../../features/negara/negara_list_screen.dart';
import '../../features/negara/pencarian_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/onboarding_status.dart';
import '../../features/onboarding/splash_gate.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/profil/profil_screen.dart';
import '../../features/profil/ubah_akun_screen.dart';
import 'app_shell.dart';
import 'redirect.dart';
import 'routes.dart';

GoRouter createRouter(AuthProvider auth, OnboardingStatus onboarding, SplashGate splash) {
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: Listenable.merge([auth, onboarding, splash]),
    redirect: (context, state) => resolveRedirect(
      auth.state,
      state.matchedLocation,
      onboardingSelesai: onboarding.value,
      splashSelesai: splash.value,
    ),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(path: Routes.verifikasiEmail, builder: (_, _) => const VerifyEmailScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.negara,
                builder: (_, _) => const BerandaScreen(),
                routes: [
                  // Path statis harus sebelum ':kode'.
                  GoRoute(path: 'semua', builder: (_, _) => const NegaraListScreen()),
                  GoRoute(path: 'cari', builder: (_, _) => const PencarianScreen()),
                  GoRoute(
                    path: ':kode',
                    builder: (_, s) => DetailNegaraScreen(kode: s.pathParameters['kode']!),
                    routes: [
                      GoRoute(
                        path: 'kampus/:kampusId',
                        builder: (_, s) => DetailKampusScreen(id: s.pathParameters['kampusId']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.beasiswa,
                builder: (_, s) => BeasiswaScreen(negara: s.uri.queryParameters['negara']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.incaran, builder: (_, _) => const IncaranScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.profil, builder: (_, _) => const ProfilScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/detail-beasiswa/:id',
        builder: (_, s) => DetailBeasiswaScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: Routes.akun, builder: (_, _) => const UbahAkunScreen()),
      // Dilindungi redirect (khusus admin) dan Security Rules.
      GoRoute(
        path: Routes.admin,
        builder: (_, _) => const AdminBeasiswaScreen(),
        routes: [
          GoRoute(path: 'tambah', builder: (_, _) => const AdminBeasiswaFormScreen()),
          GoRoute(
            path: 'edit/:id',
            builder: (_, s) => AdminBeasiswaFormScreen(id: s.pathParameters['id']),
          ),
        ],
      ),
    ],
  );
}
