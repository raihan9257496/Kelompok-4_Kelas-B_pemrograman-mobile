import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'auth_failure.dart';

class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  Stream<User?> userChanges() => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) => _guard(() async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  });

  /// Membuat akun, profil `users/{uid}` (role pelajar), lalu mengirim email verifikasi.
  Future<void> register({required String nama, required String email, required String password}) =>
      _guard(() async {
        final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = cred.user!;
        await user.updateDisplayName(nama.trim());
        await _createProfile(user, nama.trim());
        await user.sendEmailVerification();
      });

  Future<void> sendEmailVerification() => _guard(() async {
    await _auth.currentUser?.sendEmailVerification();
  });

  /// Memuat ulang status verifikasi. Kalau sudah terverifikasi, token diperbarui
  /// supaya rules membaca `email_verified: true`.
  Future<bool> reloadVerification() => _guard(() async {
    await _auth.currentUser?.reload();
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return false;
    await user.getIdToken(true);
    return true;
  });

  Stream<AppUser?> watchProfile(String uid) {
    return _users
        .doc(uid)
        .snapshots()
        .map((snap) => snap.exists ? AppUser.fromMap(uid, snap.data()!) : null);
  }

  /// Membuat profil yang hilang, atau menyamakan email profil dengan email Auth
  /// setelah pengguna ganti email.
  Future<void> repairProfile(User user, AppUser? profile) async {
    await user.getIdToken(true);
    if (profile == null) {
      await _createProfile(user, _namaDefault(user));
    } else if (profile.email != user.email) {
      await _users.doc(user.uid).update({'email': user.email});
    }
  }

  /// Mengirim link konfirmasi ke [emailBaru]. Email Auth baru berubah setelah link diklik;
  /// sesi lama lalu dicabut dan pengguna login ulang dengan email baru.
  Future<void> gantiEmail({required String passwordSekarang, required String emailBaru}) =>
      _guard(() async {
        final user = await _reautentikasi(passwordSekarang);
        try {
          await user.verifyBeforeUpdateEmail(emailBaru.trim());
        } on FirebaseAuthException catch (e) {
          if (e.code == 'email-already-in-use') {
            throw const AuthFailure('Email ini sudah dipakai akun lain.');
          }
          rethrow;
        }
      });

  Future<void> gantiPassword({required String passwordSekarang, required String passwordBaru}) =>
      _guard(() async {
        final user = await _reautentikasi(passwordSekarang);
        await user.updatePassword(passwordBaru);
      });

  /// Firebase mewajibkan login baru-baru ini sebelum ganti email atau password.
  Future<User> _reautentikasi(String password) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) throw const AuthFailure('Sesi berakhir. Masuk lagi.');
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      );
      return user;
    } on FirebaseAuthException catch (e) {
      if (const {
        'invalid-credential',
        'wrong-password',
        'INVALID_LOGIN_CREDENTIALS',
      }.contains(e.code)) {
        throw const AuthFailure('Password sekarang salah.');
      }
      rethrow;
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> _createProfile(User user, String nama) {
    return _users.doc(user.uid).set({
      'nama': nama,
      'email': user.email,
      'role': Role.pelajar.name,
      'dibuatPada': FieldValue.serverTimestamp(),
    });
  }

  String _namaDefault(User user) {
    final nama = user.displayName?.trim() ?? '';
    final fallback = nama.isNotEmpty ? nama : (user.email ?? 'Pelajar').split('@').first;
    return fallback.length > 80 ? fallback.substring(0, 80) : fallback;
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromCode(e.code);
    } on FirebaseException catch (e) {
      throw AuthFailure.fromCode(e.code);
    }
  }
}
