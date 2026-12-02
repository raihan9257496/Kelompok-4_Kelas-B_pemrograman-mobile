import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/context_ext.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../data/repositories/auth_failure.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/info_banner.dart';
import '../auth/auth_provider.dart';

/// Ganti email (lewat link konfirmasi ke email baru) dan ganti password.
/// Keduanya meminta password sekarang untuk reautentikasi.
class UbahAkunScreen extends StatelessWidget {
  const UbahAkunScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Email dan password'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 24),
          children: const [_GantiEmail(), SizedBox(height: 16), _GantiPassword()],
        ),
      ),
    );
  }
}

class _GantiEmail extends StatefulWidget {
  const _GantiEmail();

  @override
  State<_GantiEmail> createState() => _GantiEmailState();
}

class _GantiEmailState extends State<_GantiEmail> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _terkirimKe;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      final emailBaru = _email.text.trim();
      await context.read<AuthProvider>().gantiEmail(
        passwordSekarang: _password.text,
        emailBaru: emailBaru,
      );
      _formKey.currentState?.reset();
      _email.clear();
      _password.clear();
      if (mounted) setState(() => _terkirimKe = emailBaru);
    } on AuthFailure catch (e) {
      if (mounted) context.showSnack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final emailSekarang = context.select<AuthProvider, String>((a) => a.user?.email ?? '');
    return _KartuForm(
      formKey: _formKey,
      judul: 'Ganti email',
      keterangan: 'Email sekarang: $emailSekarang',
      tombol: 'Kirim link konfirmasi',
      loading: _loading,
      onSubmit: _kirim,
      children: [
        if (_terkirimKe != null) ...[
          InfoBanner(
            icon: AppIcons.mail,
            message:
                'Link konfirmasi dikirim ke $_terkirimKe. Klik link itu, lalu masuk lagi '
                'dengan email baru.',
          ),
          const SizedBox(height: 16),
        ],
        AppTextField(
          label: 'Email baru',
          hint: 'nama@email.com',
          controller: _email,
          validator: Validators.emailBaru(emailSekarang),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Password sekarang',
          hint: 'Untuk memastikan ini kamu',
          controller: _password,
          validator: Validators.wajib('Password'),
          password: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _kirim(),
        ),
      ],
    );
  }
}

class _GantiPassword extends StatefulWidget {
  const _GantiPassword();

  @override
  State<_GantiPassword> createState() => _GantiPasswordState();
}

class _GantiPasswordState extends State<_GantiPassword> {
  final _formKey = GlobalKey<FormState>();
  final _sekarang = TextEditingController();
  final _baru = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _sekarang.dispose();
    _baru.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().gantiPassword(
        passwordSekarang: _sekarang.text,
        passwordBaru: _baru.text,
      );
      TextInput.finishAutofillContext();
      _formKey.currentState?.reset();
      for (final c in [_sekarang, _baru, _konfirmasi]) {
        c.clear();
      }
      if (mounted) context.showSnack('Password berhasil diubah.');
    } on AuthFailure catch (e) {
      if (mounted) context.showSnack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _KartuForm(
      formKey: _formKey,
      judul: 'Ganti password',
      keterangan: 'Kamu tetap masuk di HP ini setelah password diubah.',
      tombol: 'Simpan password',
      loading: _loading,
      onSubmit: _simpan,
      children: [
        AppTextField(
          label: 'Password sekarang',
          controller: _sekarang,
          validator: Validators.wajib('Password sekarang'),
          password: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.password],
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Password baru',
          hint: 'Minimal 6 karakter',
          controller: _baru,
          validator: Validators.passwordPengganti(() => _sekarang.text),
          password: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Konfirmasi password baru',
          hint: 'Ulangi password baru',
          controller: _konfirmasi,
          validator: Validators.samaDengan(() => _baru.text),
          password: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _simpan(),
        ),
      ],
    );
  }
}

/// Kartu berisi judul, keterangan, field, dan satu tombol kirim.
class _KartuForm extends StatelessWidget {
  const _KartuForm({
    required this.formKey,
    required this.judul,
    required this.keterangan,
    required this.tombol,
    required this.loading,
    required this.onSubmit,
    required this.children,
  });

  final GlobalKey<FormState> formKey;
  final String judul;
  final String keterangan;
  final String tombol;
  final bool loading;
  final VoidCallback onSubmit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AutofillGroup(
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title: judul),
              const SizedBox(height: 4),
              Text(keterangan, style: AppText.caption.copyWith(color: AppColors.inkMuted)),
              const SizedBox(height: 16),
              ...children,
              const SizedBox(height: 20),
              AppButton(label: tombol, onPressed: onSubmit, loading: loading),
            ],
          ),
        ),
      ),
    );
  }
}
