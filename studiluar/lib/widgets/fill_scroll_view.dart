import 'package:material_ui/material_ui.dart';

/// Konten yang bisa di-scroll (saat keyboard muncul) tapi minimal setinggi layar,
/// supaya `Spacer()` di dalam [child] bisa mendorong tombol ke bawah.
class FillScrollView extends StatelessWidget {
  const FillScrollView({super.key, required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - padding.vertical),
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }
}
