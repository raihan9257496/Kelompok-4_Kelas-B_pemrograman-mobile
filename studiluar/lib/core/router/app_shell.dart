import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/app_bottom_nav.dart';
import '../theme/app_icons.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _items = [
    AppNavItem(icon: AppIcons.globe, label: 'Negara'),
    AppNavItem(icon: AppIcons.cap, label: 'Beasiswa'),
    AppNavItem(icon: AppIcons.bookmark, label: 'Incaran'),
    AppNavItem(icon: AppIcons.user, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppBottomNav(
        items: _items,
        currentIndex: shell.currentIndex,
        // Ketuk tab aktif lagi: kembali ke halaman awal tab itu.
        onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
