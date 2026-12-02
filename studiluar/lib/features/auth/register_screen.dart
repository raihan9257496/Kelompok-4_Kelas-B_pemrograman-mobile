import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/context_ext.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../data/repositories/auth_failure.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/info_banner.dart';
import 'auth_provider.dart';
import 'widgets/auth_switch_link.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      // Setelah akun dibuat, router otomatis pindah ke layar verifikasi email.
      await context.read<AuthProvider>().register(
        nama: _nama.text,
        email: _email.text,
        password: _password.text,
      );
      TextInput.finishAutofillContext();
    } on AuthFailure catch (e) {
      if (mounted) context.showSnack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Daftar akun'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.form, 16, AppSpacing.form, 24),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Nama lengkap',
                    hint: 'Masukkan nama lengkap',
                    controller: _nama,
                    validator: Validators.nama,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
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
                    hint: 'Minimal 6 karakter',
                    controller: _password,
                    validator: Validators.passwordBaru,
                    password: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Konfirmasi password',
                    hint: 'Ulangi password',
                    controller: _konfirmasi,
                    validator: Validators.samaDengan(() => _password.text),
                    password: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 16),
                  const InfoBanner(
                    icon: AppIcons.shield,
                    message: 'Akun baru otomatis terdaftar sebagai Pelajar.',
                  ),
                  const SizedBox(height: 16),
                  AppButton(label: 'Daftar', onPressed: _submit, loading: _loading),
                  const SizedBox(height: 16),
                  AuthSwitchLink(question: 'Sudah punya akun?', action: 'Masuk', onTap: _toLogin),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
