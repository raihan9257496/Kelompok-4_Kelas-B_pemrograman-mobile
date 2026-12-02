# StudiLuar

Aplikasi Android (Flutter) untuk pelajar Indonesia yang ingin kuliah di luar negeri: jelajah negara dan kampus, info beasiswa dengan pengingat deadline, dan tracker pendaftaran ke kampus incaran. Projek akhir mata kuliah Pemrograman Mobile.

## Syarat wajib projek akhir (semua harus terpenuhi)

1. Integrasi Firebase: Auth, Firestore, Cloud Messaging
2. State management: Provider + ChangeNotifier (materi minggu 9). RxDart untuk debounce pencarian (minggu 10)
3. Advance Dart: `compute()`/isolate untuk parsing dataset besar, sealed class untuk state UI, repository generic, Stream Firestore, extension method
4. Push notification: topic FCM per negara + notifikasi lokal terjadwal
5. API open source: Countries GraphQL API
6. Authentication & authorization: Firebase Auth + role di Firestore + redirect go_router + Security Rules

Materi lain yang sebaiknya ikut terpakai: SQLite (sqflite, minggu 6), dependency injection (get_it, minggu 5), testing (minggu 11).

## Lingkungan dan perintah

- Flutter **3.50.1 dikunci lewat FVM** (`.fvmrc`). Selalu pakai `fvm flutter ...` dan `fvm dart ...`, jangan `flutter` global.
- Target **Android saja** (`--platforms android`). Package/applicationId: `id.studiluar`.
- Flutter memakai JDK 17 (diset lewat `flutter config --jdk-dir`). Emulator Firestore di folder `firebase/` butuh JDK 21, diset per sesi terminal lewat `$env:JAVA_HOME`.
- `android/gradle.properties` berisi `kotlin.incremental=false`. **Jangan dihapus**: project ada di drive D sedangkan Pub cache di drive C, dan incremental compilation Kotlin gagal di kondisi itu.
- OS developer: Windows, PowerShell.

```powershell
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter run                     # HP lewat USB debugging
fvm flutter build apk --debug
```

## Struktur repo

```
lib/
  core/        tema, router, DI (get_it), konstanta, extension
  data/        model, repository, sumber data (API, Firestore, SQLite)
  features/    satu folder per fitur: auth, onboarding, negara, kampus, beasiswa, incaran, profil, admin
  widgets/     komponen UI yang dipakai ulang
firebase/      Firestore rules, indexes, skrip seed, tes rules (Node). Baca firebase/README.md untuk skema data.
```

Folder `firebase/` punya `firebase.json` sendiri. File `firebase.json` di root dibuat oleh `flutterfire configure`; jangan digabung.

## Sumber data (sudah dicek, 29 Nov 2026)

| Data | Sumber | Catatan |
|---|---|---|
| Negara | Countries GraphQL: `POST https://countries.trevorblades.com/graphql` | Tanpa key. Field: `code, name, native, capital, currency, emoji, continent { name }, languages { name }`. Cukup `http.post` dengan body `{"query": "..."}` |
| Kampus | `https://raw.githubusercontent.com/Hipo/university-domains-list/master/world_universities_and_domains.json` | JSON 2,25 MB, 10.273 kampus. Unduh sekali, parse dengan `compute()`, simpan ke SQLite, query per `alpha_two_code` |
| Kurs (bonus) | `https://api.frankfurter.dev/v1/latest?from=JPY&to=IDR` | Domain lama `api.frankfurter.app` redirect ke sini |
| Beasiswa | Firestore koleksi `beasiswa` | Diisi admin. Skema di `firebase/README.md` |
| Bendera | `https://flagcdn.com/w160/{kode}.png` | Tanpa key. Dipakai di `KodeBox`, cadangan kode negara |
| Logo kampus | `https://www.google.com/s2/favicons?domain={domain}&sz=128` | 404 kalau tidak ada, lalu kembali ke inisial |
| Foto ibu kota | Wikipedia REST `en.wikipedia.org/api/rest_v1/page/summary/{kota}` | Tanpa key, foto CC: tampilkan "Foto: Wikipedia". Header Detail negara |
| Info kampus | Wikipedia (`generator=search`) + Wikidata SPARQL (P856 situs, P571 didirikan, P2196 mahasiswa, P31 jenis, P463 anggota, P355/P527 fakultas, P625 koordinat, P18 foto) | Hanya dipakai kalau situs resmi di Wikidata cocok dengan domain kampus. Tidak cocok = bagian disembunyikan |

