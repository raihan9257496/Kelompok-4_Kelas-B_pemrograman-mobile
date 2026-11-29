import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:air_quality_app/main.dart';
import 'package:air_quality_app/models/air_quality_model.dart';

void main() {
  testWidgets('Welcome screen shows first, Mulai opens HomeScreen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AirQualityApp());
    await tester.pump();

    // Halaman sambutan tampil dulu.
    expect(find.text('Air Quality'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Kota terakhir: Makassar'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Tekan Mulai -> masuk HomeScreen (kolom cari + kota terakhir terisi).
    await tester.tap(find.text('Mulai'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Air Quality App'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Makassar'), findsOneWidget);
  });

  test('AirQuality.fromJson parses WAQI response', () {
    final aq = AirQuality.fromJson({
      'status': 'ok',
      'data': {
        'aqi': 57,
        'dominentpol': 'pm25',
        'city': {'name': 'Makassar, Indonesia'},
        'time': {'s': '2026-11-29 20:00:00'},
        'iaqi': {
          'pm25': {'v': 57},
          't': {'v': 28.5},
        },
      },
    });
    expect(aq.aqi, 57);
    expect(aq.category, 'Sedang');
    expect(aq.stationName, 'Makassar, Indonesia');
    expect(aq.pollutants['t'], 28.5);
  });
}
