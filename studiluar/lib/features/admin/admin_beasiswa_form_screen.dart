import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/extensions/context_ext.dart';
import '../../core/state/ui_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/pesan_error.dart';
import '../../core/utils/validators.dart';
import '../../data/models/beasiswa.dart';
import '../../data/repositories/beasiswa_repository.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_chip.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/empty_state.dart';
import '../auth/auth_provider.dart';
import '../beasiswa/beasiswa_provider.dart';
import '../negara/jelajah_provider.dart';
import '../negara/widgets/negara_picker_sheet.dart';

/// Form tambah (id null) atau edit beasiswa. Validasi sama dengan Security Rules.
class AdminBeasiswaFormScreen extends StatelessWidget {
  const AdminBeasiswaFormScreen({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context) {
    final judul = id == null ? 'Tambah beasiswa' : 'Edit beasiswa';
    if (id == null) return _Form(judul: judul);

    final p = context.watch<BeasiswaProvider>();
    final b = p.byId(id!);
    return switch (p.semua) {
      UiSuccess() when b != null => _Form(judul: judul, awal: b),
      UiLoading() => Scaffold(
        appBar: AppTopBar(title: judul),
        body: const Center(child: CircularProgressIndicator()),
      ),
      _ => Scaffold(
        appBar: AppTopBar(title: judul),
        body: const EmptyState(
          icon: AppIcons.searchX,
          title: 'Beasiswa tidak ditemukan',
          message: 'Mungkin sudah dihapus.',
        ),
      ),
    };
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.judul, this.awal});

  final String judul;
  final Beasiswa? awal;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  static final _formatTanggal = DateFormat('dd/MM/yyyy', 'id_ID');

  final _formKey = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.awal?.nama);
  late final _cakupan = TextEditingController(text: widget.awal?.cakupan);
  late final _persyaratan = TextEditingController(text: widget.awal?.persyaratan.join('\n'));
  late final _link = TextEditingController(text: widget.awal?.linkResmi ?? 'https://');
  late final _negara = TextEditingController();
  late final _deadline = TextEditingController();

  late String? _kodeNegara = widget.awal?.kodeNegara;
  late String? _namaNegara = widget.awal?.namaNegara;
  late String? _jenjang = widget.awal?.jenjang;
  late DateTime? _tanggal = widget.awal?.deadline;
  bool _menyimpan = false;
  bool _jenjangKosong = false;

  @override
  void initState() {
    super.initState();
    if (_kodeNegara != null) _negara.text = '$_namaNegara ($_kodeNegara)';
    if (_tanggal != null) _deadline.text = _formatTanggal.format(_tanggal!);
  }

  @override
  void dispose() {
    for (final c in [_nama, _cakupan, _persyaratan, _link, _negara, _deadline]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pilihNegara() async {
    final n = await showNegaraPicker(context);
    if (n == null) return;
    setState(() {
      _kodeNegara = n.kode;
      _namaNegara = n.nama;
      _negara.text = '${n.nama} (${n.kode})';
    });
  }

  Future<void> _pilihTanggal() async {
    final hariIni = DateUtils.dateOnly(DateTime.now());
    final awal = _tanggal ?? hariIni.add(const Duration(days: 30));
    final t = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: awal.isBefore(hariIni) ? awal : hariIni,
      lastDate: hariIni.add(const Duration(days: 365 * 5)),
      helpText: 'Pilih deadline',
    );
    if (t == null) return;
    setState(() {
      // Deadline berlaku sampai akhir hari.
      _tanggal = DateTime(t.year, t.month, t.day, 23, 59);
      _deadline.text = _formatTanggal.format(t);
    });
  }

  List<String> get _daftarPersyaratan => [
    for (final s in _persyaratan.text.split('\n'))
      if (s.trim().isNotEmpty) s.trim(),
  ];

  Future<void> _simpan() async {
    setState(() => _jenjangKosong = _jenjang == null);
    if (!_formKey.currentState!.validate() || _jenjang == null) return;
    FocusScope.of(context).unfocus();

    final awal = widget.awal;
    final cakupan = _cakupan.text.trim();
    final b = Beasiswa(
      id: awal?.id ?? '',
      nama: _nama.text.trim(),
      kodeNegara: _kodeNegara!,
      namaNegara: _namaNegara!,
      jenjang: _jenjang!,
      cakupan: cakupan.isEmpty ? null : cakupan,
      deadline: _tanggal!,
      persyaratan: _daftarPersyaratan,
      linkResmi: _link.text.trim(),
      dibuatOleh: awal?.dibuatOleh ?? context.read<AuthProvider>().user!.uid,
    );

    setState(() => _menyimpan = true);
    try {
      final repo = getIt<BeasiswaRepository>();
      awal == null ? await repo.tambah(b) : await repo.ubah(b);
      if (!mounted) return;
      context.showSnack(awal == null ? 'Beasiswa ditambahkan.' : 'Perubahan disimpan.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) context.showSnack(pesanError(e));
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pastikan daftar negara mulai dimuat untuk picker.
    context.read<JelajahProvider>();

    return Scaffold(
      appBar: AppTopBar(title: widget.judul),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 24),
          children: [
            AppTextField(
              label: 'Nama beasiswa',
              hint: 'Contoh: Beasiswa S2 Pemerintah Jepang',
              controller: _nama,
              maxLength: 120,
              validator: Validators.panjang('Nama beasiswa', min: 3, max: 120),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Negara tujuan',
              hint: 'Pilih negara',
              controller: _negara,
              readOnly: true,
              onTap: _pilihNegara,
              suffixIcon: AppIcons.chevronRight,
              validator: (_) => _kodeNegara == null ? 'Negara tujuan wajib dipilih' : null,
            ),
            const SizedBox(height: 16),
            Text('Jenjang', style: AppText.label.copyWith(color: AppColors.inkMuted)),
            const SizedBox(height: 8),
            ChipBar<String>(
              padding: EdgeInsets.zero,
              options: BeasiswaProvider.jenjangTersedia,
              selected: _jenjang ?? '',
              labelOf: (j) => j,
              onSelected: (j) => setState(() {
                _jenjang = j;
                _jenjangKosong = false;
              }),
            ),
            if (_jenjangKosong) ...[
              const SizedBox(height: 6),
              Text(
                'Jenjang wajib dipilih',
                style: AppText.caption.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: 16),
            AppTextField(
              label: 'Cakupan (opsional)',
              hint: 'Contoh: Ditanggung penuh',
              controller: _cakupan,
              maxLength: 60,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Deadline',
              hint: 'Pilih tanggal',
              controller: _deadline,
              readOnly: true,
              onTap: _pilihTanggal,
              suffixIcon: AppIcons.calendar,
              validator: (_) => _tanggal == null ? 'Deadline wajib dipilih' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Persyaratan',
              hint: 'Tulis satu persyaratan per baris',
              controller: _persyaratan,
              minLines: 3,
              maxLines: 8,
              keyboardType: TextInputType.multiline,
              validator: (_) => _daftarPersyaratan.length > 20 ? 'Maksimal 20 persyaratan' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Link resmi',
              hint: 'https://...',
              controller: _link,
              keyboardType: TextInputType.url,
              validator: Validators.linkHttps,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: AppButton.tonal(
                    label: 'Batal',
                    onPressed: _menyimpan ? null : () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(label: 'Simpan', onPressed: _simpan, loading: _menyimpan),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
