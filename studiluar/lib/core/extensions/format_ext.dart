import 'package:intl/intl.dart';

extension TanggalX on DateTime {
  /// "15 Apr 2027"
  String get tanggal => DateFormat('d MMM yyyy', 'id_ID').format(this);

  /// "15 April 2027"
  String get tanggalPanjang => DateFormat('d MMMM yyyy', 'id_ID').format(this);

  /// Selisih hari kalender dari [sekarang] (default hari ini). Negatif = sudah lewat.
  int sisaHari([DateTime? sekarang]) {
    final n = sekarang ?? DateTime.now();
    final hariIni = DateTime(n.year, n.month, n.day);
    final tanggalIni = DateTime(year, month, day);
    return tanggalIni.difference(hariIni).inDays;
  }
}

extension AngkaX on num {
  /// 115.19 → "Rp115,19"
  String get rupiah =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 2).format(this);

  /// 2353 → "2.353"
  String get ribuan => NumberFormat.decimalPattern('id_ID').format(this);
}
