# StudiLuar

Aplikasi Android (Flutter) untuk pelajar Indonesia yang ingin kuliah di luar negeri. Satu aplikasi untuk menjelajah negara dan kampus, memantau beasiswa beserta deadline-nya, dan mencatat progres pendaftaran ke kampus incaran.

Projek akhir mata kuliah Pemrograman Mobile, Kelompok 04 Kelas B.

## Fitur

- **Jelajah negara**: daftar negara per benua (Countries GraphQL), detail negara dengan ibu kota, bahasa, mata uang, kurs ke rupiah, dan beasiswa yang masih buka di negara itu.
- **Kampus**: lebih dari 10.000 kampus dari dataset Hipo. Dataset diunduh sekali, di-parse di isolate, lalu disimpan ke SQLite. Pencarian memakai debounce.
- **Beasiswa**: daftar dan detail beasiswa dengan filter negara dan jenjang (S1/S2/S3). Badge deadline berubah warna saat sisa waktunya 30 hari atau kurang.
- **Ikuti beasiswa**: pengingat lokal H-30, H-7, H-1, dan hari-H pukul 08.00. Izin notifikasi baru diminta saat pertama kali mengikuti beasiswa. Mengetuk pengingat membuka detail beasiswanya.
- **Kampus incaran**: simpan kampus, ubah status (Riset → Siapkan berkas → Sudah daftar → Diterima/Ditolak), dan checklist dokumen.
- **Notifikasi per negara**: aplikasi otomatis subscribe ke topic FCM `negara_<KODE>` untuk setiap negara yang punya kampus incaran. Admin mengirim info dari Firebase Console atau `npm run kirim-info`. Saat diketuk, aplikasi membuka beasiswa yang dimaksud atau daftar beasiswa negara itu.
- **Panel admin**: tambah, edit, dan hapus beasiswa, serta melihat jumlah pengikut.
- **Akun**: register dengan verifikasi email, login, mode tamu, dan peran pelajar/admin.
- **Pembuka**: animasi splash dan onboarding 3 slide yang tampil sekali per instalasi.

## Pemetaan syarat projek akhir

| Syarat | Implementasi |
|---|---|
| Firebase Auth, Firestore, Cloud Messaging | `firebase_auth`, `cloud_firestore`, `firebase_messaging` |
| State management | Provider + ChangeNotifier. RxDart (`debounceTime` + `switchMap`) untuk pencarian |
| Advance Dart | `compute()` untuk parsing dataset kampus, sealed class `AuthState` dan `UiState<T>`, `FirestoreRepository<T>` generik, Stream Firestore, extension method |
| Push notification | Topic FCM per negara + notifikasi lokal terjadwal (`flutter_local_notifications`) |
| API open source | Countries GraphQL, dataset kampus Hipo, Frankfurter (kurs), flagcdn (bendera), Wikipedia (foto ibu kota) |
| Authentication & authorization | Firebase Auth + role di `users/{uid}` + redirect `go_router` + Security Rules |
| Materi tambahan | SQLite (`sqflite`), dependency injection (`get_it`), unit test dan widget test |

## Menjalankan di perangkat lain

### 1. Siapkan alat

