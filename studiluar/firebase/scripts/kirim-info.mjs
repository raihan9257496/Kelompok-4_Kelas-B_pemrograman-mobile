// StudiLuar — kirim info beasiswa ke topic FCM negara, sama seperti dari Firebase Console.
//
// Cara pakai (dari folder ini, kunci service account sama dengan seed):
//   npm run kirim-info -- JP "Judul" "Isi pesan"                → buka tab Beasiswa difilter Jepang
//   npm run kirim-info -- JP "Judul" "Isi pesan" jp-s3-riset    → buka detail beasiswa itu
//
// Pesan sampai ke semua HP yang menyimpan kampus dari negara itu (topic negara_<KODE>).
// FCM gratis dan skrip ini berjalan di laptop, jadi tidak butuh Cloud Functions.

import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { getFirestore } from 'firebase-admin/firestore';

const [kodeMentah, judul, isi, beasiswaId] = process.argv.slice(2);
const kode = (kodeMentah ?? '').toUpperCase();

if (!/^[A-Z]{2}$/.test(kode) || !judul || !isi) {
  console.error('Pakai: npm run kirim-info -- <KODE_NEGARA> "Judul" "Isi pesan" [beasiswaId]');
  console.error('Contoh: npm run kirim-info -- JP "Beasiswa baru di Jepang" "Cek sekarang" jp-s3-riset');
  process.exit(1);
}

initializeApp({ credential: applicationDefault() });

// Cegah salah ketik: beasiswaId harus ada dan negaranya cocok dengan topic.
if (beasiswaId) {
  const snap = await getFirestore().collection('beasiswa').doc(beasiswaId).get();
  if (!snap.exists) {
    console.error(`Beasiswa "${beasiswaId}" tidak ada di Firestore.`);
    process.exit(1);
  }
  if (snap.get('kodeNegara') !== kode) {
    console.error(`Beasiswa "${beasiswaId}" milik ${snap.get('kodeNegara')}, bukan ${kode}.`);
    process.exit(1);
  }
}

const topik = `negara_${kode}`;
const id = await getMessaging().send({
  topic: topik,
  notification: { title: judul, body: isi },
  // Dibaca aplikasi saat notifikasi diketuk (lib/core/notifikasi/tujuan_notifikasi.dart).
  data: beasiswaId ? { beasiswaId } : {},
  android: { priority: 'high', notification: { channelId: 'info_beasiswa' } },
});

console.log(`✓ Terkirim ke topic ${topik} (${id}).`);
console.log(beasiswaId ? `  Diketuk → detail beasiswa ${beasiswaId}` : `  Diketuk → tab Beasiswa, filter ${kode}`);
