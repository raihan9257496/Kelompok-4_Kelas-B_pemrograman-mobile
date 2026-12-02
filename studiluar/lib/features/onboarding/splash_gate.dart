import 'package:material_ui/material_ui.dart';

/// True setelah animasi splash selesai (sekali per cold start).
/// Router baru meninggalkan splash kalau animasi selesai DAN cek sesi selesai.
class SplashGate extends ValueNotifier<bool> {
  SplashGate() : super(false);

  void selesai() => value = true;
}
