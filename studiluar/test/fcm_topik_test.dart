import 'package:flutter_test/flutter_test.dart';
import 'package:studiluar/core/notifikasi/fcm_service.dart';

void main() {
  test('nama topic sesuai format negara_<KODE>', () {
    expect(topikNegara('JP'), 'negara_JP');
  });

  test('kampus pertama dari negara baru → subscribe', () {
    final b = bedaTopik({'JP'}, {'JP', 'DE'});
    expect(b.tambah, {'DE'});
    expect(b.hapus, isEmpty);
  });

  test('kampus kedua dari negara yang sama → tidak ada perubahan', () {
    final b = bedaTopik({'JP'}, {'JP'});
    expect(b.tambah, isEmpty);
    expect(b.hapus, isEmpty);
  });

  test('kampus terakhir dari negara dihapus → unsubscribe', () {
    final b = bedaTopik({'JP', 'DE'}, {'JP'});
    expect(b.tambah, isEmpty);
    expect(b.hapus, {'DE'});
  });

  test('keluar akun → unsubscribe semua', () {
    expect(bedaTopik({'JP', 'DE'}, {}).hapus, {'JP', 'DE'});
  });
}
