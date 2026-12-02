import 'package:flutter_test/flutter_test.dart';
import 'package:studiluar/core/utils/validators.dart';
import 'package:studiluar/data/models/beasiswa.dart';
import 'package:studiluar/data/models/incaran.dart';
import 'package:studiluar/features/beasiswa/beasiswa_provider.dart';
import 'package:studiluar/widgets/app_badge.dart';
import 'package:studiluar/widgets/status_badge.dart';

Beasiswa _b(String id, DateTime deadline, {String negara = 'JP', String jenjang = 'S2'}) =>
    Beasiswa(
      id: id,
      nama: 'Beasiswa $id',
      kodeNegara: negara,
      namaNegara: negara == 'JP' ? 'Jepang' : 'Jerman',
      jenjang: jenjang,
      deadline: deadline,
      persyaratan: const [],
      linkResmi: 'https://example.org',
      dibuatOleh: 'admin',
    );

void main() {
  group('urutkanBeasiswa', () {
    test('yang masih buka dulu (terdekat di atas), lalu yang ditutup (terbaru di atas)', () {
      final now = DateTime(2026, 11, 30);
      final hasil = urutkanBeasiswa([
        _b('tutup-lama', DateTime(2026, 10, 1)),
        _b('buka-jauh', DateTime(2027, 4, 15)),
        _b('tutup-baru', DateTime(2026, 11, 20)),
        _b('buka-dekat', DateTime(2026, 12, 10)),
      ], now);
      expect(hasil.map((b) => b.id), ['buka-dekat', 'buka-jauh', 'tutup-baru', 'tutup-lama']);
    });
  });

  group('cocokFilter', () {
    final jp = _b('a', DateTime(2027), negara: 'JP', jenjang: 'S2');

    test('filter negara dan jenjang', () {
      expect(cocokFilter(jp, kodeNegara: 'JP', jenjang: 'S2'), isTrue);
      expect(cocokFilter(jp, kodeNegara: 'DE'), isFalse);
      expect(cocokFilter(jp, jenjang: 'S1'), isFalse);
    });

    test('kata kunci mencari di nama dan nama negara', () {
      expect(cocokFilter(jp, query: 'jepang'), isTrue);
      expect(cocokFilter(jp, query: 'beasiswa a'), isTrue);
      expect(cocokFilter(jp, query: 'korea'), isFalse);
    });
  });

  group('Incaran', () {
    test('status tak dikenal dianggap riset', () {
      expect(StatusIncaran.parse('daftar'), StatusIncaran.daftar);
      expect(StatusIncaran.parse('lulus'), StatusIncaran.riset);
    });

    test('keterangan mengikuti status dan dokumen', () {
      Incaran i(StatusIncaran s, [Map<String, bool> d = const {}]) =>
          Incaran(kampusId: 'x', nama: 'X', kodeNegara: 'JP', status: s, dokumen: d);

      expect(i(StatusIncaran.riset).keterangan, 'Belum ada dokumen');
      expect(
        i(StatusIncaran.berkas, {'transkrip': true, 'bahasa': true, 'esai': false}).keterangan,
        'Dokumen 2 dari 4 siap',
      );
      expect(i(StatusIncaran.daftar).keterangan, 'Menunggu pengumuman');
    });

    test('sudah daftar termasuk diterima dan ditolak', () {
      expect(StatusIncaran.riset.sudahDaftar, isFalse);
      expect(StatusIncaran.berkas.sudahDaftar, isFalse);
      expect(StatusIncaran.daftar.sudahDaftar, isTrue);
      expect(StatusIncaran.diterima.sudahDaftar, isTrue);
      expect(StatusIncaran.ditolak.sudahDaftar, isTrue);
    });

    test('warna status sesuai aturan desain, tidak pernah amber', () {
      expect(StatusBadge.tone(StatusIncaran.riset), BadgeTone.neutral);
      expect(StatusBadge.tone(StatusIncaran.berkas), BadgeTone.primary);
      expect(StatusBadge.tone(StatusIncaran.daftar), BadgeTone.success);
      expect(StatusBadge.tone(StatusIncaran.diterima), BadgeTone.success);
      expect(StatusBadge.tone(StatusIncaran.ditolak), BadgeTone.neutral);
      for (final s in StatusIncaran.values) {
        expect(StatusBadge.tone(s), isNot(anyOf(BadgeTone.amber, BadgeTone.amberSolid)));
      }
    });
  });

  group('Validator form admin', () {
    test('link wajib https', () {
      expect(Validators.linkHttps('https://example.org'), isNull);
      expect(Validators.linkHttps('http://example.org'), isNotNull);
      expect(Validators.linkHttps('https://'), isNotNull);
      expect(Validators.linkHttps(''), isNotNull);
    });

    test('panjang nama beasiswa 3–120', () {
      final v = Validators.panjang('Nama', min: 3, max: 120);
      expect(v('ab'), isNotNull);
      expect(v('abc'), isNull);
      expect(v('a' * 121), isNotNull);
    });
  });
}