Semua gambar lewat `cached_network_image` dan selalu punya cadangan (kode, inisial, atau tanpa foto) kalau offline.

**Jangan pakai:** REST Countries (v1–v4 sudah dimatikan, v5 wajib API key) dan API hosted Hipolabs `universities.hipolabs.com` (tidak bisa diakses).

Hubungkan negara dan kampus lewat **kode ISO 2 huruf** (`code` = `alpha_two_code`), bukan nama negara (nama di kedua sumber berbeda, misalnya "Korea, Republic of").

ID dokumen kampus incaran = `domains[0]` dari dataset (misalnya `kyoto-u.ac.jp`).

## Peran dan hak akses

| Aksi | Tamu | Pelajar | Admin |
|---|---|---|---|
| Jelajah negara, kampus, beasiswa | ✓ | ✓ | ✓ |
| Simpan kampus incaran, ubah status | ✗ | ✓ milik sendiri | ✓ milik sendiri |
| Ikuti beasiswa + pengingat | ✗ | ✓ | ✓ |
| Tambah, edit, hapus beasiswa | ✗ | ✗ | ✓ |

- Register selalu membuat `users/{uid}` dengan `role: 'pelajar'` dan `dibuatPada: FieldValue.serverTimestamp()`. Rules menolak role lain.
- Admin pertama diangkat lewat `npm run make-admin -- email` di folder `firebase/`.
- Tamu yang menekan Simpan/Ikuti diarahkan ke bottom sheet ajakan login.
- Route `/admin/...` dilindungi redirect go_router, dan juga oleh Security Rules.

**Verifikasi email (wajib)**
- Register: `createUserWithEmailAndPassword` → buat `users/{uid}` → `sendEmailVerification()` → layar "Cek email kamu".
- Redirect go_router: sudah login tapi `emailVerified == false` → `/verifikasi-email`. Layar ini punya tombol "Saya sudah verifikasi" (`user.reload()` lalu `getIdToken(true)` supaya token membawa `email_verified: true`), "Kirim ulang email" (dengan jeda), dan "Keluar".
- Rules menolak semua penulisan dari akun yang belum terverifikasi, kecuali membuat profil saat register. Admin juga harus terverifikasi.
- Template email verifikasi diset ke Bahasa Indonesia di Firebase Console → Authentication → Templates.

**Ubah email dan password (menu di Profil)**
- Ganti email: reautentikasi dengan password → `verifyBeforeUpdateEmail(emailBaru)`. Email Auth baru berubah setelah link di email baru diklik, lalu sesi lama dicabut dan pengguna login ulang.
- Setiap login, AuthProvider membandingkan `users/{uid}.email` dengan email Auth dan menyamakannya kalau beda. Rules hanya mengizinkan email profil yang sama dengan email Auth.
- Ganti password: reautentikasi → `updatePassword()`.

## Notifikasi

