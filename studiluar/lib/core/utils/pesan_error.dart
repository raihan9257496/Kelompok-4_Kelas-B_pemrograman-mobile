import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

/// Pesan error untuk pengguna dari exception jaringan, Firestore, atau data.
String pesanError(Object error) {
  if (error is SocketException || error is http.ClientException || error is TimeoutException) {
    return 'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.';
  }
  if (error is FirebaseException) {
    return switch (error.code) {
      'permission-denied' => 'Kamu tidak punya akses untuk aksi ini.',
      'unavailable' => 'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
      'not-found' => 'Data tidak ditemukan.',
      _ => 'Terjadi kesalahan. Coba lagi.',
    };
  }
  return 'Gagal memuat data. Coba lagi.';
}