| Alat | Versi | Catatan |
|---|---|---|
| Flutter | **3.50.1** | Dikunci lewat [FVM](https://fvm.app) di `.fvmrc` |
| JDK | 17 | Bawaan Android Studio sudah cukup |
| Android SDK | Platform 37 | Lewat Android Studio → SDK Manager. Kalau belum terpasang, Gradle mengunduhnya saat build pertama |
| Perangkat | Android 7.0 ke atas | HP fisik atau emulator **dengan Google Play Services**, karena FCM membutuhkannya |

Pasang FVM sekali saja:

```powershell
dart pub global activate fvm   # atau: choco install fvm (Windows), brew install fvm (macOS)
```

Tanpa FVM juga bisa, asalkan Flutter global versinya 3.50.1. Ganti `fvm flutter` menjadi `flutter` di semua perintah di bawah.

### 2. Clone dan pasang dependensi

```powershell
git clone https://github.com/ksachmad/kelompok-04_Kelas-B_pemrograman_mobile.git studiluar
cd studiluar
fvm install                       # unduh Flutter 3.50.1 sesuai .fvmrc
fvm flutter pub get
fvm flutter doctor --android-licenses
```

Konfigurasi Firebase (`android/app/google-services.json` dan `lib/firebase_options.dart`) sudah ada di repo. Aplikasi langsung terhubung ke project Firebase StudiLuar, jadi **tidak perlu menjalankan `flutterfire configure`**.

### 3. Jalankan

Sambungkan HP dengan USB debugging menyala, atau nyalakan emulator, lalu:

```powershell
fvm flutter devices               # pastikan perangkat terdeteksi
fvm flutter run
```

Untuk emulator yang tersambung lewat adb TCP (misalnya MuMu Player atau LDPlayer):

```powershell
adb connect 127.0.0.1:<port>      # port ada di pengaturan emulator
fvm flutter run -d 127.0.0.1:<port>
```

Pembukaan pertama butuh internet karena aplikasi mengunduh data negara dan dataset kampus (sekitar 2 MB). Setelah itu data kampus dibaca dari SQLite.

### 4. Build APK

```powershell
fvm flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk (±58 MB, semua arsitektur)

fvm flutter build apk --release --split-per-abi
# tiga APK lebih kecil; HP modern biasanya pakai app-arm64-v8a-release.apk
```

Salin APK ke HP lalu pasang, atau pakai `adb install build/app/outputs/flutter-apk/app-release.apk`. APK release masih ditandatangani dengan debug key, jadi cukup untuk demo dan dibagikan, tapi tidak untuk Play Store. Build pertama memakan waktu sekitar 5–8 menit.

## Akun dan peran

| Aksi | Tamu | Pelajar | Admin |
|---|---|---|---|
| Jelajah negara, kampus, beasiswa | ✓ | ✓ | ✓ |
| Simpan kampus incaran, ubah status | | ✓ | ✓ |
| Ikuti beasiswa + pengingat | | ✓ | ✓ |
| Tambah, edit, hapus beasiswa | | | ✓ |

- **Tamu**: tekan "Lanjut sebagai tamu" di layar login.
- **Pelajar**: register dengan email aktif, lalu klik link verifikasi yang dikirim ke email. Akun yang belum terverifikasi tidak bisa menyimpan data.
- **Admin**: register sebagai pelajar dulu, lalu minta pengelola repo mengangkat akun itu dengan `npm run make-admin` (lihat [firebase/README.md](firebase/README.md)). Tidak ada cara menjadi admin dari dalam aplikasi.

Untuk menguji notifikasi tanpa menunggu deadline, buka **Profil → Tes notifikasi (10 detik)**.

## Struktur project

```
lib/
  core/        tema, router (go_router), DI (get_it), notifikasi, extension, util
  data/        model, repository, sumber data (API, Firestore, SQLite)
  features/    satu folder per fitur: auth, onboarding, negara, kampus, beasiswa, incaran, profil, admin
  widgets/     komponen UI yang dipakai ulang
test/          unit test (redirect, model, filter beasiswa, jadwal pengingat, topic FCM)
  widget/      widget test (form login, Profil per peran, badge deadline, kartu beasiswa)
firebase/      Security Rules, index, skrip seed dan make-admin, tes rules
```

Skema Firestore, aturan akses, dan cara deploy rules ada di [firebase/README.md](firebase/README.md).

## Tes

```powershell
fvm flutter analyze
fvm flutter test                  # unit test dan widget test

cd firebase
npm install
npm test                          # tes Security Rules, butuh Java 11+ untuk emulator Firestore
```

## Kendala yang sering muncul

| Gejala | Penyebab dan solusi |
|---|---|
| Build gagal karena `compileSdk` | Pasang Android SDK Platform 37 lewat SDK Manager |
| Gradle kehabisan memori, atau laptop sangat lambat saat build | `android/gradle.properties` memesan heap 8 GB (`-Xmx8G`). Di laptop dengan RAM 8 GB, turunkan ke `-Xmx4G` secara lokal tanpa di-commit |
| Error Kotlin incremental compilation | Jangan hapus `kotlin.incremental=false` di `android/gradle.properties`. Baris ini dibutuhkan saat project dan Pub cache ada di drive yang berbeda |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` di emulator | Kosongkan penyimpanan emulator, atau build untuk satu arsitektur saja: `fvm flutter run --target-platform android-x64` |
| Notifikasi FCM tidak masuk | Pastikan perangkat punya Google Play Services, izin notifikasi sudah diberikan, dan akun punya minimal satu kampus incaran dari negara tujuan broadcast |
| Email verifikasi tidak datang | Cek folder spam, lalu tekan "Kirim ulang email" (ada jeda 60 detik) |

## Tim

Kelompok 04, Kelas B

| Nama | NIM |
|---|---|
| M. Aileen | D121231064 |
| Athaurrahman | D121231040 |
| Andi Raihan Fayad Subhan | D121231040 |
