import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/di/locator.dart';
import '../../../core/extensions/context_ext.dart';
import '../../../core/notifikasi/notifikasi_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../widgets/app_badge.dart';
import '../../../widgets/list_row.dart';
import '../../../widgets/menu_tile.dart';

/// Kartu menu Profil: status izin pengingat, tombol tes notifikasi, lalu [menuLain].
/// Status dicek ulang setiap aplikasi kembali dari latar belakang (misalnya dari Pengaturan).
class NotifikasiMenu extends StatefulWidget {
  const NotifikasiMenu({super.key, this.menuLain = const []});

  /// Menu tambahan di kartu yang sama (seperti di Figma: "Ubah email dan password").
  final List<Widget> menuLain;

  @override
  State<NotifikasiMenu> createState() => _NotifikasiMenuState();
}

class _NotifikasiMenuState extends State<NotifikasiMenu> with WidgetsBindingObserver {
  final _notifikasi = getIt<NotifikasiService>();
  bool? _aktif;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cek();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _cek();
  }

  Future<void> _cek() async {
    final aktif = await _notifikasi.diizinkan;
    if (mounted) setState(() => _aktif = aktif);
  }

  /// True kalau izin sudah ada atau baru saja diberikan.
  Future<bool> _pastikanIzin() async {
    if (await _notifikasi.diizinkan) return true;
    final ok = await _notifikasi.mintaIzin();
    await _cek();
    if (!ok && mounted) {
      context.showSnack('Izin ditolak. Aktifkan notifikasi StudiLuar di Pengaturan HP.');
    }
    return ok;
  }

  Future<void> _tes() async {
    if (!await _pastikanIzin()) return;
    if (mounted) context.showSnack('Notifikasi tes muncul dalam 10 detik. Coba tutup aplikasinya.');
    unawaited(_notifikasi.tesNotifikasi());
  }

  @override
  Widget build(BuildContext context) {
    return ListCard(
      dividerIndent: 64,
      children: [
        MenuTile(
          icon: AppIcons.bell,
          label: 'Pengingat beasiswa',
          onTap: _aktif == false ? _pastikanIzin : null,
          trailing: switch (_aktif) {
            null => const SizedBox.shrink(),
            true => const AppBadge('Aktif', tone: BadgeTone.success),
            false => const AppBadge('Nonaktif'),
          },
        ),
        MenuTile(icon: AppIcons.check, label: 'Tes notifikasi (10 detik)', onTap: _tes),
        ...widget.menuLain,
      ],
    );
  }
}
