import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../data/local/app_database.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/beasiswa_repository.dart';
import '../../data/repositories/kampus_repository.dart';
import '../../data/repositories/kurs_repository.dart';
import '../../data/repositories/negara_repository.dart';
import '../../data/sources/countries_api.dart';
import '../../data/sources/frankfurter_api.dart';
import '../../data/sources/wikipedia_api.dart';
import '../../data/repositories/foto_kota_repository.dart';
import '../../data/repositories/info_kampus_repository.dart';
import '../../data/sources/info_kampus_api.dart';
import '../../data/sources/kampus_dataset.dart';
import '../../features/onboarding/onboarding_status.dart';
import '../../features/onboarding/splash_gate.dart';
import '../notifikasi/fcm_service.dart';
import '../notifikasi/notifikasi_service.dart';
import '../prefs/app_prefs.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  final auth = FirebaseAuth.instance;
  // Email verifikasi dan reset password dikirim dalam Bahasa Indonesia.
  await auth.setLanguageCode('id');

  final notifikasi = NotifikasiService();
  final (prefs, _) = await (AppPrefs.load(), notifikasi.init()).wait;
  final fcm = FcmService(FirebaseMessaging.instance, notifikasi, prefs);
  await fcm.init();

  getIt
    // Layanan perangkat
    ..registerSingleton<AppPrefs>(prefs)
    ..registerSingleton<NotifikasiService>(notifikasi)
    ..registerSingleton<FcmService>(fcm)
    ..registerSingleton<OnboardingStatus>(OnboardingStatus(prefs))
    ..registerSingleton<SplashGate>(SplashGate())
    // Sumber data
    ..registerSingleton<FirebaseAuth>(auth)
    ..registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance)
    ..registerSingleton<http.Client>(http.Client())
    ..registerSingleton<AppDatabase>(AppDatabase())
    ..registerLazySingleton(() => CountriesApi(getIt()))
    ..registerLazySingleton(() => KampusDataset(getIt()))
    ..registerLazySingleton(() => FrankfurterApi(getIt()))
    ..registerLazySingleton(() => WikipediaApi(getIt()))
    ..registerLazySingleton(() => FotoKotaRepository(getIt()))
    ..registerLazySingleton(() => InfoKampusApi(getIt()))
    ..registerLazySingleton(() => InfoKampusRepository(getIt()))
    // Repository
    ..registerLazySingleton(() => AuthRepository(getIt(), getIt()))
    ..registerLazySingleton(() => NegaraRepository(getIt(), getIt()))
    ..registerLazySingleton(() => KampusRepository(getIt(), getIt()))
    ..registerLazySingleton(() => KursRepository(getIt()))
    ..registerLazySingleton(() => BeasiswaRepository(getIt()));
}
