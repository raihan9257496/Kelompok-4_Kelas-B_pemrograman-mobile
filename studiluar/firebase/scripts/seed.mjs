// StudiLuar — isi data contoh beasiswa dan angkat akun admin.
//
// Cara pakai (dari folder ini):
//   1. Firebase Console → Project settings → Service accounts → Generate new private key.
//      Simpan filenya DI LUAR repo (jangan di-commit), misalnya ~/keys/studiluar-admin.json.
//   2. export GOOGLE_APPLICATION_CREDENTIALS=~/keys/studiluar-admin.json
//   3. node scripts/seed.mjs                      → isi/menimpa 7 beasiswa contoh
//      node scripts/seed.mjs --admin email@x.com  → jadikan akun itu admin (akunnya harus sudah register)
//
// Deadline dihitung relatif dari hari skrip dijalankan, jadi variasinya (lewat, mendesak, masih lama)
// tetap benar kapan pun demo dilakukan. Jalankan ulang skrip ini sehari sebelum demo.
// Semua nama, deadline, dan link di sini adalah DATA CONTOH, bukan informasi beasiswa sungguhan.

import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, Timestamp, FieldValue } from 'firebase-admin/firestore';
import { getAuth } from 'firebase-admin/auth';

initializeApp({ credential: applicationDefault() });
const db = getFirestore();

// Akhir hari (23:59 WITA, UTC+8) N hari dari sekarang.
function deadlineIn(days) {
  const d = new Date();
  d.setUTCDate(d.getUTCDate() + days);
  d.setUTCHours(15, 59, 0, 0);
  return Timestamp.fromDate(d);
}

const BEASISWA = [
  { id: 'jp-s2-pemerintah', nama: 'Beasiswa S2 Pemerintah Jepang', kodeNegara: 'JP', namaNegara: 'Jepang', jenjang: 'S2', cakupan: 'Ditanggung penuh', hari: 137,
    persyaratan: ['IPK minimal 3,00 dari skala 4', 'Sertifikat bahasa (JLPT N2 atau IELTS 6.5)', 'Surat rekomendasi dari dosen', 'Rencana studi (study plan)'] },
  { id: 'jp-s3-riset', nama: 'Beasiswa Riset Pascasarjana', kodeNegara: 'JP', namaNegara: 'Jepang', jenjang: 'S3', cakupan: 'Biaya kuliah', hari: 11,
    persyaratan: ['Ijazah S2', 'Proposal riset', 'Surat penerimaan calon pembimbing'] },
  { id: 'de-s1-pertukaran', nama: 'Beasiswa Pertukaran Pelajar Jerman', kodeNegara: 'DE', namaNegara: 'Jerman', jenjang: 'S1', cakupan: 'Biaya hidup', hari: -9,
    persyaratan: ['Mahasiswa aktif minimal semester 4', 'Sertifikat bahasa Jerman A2 atau IELTS 6.0'] },
  { id: 'au-s2-magister', nama: 'Beasiswa Magister Australia', kodeNegara: 'AU', namaNegara: 'Australia', jenjang: 'S2', cakupan: 'Ditanggung penuh', hari: 45,
    persyaratan: ['IELTS 6.5', 'Pengalaman kerja minimal 2 tahun', 'Esai motivasi'] },
  { id: 'gb-s2-kepemimpinan', nama: 'Beasiswa Kepemimpinan Inggris', kodeNegara: 'GB', namaNegara: 'Inggris', jenjang: 'S2', cakupan: 'Ditanggung penuh', hari: 25,
    persyaratan: ['Esai kepemimpinan', 'Dua surat rekomendasi', 'Diterima di kampus mitra'] },
  { id: 'nl-s2-sains', nama: 'Beasiswa Sains Belanda', kodeNegara: 'NL', namaNegara: 'Belanda', jenjang: 'S2', cakupan: 'Sebagian biaya kuliah', hari: 200,
    persyaratan: ['Latar belakang sains atau teknik', 'IELTS 6.5'] },
  { id: 'kr-s1-pemerintah', nama: 'Beasiswa S1 Pemerintah Korea', kodeNegara: 'KR', namaNegara: 'Korea Selatan', jenjang: 'S1', cakupan: 'Ditanggung penuh', hari: 5,
    persyaratan: ['Lulusan SMA maksimal 3 tahun', 'Nilai rapor rata-rata minimal 80'] },
];

async function seedBeasiswa() {
  const batch = db.batch();
  for (const b of BEASISWA) {
    const { id, hari, ...data } = b;
    batch.set(db.collection('beasiswa').doc(id), {
      ...data,
      deadline: deadlineIn(hari),
      linkResmi: `https://example.org/beasiswa/${id}`,
      dibuatOleh: 'seed',
      dibuatPada: FieldValue.serverTimestamp(),
      diperbaruiPada: FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
  console.log(`✓ ${BEASISWA.length} beasiswa contoh tersimpan.`);
  for (const b of BEASISWA) console.log(`  - ${b.nama}: ${b.hari < 0 ? 'sudah ditutup' : b.hari + ' hari lagi'}`);
}

async function makeAdmin(email) {
  const user = await getAuth().getUserByEmail(email);
  await db.collection('users').doc(user.uid).set({ role: 'admin' }, { merge: true });
  console.log(`✓ ${email} (${user.uid}) sekarang admin.`);
  if (!user.emailVerified) {
    console.warn('! Email akun ini belum diverifikasi. Rules menolak semua aksi admin sampai link verifikasi diklik.');
  }
}

const i = process.argv.indexOf('--admin');
if (i !== -1) {
  const email = process.argv[i + 1];
  if (!email) { console.error('Sebutkan email: --admin email@x.com'); process.exit(1); }
  await makeAdmin(email);
} else {
  await seedBeasiswa();
}