- **Pengingat lokal** (`flutter_local_notifications` + `timezone`): saat pelajar mengikuti beasiswa, jadwalkan notifikasi H-30, H-7, H-1, dan hari-H pukul 08.00 (hari-H dilewati kalau deadline sebelum 08.00). Batalkan saat berhenti mengikuti. Tidak perlu exact alarm. Mengetuk pengingat membuka detail beasiswa.
- **Permission priming:** jangan minta izin notifikasi saat aplikasi pertama dibuka. Minta saat pertama kali menekan "Ikuti beasiswa": tampilkan bottom sheet penjelasan dulu, panggil dialog sistem (`POST_NOTIFICATIONS`) hanya kalau pengguna menekan "Izinkan notifikasi".
- **FCM topic** `negara_<KODE>` (misalnya `negara_JP`): subscribe saat menyimpan kampus pertama dari negara itu, unsubscribe saat kampus terakhir dari negara itu dihapus. Broadcast dikirim dari Firebase Console atau `npm run kirim-info` di `firebase/` (tidak pakai Cloud Functions). Diketuk → detail beasiswa kalau ada custom data `beasiswaId`, selain itu tab Beasiswa difilter negara dari topic.
- Tombol "Tes notifikasi (10 detik)" di Profil untuk demo.

## Desain (hi-fi)

Figma: https://www.figma.com/design/2wUAdTHa9Haz9dNZk5Fvc4 (halaman Hi-Fi). Gaya: minimalis modern. Dibaca lewat Figma MCP (`.mcp.json`). Frame "Beranda · Negara" adalah layar utama tab Negara.

**Keputusan untuk hal yang tidak ada di Figma**
- Status incaran `diterima` = success, `ditolak` = badge netral (bukan merah). Urutan: Riset → Siapkan berkas → Sudah daftar → Diterima.
- Daftar beasiswa: tambah filter jenjang (S1/S2/S3) memakai chip yang sama, di samping filter negara.
- Form admin: tambah field opsional "Cakupan" (misalnya "Ditanggung penuh").
- Chip benua "Amerika" menggabungkan North America dan South America dari Countries GraphQL.
- Tamu: Beranda tanpa sapaan nama, Profil berisi ajakan login/daftar.
- Layar verifikasi email, serta keadaan loading/kosong/error, dibuat dari token dan komponen yang sama.
- Gambar: bendera di kotak negara (`KodeBox`), logo kampus dengan cadangan inisial, foto ibu kota 16:9 di atas kartu Detail negara dengan lapisan gelap netral (bukan gradient Rute).
- Motion (`lib/widgets/motion.dart`): 8 item pertama daftar muncul bertahap (fade + naik 12 dp, jeda 40 ms), bendera Hero dari baris negara ke Detail negara, angka progres Incaran naik bertahap. Semua menghormati `MediaQuery.disableAnimations`.

**Warna**

| Token | Hex | Peran |
|---|---|---|
| canvas | `#F6F7FB` | Latar layar |
| surface | `#FFFFFF` | Kartu, input, bottom nav |
| line | `#E4E7F0` | Garis, border input |
| ink | `#171B33` | Teks utama, chip terpilih |
| inkMuted | `#646B85` | Teks sekunder, placeholder |
| primary | `#2E4BD6` | Tombol utama, aksen |
| periwinkle | `#6476FF` | Ujung gradient Rute |
| primaryTint | `#E8EDFF` | Tombol tonal, badge primer, indikator nav aktif |
| lavender | `#F4EEFF` | Bagian gradient Fajar |
| amber | `#F5A524` | Badge waktu di atas gradient |
| amberTint | `#FFF1D6` | Badge deadline mendesak |
| amberInk | `#8A5A00` | Teks di atas amberTint |
| success / successTint | `#1E9E6A` / `#E2F5EC` | Status berhasil |
| danger / dangerTint | `#D64545` / `#FCE8E8` | Hapus, keluar |
| neutralTint | `#EEF0F5` | Badge netral |

**Gradient**
- Fajar (vertikal, latar header tab): `#E3E9FF` → `#F1ECFF` (50%) → `#F6F7FB`
- Rute (horizontal): `#2E4BD6` → `#6476FF`

