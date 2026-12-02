import 'package:material_ui/material_ui.dart';

/// Item daftar yang muncul bertahap: memudar masuk sambil naik 12 dp, dengan jeda
/// 40 ms per [urutan]. Hanya 8 item pertama yang dianimasikan supaya item yang muncul
/// saat menggulir tidak terlambat. Mengikuti pengaturan "kurangi animasi" di HP.
class MunculBertahap extends StatefulWidget {
  const MunculBertahap({super.key, required this.urutan, required this.child});

  final int urutan;
  final Widget child;

  static const _maks = 8;

  @override
  State<MunculBertahap> createState() => _MunculBertahapState();
}

class _MunculBertahapState extends State<MunculBertahap> with SingleTickerProviderStateMixin {
  AnimationController? _c;
  late final Animation<double> _t;
  bool _mulai = false;

  @override
  void initState() {
    super.initState();
    if (widget.urutan >= MunculBertahap._maks) return;
    final jeda = 40 * widget.urutan;
    final total = 280 + jeda;
    final c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    _t = CurvedAnimation(
      parent: c,
      curve: Interval(jeda / total, 1, curve: Curves.easeOutCubic),
    );
    _c = c;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = _c;
    if (c == null || _mulai) return;
    _mulai = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      c.value = 1;
    } else {
      c.forward();
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_c == null) return widget.child;
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(offset: Offset(0, 12 * (1 - _t.value)), child: child),
      ),
    );
  }
}

/// Angka yang naik bertahap ke [nilai] (misalnya progres incaran), lalu bergerak dari
/// nilai lama ke nilai baru saat berubah.
class AngkaBerjalan extends StatelessWidget {
  const AngkaBerjalan(this.nilai, {super.key, required this.builder});

  final int nilai;
  final Widget Function(int nilai) builder;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: nilai.toDouble()),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => builder(v.round()),
    );
  }
}
