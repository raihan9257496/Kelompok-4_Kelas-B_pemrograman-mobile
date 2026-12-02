# StudiLuar — Firebase (data, rules, index, seed)

Folder ini berisi semua konfigurasi Firestore untuk StudiLuar. Taruh di root repo Flutter (atau di subfolder `firebase/`).

| File | Isi |
|---|---|
| `firestore.rules` | Security Rules: siapa boleh membaca dan menulis apa |
| `firestore.indexes.json` | Index untuk filter beasiswa dan hitung pengikut |
| `scripts/seed.mjs` | Isi 7 beasiswa contoh dan angkat akun admin |
| `test/rules.test.mjs` | 25 tes otomatis untuk rules (pakai emulator) |

## Verifikasi email

Semua penulisan wajib dari akun yang emailnya sudah diverifikasi (`request.auth.token.email_verified`), kecuali membuat `users/{uid}` saat register, karena dokumen itu dibuat sebelum link verifikasi diklik. Membaca beasiswa tetap terbuka untuk siapa pun.

Setelah pengguna mengklik link, token lama masih membawa `email_verified: false`. Aplikasi harus memanggil `user.reload()` lalu `user.getIdToken(true)` sebelum menulis ke Firestore.

## Model data

### `users/{uid}`

Dibuat oleh aplikasi saat register. `uid` = UID dari Firebase Auth.

| Field | Tipe | Keterangan |
|---|---|---|
| `nama` | string | 1–80 karakter |
| `email` | string | Harus sama dengan email akun yang login. Pemilik boleh mengubahnya hanya untuk menyamakan dengan email Auth setelah ganti email |
| `role` | string | `pelajar` (otomatis saat register) atau `admin` (lewat skrip) |
| `dibuatPada` | timestamp | `FieldValue.serverTimestamp()` |

### `users/{uid}/incaran/{kampusId}`

Kampus yang disimpan pelajar. `kampusId` = domain pertama kampus dari dataset Hipolabs (`domains[0]`, misalnya `kyoto-u.ac.jp`). Dataset tidak punya ID, dan domain cukup unik.

| Field | Tipe | Keterangan |
|---|---|---|
| `nama` | string | Nama kampus |
| `kodeNegara` | string | Kode ISO 2 huruf (`alpha_two_code`), misalnya `JP` |
| `namaNegara` | string | Opsional, untuk ditampilkan |
| `situs` | string | Opsional, `web_pages[0]` |
| `status` | string | `riset`, `berkas`, `daftar`, `diterima`, atau `ditolak` |
| `dokumen` | map | Opsional (fitur bonus checklist), misalnya `{ ielts: true, transkrip: false }` |
| `dibuatPada`, `diperbaruiPada` | timestamp | Server timestamp |

### `users/{uid}/ikuti/{beasiswaId}`

Beasiswa yang diikuti pelajar. `nama` dan `deadline` disalin dari dokumen beasiswa supaya pengingat lokal bisa dijadwalkan ulang (misalnya setelah HP restart) tanpa query tambahan.

| Field | Tipe |
|---|---|
| `beasiswaId` | string (sama dengan ID dokumen) |
| `nama` | string |
| `deadline` | timestamp |
| `dibuatPada` | timestamp |

### `beasiswa/{id}`

Hanya admin yang boleh menulis. Siapa pun, termasuk tamu, boleh membaca.

| Field | Tipe | Keterangan |
|---|---|---|
| `nama` | string | 3–120 karakter |
| `kodeNegara` | string | Kode ISO 2 huruf, cocok dengan `code` di Countries GraphQL |
| `namaNegara` | string | Nama negara dalam bahasa Indonesia |
| `jenjang` | string | `S1`, `S2`, atau `S3` |
| `cakupan` | string | Opsional, misalnya `Ditanggung penuh` |
| `deadline` | timestamp | |
| `persyaratan` | array of string | Maksimal 20 butir |
| `linkResmi` | string | Wajib `https://` |
| `dibuatOleh` | string | UID admin pembuat |
| `dibuatPada`, `diperbaruiPada` | timestamp | |

Status "ditutup" tidak disimpan; hitung dari `deadline < sekarang`. Sisa hari juga dihitung di aplikasi.

## Query yang dipakai aplikasi

```dart
// Daftar beasiswa yang masih buka, filter negara (pakai index kodeNegara + deadline)
FirebaseFirestore.instance.collection('beasiswa')
  .where('kodeNegara', isEqualTo: 'JP')
  .where('deadline', isGreaterThanOrEqualTo: Timestamp.now())
  .orderBy('deadline');

// Jumlah pengikut satu beasiswa (khusus admin)
FirebaseFirestore.instance.collectionGroup('ikuti')
  .where('beasiswaId', isEqualTo: id)
  .count().get();
```

## Topic notifikasi (FCM)

Format: `negara_<KODE>`, misalnya `negara_JP`.

- Subscribe saat pelajar menyimpan kampus pertama dari negara itu.
- Unsubscribe saat kampus terakhir dari negara itu dihapus dari incaran.
- Broadcast dikirim admin dari Firebase Console → Messaging → target **Topic** → `negara_JP`, atau dari terminal dengan `npm run kirim-info` (lihat di bawah).
- Saat diketuk, aplikasi membuka tab Beasiswa dengan filter negara dari topic. Kalau pesan membawa custom data `beasiswaId` (Console: *Additional options → Custom data*), yang terbuka adalah detail beasiswa itu.

## Menjalankan

```bash
npm install

# Uji rules (butuh Java 11+). Emulator diunduh otomatis pertama kali.
npm test

# Deploy rules + index ke project Firebase
npx firebase login
npx firebase use --add          # pilih project StudiLuar
npm run deploy:rules

# Isi data contoh (butuh service account key, jangan di-commit)
export GOOGLE_APPLICATION_CREDENTIALS=~/keys/studiluar-admin.json
npm run seed

# Angkat admin (register dulu akunnya lewat aplikasi dan klik link verifikasi emailnya)
npm run make-admin -- admin@email.com

# Kirim info beasiswa ke topic negara (beasiswaId opsional, harus milik negara yang sama)
npm run kirim-info -- JP "Beasiswa baru di Jepang" "Cek persyaratannya sekarang" jp-s3-riset
```

Di PowerShell (Windows), set path kunci dengan `$env:`, dan beri spasi setelah `--`:

```powershell
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\Users\nama\keys\studiluar-admin.json"
npm run seed
npm run make-admin -- admin@email.com
```

Data beasiswa di skrip seed adalah **data contoh**: nama, deadline, dan link (`example.org`) bukan informasi beasiswa sungguhan. Deadline dihitung relatif dari hari skrip dijalankan, jadi jalankan ulang sehari sebelum demo.
