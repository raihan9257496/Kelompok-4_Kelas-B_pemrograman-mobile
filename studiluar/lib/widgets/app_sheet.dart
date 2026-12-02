import 'package:material_ui/material_ui.dart';

/// Bottom sheet standar aplikasi: dibuka di navigator utama (menutupi bottom nav)
/// dan tidak melewati status bar.
///
/// Tinggi mengikuti isi (bukan batas bawaan 9/16 layar yang memotong sheet berisi
/// tombol bertumpuk). Isi yang lebih tinggi dari layar bisa di-scroll.
Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: builder,
  );
}

/// Pembungkus isi sheet berukuran isi: scroll kalau layar pendek atau font diperbesar.
class AppSheetContent extends StatelessWidget {
  const AppSheetContent({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(padding: padding, child: child),
    );
  }
}
