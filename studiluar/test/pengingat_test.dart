import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:studiluar/core/notifikasi/jadwal_pengingat.dart';
import 'package:studiluar/core/notifikasi/tujuan_notifikasi.dart';
import 'package:studiluar/core/router/redirect.dart';
import 'package:studiluar/core/router/routes.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  final deadline = DateTime(2027, 4, 15, 23, 59);

  test('H-30, H-7, H-1, dan hari-H pukul 08.00', () {
    final jadwal = hitungJadwal(
      beasiswaId: 'jp-s2',
      nama: 'Beasiswa S2 Jepang',
      deadline: deadline,
      sekarang: DateTime(2027, 1, 1),
    );
    expect(jadwal.map((j) => j.waktu), [
      DateTime(2027, 3, 16, 8),
      DateTime(2027, 4, 8, 8),
      DateTime(2027, 4, 14, 8),
      DateTime(2027, 4, 15, 8),
    ]);
    expect(jadwal[2].judul, 'Besok deadline beasiswa');
    expect(jadwal.last.judul, 'Hari terakhir daftar beasiswa');
    expect(jadwal.first.isi, contains('15 Apr 2027'));
  });

  test('pengingat yang waktunya sudah lewat tidak dijadwalkan', () {
    final jadwal = hitungJadwal(
      beasiswaId: 'jp-s2',
      nama: 'X',
      deadline: deadline,
      sekarang: DateTime(2027, 4, 10),
    );
    expect(jadwal.map((j) => j.waktu), [DateTime(2027, 4, 14, 8), DateTime(2027, 4, 15, 8)]);
  });

  test('tidak ada pengingat hari-H kalau deadline sebelum pukul 08.00', () {
    final jadwal = hitungJadwal(
      beasiswaId: 'a',
      nama: 'X',
      deadline: DateTime(2027, 4, 15, 0, 0),
      sekarang: DateTime(2027, 4, 10),
    );
    expect(jadwal.map((j) => j.waktu), [DateTime(2027, 4, 14, 8)]);
  });

  test('deadline yang sudah lewat tidak punya jadwal', () {
    expect(
      hitungJadwal(beasiswaId: 'a', nama: 'X', deadline: deadline, sekarang: DateTime(2027, 5)),
      isEmpty,
    );
  });

  test('ID notifikasi stabil, unik per urutan, dan muat di int32', () {
    final a = [for (var i = 0; i < hariPengingat.length; i++) idPengingat('jp-s2-pemerintah', i)];
    expect(a.toSet(), hasLength(hariPengingat.length));
    expect(idPengingat('jp-s2-pemerintah', 0), a.first);
    expect(a.every((id) => id >= 0 && id < 0x7FFFFFFF), isTrue);
    expect(idPengingat('kr-s1-pemerintah', 0), isNot(a.first));
  });

  test('payload pengingat membawa ID beasiswa untuk dibuka saat diketuk', () {
    expect(beasiswaDariPayload(payloadPengingat('aBc123')), 'aBc123');
    expect(payloadIsPengingat(payloadPengingat('x')), isTrue);
    expect(beasiswaDariPayload(null), isNull);
    expect(beasiswaDariPayload('info:JP'), isNull);
    expect(beasiswaDariPayload('pengingat:'), isNull);
  });

  test('detail dari notifikasi baru dibuka setelah layar pembuka dan masuk', () {
    for (final r in [Routes.splash, Routes.onboarding, Routes.login, Routes.verifikasiEmail]) {
      expect(siapBukaDariNotifikasi(r), isFalse, reason: r);
    }
    expect(siapBukaDariNotifikasi(Routes.negara), isTrue);
    expect(siapBukaDariNotifikasi(Routes.detailBeasiswa('b1')), isTrue);
  });

  group('tujuan notifikasi', () {
    test('pengingat dan info FCM yang diketuk punya lokasi', () {
      expect(lokasiDariPayload(payloadPengingat('b1')), Routes.detailBeasiswa('b1'));
      expect(lokasiDariPayload(payloadBuka('/beasiswa?negara=JP')), '/beasiswa?negara=JP');
      expect(lokasiDariPayload('buka:bukan-path'), isNull);
      expect(lokasiDariPayload(null), isNull);
    });

    test('pesan FCM dengan beasiswaId membuka detail beasiswa', () {
      expect(
        lokasiDariPesan({'beasiswaId': 'jp-s3-riset'}, '/topics/negara_JP'),
        Routes.detailBeasiswa('jp-s3-riset'),
      );
    });

    test('pesan FCM tanpa beasiswaId membuka tab Beasiswa negara dari topic', () {
      expect(kodeDariTopik('/topics/negara_JP'), 'JP');
      expect(lokasiDariPesan({}, '/topics/negara_JP'), Routes.beasiswaNegara('JP'));
      expect(lokasiDariPesan({'negara': 'de'}, null), Routes.beasiswaNegara('DE'));
      expect(
        lokasiDariPesan({'beasiswaId': '  '}, '/topics/negara_KR'),
        Routes.beasiswaNegara('KR'),
      );
    });

    test('pesan tanpa beasiswa maupun negara tidak membuka apa pun', () {
      expect(lokasiDariPesan({}, null), isNull);
      expect(lokasiDariPesan({}, '/topics/promo'), isNull);
      expect(lokasiDariPesan({'negara': 'Jepang'}, null), isNull);
    });

    test('detail beasiswa ditumpuk, layar dalam tab dibuka dengan pindah tab', () {
      expect(Routes.diLuarShell(Routes.detailBeasiswa('b1')), isTrue);
      expect(Routes.diLuarShell(Routes.beasiswaNegara('JP')), isFalse);
      expect(Routes.diLuarShell(Routes.detailNegara('JP')), isFalse);
    });
  });
}
