import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studiluar/core/di/locator.dart';
import 'package:studiluar/data/repositories/beasiswa_repository.dart';
import 'package:studiluar/features/beasiswa/widgets/beasiswa_negara_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studiluar/data/models/beasiswa.dart';
import 'package:studiluar/features/beasiswa/widgets/beasiswa_card.dart';
import 'package:studiluar/widgets/app_badge.dart';
import 'package:studiluar/widgets/app_chip.dart';
import 'package:studiluar/widgets/deadline_badge.dart';

import 'harness.dart';

/// Pukul 23.59, [hari] hari dari sekarang (negatif = sudah lewat).
DateTime _hariLagi(int hari) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day + hari, 23, 59);
}

AppBadge _badge(WidgetTester t) => t.widget<AppBadge>(find.byType(AppBadge));

Beasiswa _beasiswa(DateTime deadline) => Beasiswa(
  id: 'b1',
  nama: 'Beasiswa MEXT',
  kodeNegara: 'JP',
  namaNegara: 'Jepang',
  jenjang: 'S2',
  cakupan: 'Ditanggung penuh',
  deadline: deadline,
  persyaratan: const [],
  linkResmi: 'https://contoh.org',
  dibuatOleh: 'admin',
);

void main() {
  setUpAll(siapkanLingkunganTes);

  group('DeadlineBadge', () {
    testWidgets('amber kalau sisa waktu 30 hari atau kurang', (t) async {
      await t.pasang(DeadlineBadge(deadline: _hariLagi(10)));
      expect(find.text('10 hari lagi'), findsOneWidget);
      expect(_badge(t).tone, BadgeTone.amber);
    });

    testWidgets('netral kalau lebih dari 30 hari', (t) async {
      await t.pasang(DeadlineBadge(deadline: _hariLagi(45)));
      expect(find.text('45 hari lagi'), findsOneWidget);
      expect(_badge(t).tone, BadgeTone.neutral);
    });

    testWidgets('"Ditutup" netral kalau deadline sudah lewat', (t) async {
      await t.pasang(DeadlineBadge(deadline: _hariLagi(-1)));
      expect(find.text('Ditutup'), findsOneWidget);
      expect(_badge(t).tone, BadgeTone.neutral);
    });

    testWidgets('di atas gradient Rute pakai amber solid', (t) async {
      await t.pasang(DeadlineBadge(deadline: _hariLagi(1), diAtasGradient: true));
      expect(find.text('Besok'), findsOneWidget);
      expect(_badge(t).tone, BadgeTone.amberSolid);
    });

    testWidgets('mode singkat tanpa kata "lagi"', (t) async {
      await t.pasang(DeadlineBadge(deadline: _hariLagi(137), singkat: true));
      expect(find.text('137 hari'), findsOneWidget);
    });
  });

  group('ChipBar', () {
    final negara = ['Semua', 'Afganistan', 'Australia', 'Belanda', 'Inggris', 'Jepang', 'Korea'];

    Widget bar(String terpilih) =>
        ChipBar<String>(options: negara, selected: terpilih, labelOf: (n) => n, onSelected: (_) {});

    double geser(WidgetTester t) =>
        t.widget<SingleChildScrollView>(find.byType(SingleChildScrollView)).controller!.offset;

    testWidgets('chip terpilih di luar layar digeser masuk', (t) async {
      await t.pasang(bar('Semua'));
      await t.pump();
      expect(geser(t), 0);

      // Seperti filter yang dipasang dari notifikasi.
      await t.pasang(bar('Korea'));
      await t.pumpAndSettle();
      expect(geser(t), greaterThan(0));
      final chip = t.getRect(find.widgetWithText(AppChip, 'Korea'));
      expect(chip.right, lessThanOrEqualTo(360));
    });
  });

  group('BeasiswaNegaraCard', () {
    late StreamController<List<Beasiswa>> aliran;

    setUp(() {
      aliran = StreamController<List<Beasiswa>>();
      getIt.registerSingleton<BeasiswaRepository>(_FakeBeasiswaRepo(aliran.stream));
    });
    tearDown(() async {
      await aliran.close();
      await getIt.unregister<BeasiswaRepository>();
    });

    Beasiswa ke(int i) => Beasiswa(
      id: 'b$i',
      nama: 'Beasiswa Jepang $i',
      kodeNegara: 'JP',
      namaNegara: 'Jepang',
      jenjang: 'S2',
      deadline: _hariLagi(10 + i),
      persyaratan: const [],
      linkResmi: 'https://contoh.org',
      dibuatOleh: 'admin',
    );

    Widget kartu() => const SingleChildScrollView(
      child: BeasiswaNegaraCard(kodeNegara: 'JP', namaNegara: 'Jepang'),
    );

    testWidgets('maksimal 3 beasiswa, sisanya lewat "Lihat semua"', (t) async {
      await t.pasang(kartu());
      aliran.add([for (var i = 1; i <= 5; i++) ke(i)]);
      await t.pump();
      expect(find.text('Beasiswa di Jepang'), findsOneWidget);
      expect(find.text('Beasiswa Jepang 3'), findsOneWidget);
      expect(find.text('Beasiswa Jepang 4'), findsNothing);
      expect(find.text('Lihat semua (5)'), findsOneWidget);
    });

    testWidgets('3 beasiswa atau kurang tanpa "Lihat semua"', (t) async {
      await t.pasang(kartu());
      aliran.add([ke(1), ke(2)]);
      await t.pump();
      expect(find.text('Beasiswa Jepang 2'), findsOneWidget);
      expect(find.textContaining('Lihat semua'), findsNothing);
    });

    testWidgets('negara tanpa beasiswa buka menampilkan keadaan kosong', (t) async {
      await t.pasang(kartu());
      aliran.add([]);
      await t.pump();
      expect(find.text('Belum ada beasiswa yang dibuka untuk Jepang.'), findsOneWidget);
    });
  });

  group('BeasiswaCard', () {
    double opacity(WidgetTester t) => t
        .widget<Opacity>(
          find.descendant(of: find.byType(BeasiswaCard), matching: find.byType(Opacity)),
        )
        .opacity;

    testWidgets('beasiswa yang masih buka tampil penuh dengan negara, jenjang, cakupan', (t) async {
      await t.pasang(BeasiswaCard(_beasiswa(_hariLagi(20))));
      expect(find.text('Beasiswa MEXT'), findsOneWidget);
      expect(find.text('Jepang, S2, ditanggung penuh'), findsOneWidget);
      expect(opacity(t), 1);
    });

    testWidgets('beasiswa yang sudah ditutup diredupkan', (t) async {
      await t.pasang(BeasiswaCard(_beasiswa(_hariLagi(-3))));
      expect(find.text('Ditutup'), findsOneWidget);
      expect(opacity(t), 0.6);
    });
  });
}

/// Repository tanpa Firestore: daftar beasiswa per negara dari stream yang diatur tes.
class _FakeBeasiswaRepo implements BeasiswaRepository {
  _FakeBeasiswaRepo(this._aliran);

  final Stream<List<Beasiswa>> _aliran;

  @override
  Stream<List<Beasiswa>> watchByNegara(String kodeNegara) => _aliran;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
