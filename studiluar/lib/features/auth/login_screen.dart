import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/context_ext.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../data/repositories/auth_failure.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/fill_scroll_view.dart';
import '../../widgets/hero_icon_box.dart';
import 'auth_provider.dart';
import 'widgets/auth_switch_link.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().signIn(_email.text, _password.text);
      TextInput.finishAutofillContext();
    } on AuthFailure catch (e) {
      if (mounted) context.showSnack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _asGuest() {
    context.read<AuthProvider>().continueAsGuest();
    context.go(Routes.negara);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayDark,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.fajar),
          child: SafeArea(
            child: FillScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.form, 32, AppSpacing.form, 24),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo: satu-satunya elemen bergradient Rute di layar ini.
                      const HeroIconBox(AppIcons.cap),
                      const SizedBox(height: 16),
                      Text('Masuk ke StudiLuar', style: AppText.display),
                      const SizedBox(height: 6),
                      Text(
                        'Simpan kampus incaran dan dapatkan pengingat deadline beasiswa.',
                        style: AppText.body.copyWith(color: AppColors.inkMuted),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Email',
                        hint: 'nama@email.com',
                        controller: _email,
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Password',
                        hint: 'Password kamu',
                        controller: _password,
                        validator: Validators.wajib('Password'),
                        password: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 16),
                      AppButton(label: 'Masuk', onPressed: _submit, loading: _loading),
                      const SizedBox(height: 16),
                      AuthSwitchLink(
                        question: 'Belum punya akun?',
                        action: 'Daftar',
                        onTap: () => context.push(Routes.register),
                      ),
                      const Spacer(),
                      const SizedBox(height: 16),
                      AppButton.tonal(label: 'Lanjut sebagai tamu', onPressed: _asGuest),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: Text(
                          'Tamu bisa menjelajah negara, kampus, dan beasiswa tanpa login.',
                          style: AppText.caption.copyWith(color: AppColors.inkMuted),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