**Aturan warna (wajib diikuti)**
- Proporsi kira-kira 60% netral, 30% biru, 10% amber.
- Gradient Rute hanya untuk **satu elemen hero per layar** (kartu deadline di Beranda, kartu progres di Incaran, logo Login, avatar Profil, Splash).
- Amber hanya untuk **waktu**, dan badge amber hanya untuk deadline ≤ 30 hari. Deadline > 30 hari pakai badge netral. Beasiswa yang sudah ditutup: badge netral "Ditutup" + kartu diredupkan (opacity 0,6).
- Status incaran: Riset = netral, Siapkan berkas = primaryTint, Sudah daftar = success. Jangan pakai amber.
- Merah hanya untuk aksi merusak (hapus, keluar).
- Jangan pernah membuat gradient biru ke amber.

**Tipografi:** Plus Jakarta Sans lewat `google_fonts`.

| Style | Ukuran | Berat |
|---|---|---|
| Display | 28 | Bold, letter spacing -2% |
| H1 | 24 | Bold |
| H2 | 20 | SemiBold |
| H3 | 17 | SemiBold |
| Body | 15 | Regular, line height 1.5 |
| Body Strong | 15 | SemiBold |
| Caption | 13 | Regular |
| Label | 12 | SemiBold |

**Bentuk dan jarak:** padding halaman 20, kartu radius 20 tanpa border di atas canvas, tombol tinggi 52 radius 14, input tinggi 52 radius 14 border `line`, chip tinggi 36 radius 18 (terpilih = isi `ink` teks putih), bottom nav tinggi 76 dengan indikator pil 56×32 di tab aktif. Ikon bergaya garis (stroke 1,75), misalnya `lucide_icons_flutter`.

## Animasi splash "Rute"

Total ±1,2 detik, sekali per cold start. Frame pertama harus identik dengan splash sistem Android 12 (`flutter_native_splash`: latar `#2E4BD6`, logo topi wisuda putih).
- 0–350 ms: logo naik 60 dp, kurva `Cubic(0.05, 0.7, 0.1, 1)`
- 150–300 ms: titik asal muncul di kiri bawah
- 250–700 ms: garis rute tergambar (`PathMetric.extractPath`) dan titik berjalan di atasnya (`getTangentForOffset`)
- 700–920 ms: logo berdenyut 1,00 → 1,06 → 1,00
- 680–960 ms: nama + tagline fade in sambil naik 12 dp
- Pindah layar menunggu cek sesi selesai, bukan timer tetap. Kalau > 1,5 detik, tampilkan progress linear tipis.
- Hormati `MediaQuery.disableAnimations`: langsung tampilkan frame akhir.

## Urutan build (milestone)

1. Fondasi: tema, go_router + bottom nav 4 tab (Negara, Beasiswa, Incaran, Profil), login, register, mode tamu, logout, AuthProvider + role
2. Data negara & kampus: Countries GraphQL, unduh dataset → isolate → SQLite, layar Beranda, Detail negara (+ kurs), Detail kampus
3. Beasiswa & incaran: daftar/detail beasiswa dengan filter negara dan jenjang, panel admin CRUD, simpan incaran + ubah status
4. Notifikasi & pembuka: ikuti beasiswa + permission priming + jadwal pengingat, topic FCM, tes notifikasi, onboarding 3 slide (sekali, `shared_preferences`), animasi splash

## Konvensi

- Semua teks UI dalam **Bahasa Indonesia**, sentence case, singkat. Contoh: "Simpan ke incaran", "Ikuti beasiswa", "11 hari lagi".
- Setiap layar punya keadaan loading (skeleton), kosong, dan error.
- Format tanggal Indonesia (`intl`, locale `id_ID`), misalnya "15 Apr 2027".
- **Jangan commit rahasia:** service account key, token, password. `firebase_options.dart` dan `google-services.json` boleh di-commit (repo private).
- **Jangan mengubah `git config`** (identitas commit sudah diatur khusus untuk repo ini).
- Jangan menambah Cloud Functions atau layanan berbayar; project memakai paket Spark (gratis).

## Di luar scope

iOS, Cloud Functions, notifikasi admin ke satu user tertentu, chat/forum, rekomendasi kampus otomatis, peringkat kampus, data biaya kuliah.
