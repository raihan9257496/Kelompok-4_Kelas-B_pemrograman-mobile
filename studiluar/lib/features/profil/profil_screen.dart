import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/string_ext.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/auth_cta.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/list_row.dart';
import '../../widgets/menu_tile.dart';
import '../../widgets/tab_header.dart';
import '../auth/auth_provider.dart';
import 'widgets/notifikasi_menu.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthProvider, AppUser?>((a) => a.user);
    return user == null ? const _ProfilTamu() : _ProfilPengguna(user: user);
  }
}

class _ProfilPengguna extends StatelessWidget {
  const _ProfilPengguna({required this.user});

  final AppUser user;

  Future<void> _konfirmasiKeluar(BuildContext context) async {
    final keluar = await showConfirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: 'Kamu bisa masuk lagi kapan saja.',
      confirmLabel: 'Keluar',
      danger: true,
    );
    if (keluar && context.mounted) await context.read<AuthProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabHeader(
          title: 'Profil',
          child: Row(
            children: [
              InitialsAvatar(initials: user.nama.initials, size: 64, hero: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.nama, style: AppText.h3, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: AppText.caption.copyWith(color: AppColors.inkMuted),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    AppBadge(user.role.label, tone: BadgeTone.primary),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 24),
            children: [
              NotifikasiMenu(
                menuLain: [
                  MenuTile(
                    icon: AppIcons.mail,
                    label: 'Ubah email dan password',
                    onTap: () => context.push(Routes.akun),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (user.isAdmin) ...[
                ListCard(
                  dividerIndent: 64,
                  children: [
                    MenuTile(
                      icon: AppIcons.shield,
                      label: 'Panel admin',
                      onTap: () => context.push(Routes.admin),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              ListCard(
                dividerIndent: 64,
                children: [
                  MenuTile(
                    icon: AppIcons.logout,
                    label: 'Keluar',
                    danger: true,
                    onTap: () => _konfirmasiKeluar(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfilTamu extends StatelessWidget {
  const _ProfilTamu();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabHeader(
          title: 'Profil',
          child: Row(
            children: [
              const InitialsAvatar.icon(icon: AppIcons.user),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tamu', style: AppText.h3),
                    const SizedBox(height: 4),
                    Text(
                      'Masuk untuk menyimpan kampus dan mengikuti beasiswa.',
                      style: AppText.caption.copyWith(color: AppColors.inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 0),
          child: AuthCtaButtons(),
        ),
      ],
    );
  }
}
