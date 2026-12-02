/// Kurs 1 [dari] dalam [ke] menurut Frankfurter.
class Kurs {
  const Kurs({required this.dari, required this.ke, required this.nilai, required this.tanggal});

  final String dari;
  final String ke;
  final double nilai;
  final DateTime tanggal;
}

/// Mata uang tidak didukung Frankfurter (respons 404).
class KursTidakTersedia implements Exception {
  const KursTidakTersedia(this.mataUang);

  final String mataUang;
}
