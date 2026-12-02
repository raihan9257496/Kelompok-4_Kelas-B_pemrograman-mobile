import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/context_ext.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/auth_failure.dart';
import '../../widgets/app_button.dart';
import '../../widgets/fill_scroll_view.dart';
import '../../widgets/hero_icon_box.dart';
import '../../widgets/info_banner.dart';
import 'auth_provider.dart';
import 'auth_state.dart';

/// Ditampilkan selama email belum diverifikasi. Status dicek otomatis tiap 5 detik.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _jedaKirimUlang = 60;

  Timer? _poll;
  Timer? _cooldownTimer;
  int _cooldown = _jedaKirimUlang;
  bool _checking = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => _check(silent: true));
    _runCooldown();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _runCooldown() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  Future<void> _check({bool silent = false}) async {
    if (_checking) return;
    _checking = true;
    if (!silent) setState(() {});
    try {
      final verified = await context.read<AuthProvider>().checkVerification();
      if (!verified && !silent && mounted) {
        context.showSnack('Email belum terverifikasi. Buka link di email kamu dulu.');
      }
    } on AuthFailure catch (e) {
      if (!silent && mounted) context.showSnack(e.message);
    } finally {
      _checking = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    try {
      await context.read<AuthProvider>().resendVerification();
      if (!mounted) return;
      context.showSnack('Email verifikasi dikirim ulang.');
      setState(() => _cooldown = _jedaKirimUlang);
      _runCooldown();
    } on AuthFailure catch (e) {
      if (mounted) context.showSnack(e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthProvider>().state;
    final email = state is AuthUnverified ? state.email : '';

    return Scaffold(
      body: SafeArea(
        child: FillScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.form, 32, AppSpacing.form, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HeroIconBox(AppIcons.mailCheck),
              const SizedBox(height: 16),
              Text('Cek email kamu', style: AppText.display),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  style: AppText.body.copyWith(color: AppColors.inkMuted),
                  children: [
                    const TextSpan(text: 'Kami mengirim link verifikasi ke '),
                    TextSpan(text: email, style: AppText.bodyStrong),
                    const TextSpan(text: '. Buka link itu, lalu kembali ke sini.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const InfoBanner(
                icon: AppIcons.mail,
                message: 'Tidak ada di kotak masuk? Cek folder spam atau promosi.',
              ),
              const Spacer(),
              const SizedBox(height: 16),
              AppButton(label: 'Saya sudah verifikasi', onPressed: _check, loading: _checking),
              const SizedBox(height: 12),
              AppButton.tonal(
                label: _cooldown > 0 ? 'Kirim ulang ($_cooldown detik)' : 'Kirim ulang email',
                onPressed: _cooldown > 0 ? null : _resend,
                loading: _sending,
              ),
              const SizedBox(height: 4),
              AppButton.text(
                label: 'Pakai email lain',
                onPressed: () => context.read<AuthProvider>().signOut(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
