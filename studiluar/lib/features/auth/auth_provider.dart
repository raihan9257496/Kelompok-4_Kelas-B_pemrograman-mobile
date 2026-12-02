import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:material_ui/material_ui.dart';

import '../../data/models/app_user.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Sumber kebenaran sesi: status Auth + profil Firestore (role) yang di-stream.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo) {
    _authSub = _repo.userChanges().listen(_onUser);
  }

  final AuthRepository _repo;
  late final StreamSubscription<User?> _authSub;
  StreamSubscription<AppUser?>? _profileSub;
  String? _watchedUid;
  bool _guest = false;
  bool _repairing = false;

  AuthState _state = const AuthChecking();
  AuthState get state => _state;

  AppUser? get user => switch (_state) {
    AuthSignedIn(:final user) => user,
    _ => null,
  };

  bool get isAdmin => user?.isAdmin ?? false;

  void _set(AuthState next) {
    _state = next;
    notifyListeners();
  }

  void _onUser(User? u) {
    if (u == null) {
      _stopProfile();
      _set(_guest ? const AuthGuest() : const AuthSignedOut());
      return;
    }
    _guest = false;
    if (!u.emailVerified) {
      _stopProfile();
      _set(AuthUnverified(u.email ?? ''));
      return;
    }
    if (_watchedUid == u.uid) return;
    _stopProfile();
    _watchedUid = u.uid;
    _profileSub = _repo
        .watchProfile(u.uid)
        .listen(
          (profile) => _onProfile(u, profile),
          onError: (Object _) => _set(AuthSignedIn(_fallbackUser(u))),
        );
  }

  Future<void> _onProfile(User u, AppUser? profile) async {
    if (profile != null && profile.email == u.email) {
      _set(AuthSignedIn(profile));
      return;
    }
    // Profil hilang atau email belum disinkronkan; snapshot berikutnya membawa hasilnya.
    if (_repairing) return;
    _repairing = true;
    try {
      await _repo.repairProfile(u, profile);
    } catch (_) {
      _set(AuthSignedIn(profile ?? _fallbackUser(u)));
    } finally {
      _repairing = false;
    }
  }

  AppUser _fallbackUser(User u) =>
      AppUser(uid: u.uid, nama: u.displayName ?? '', email: u.email ?? '', role: Role.pelajar);

  void _stopProfile() {
    _profileSub?.cancel();
    _profileSub = null;
    _watchedUid = null;
  }

  Future<void> signIn(String email, String password) => _repo.signIn(email, password);

  Future<void> register({required String nama, required String email, required String password}) =>
      _repo.register(nama: nama, email: email, password: password);

  Future<void> resendVerification() => _repo.sendEmailVerification();

  /// True kalau email sudah terverifikasi; state langsung pindah ke [AuthSignedIn].
  Future<bool> checkVerification() async {
    final verified = await _repo.reloadVerification();
    if (verified) _onUser(_repo.currentUser);
    return verified;
  }

  Future<void> gantiEmail({required String passwordSekarang, required String emailBaru}) =>
      _repo.gantiEmail(passwordSekarang: passwordSekarang, emailBaru: emailBaru);

  Future<void> gantiPassword({required String passwordSekarang, required String passwordBaru}) =>
      _repo.gantiPassword(passwordSekarang: passwordSekarang, passwordBaru: passwordBaru);

  void continueAsGuest() {
    _guest = true;
    if (_state is AuthSignedOut) _set(const AuthGuest());
  }

  Future<void> signOut() async {
    _guest = false;
    await _repo.signOut();
  }

  @override
  void dispose() {
    _authSub.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
