enum Role {
  pelajar('Pelajar'),
  admin('Admin');

  const Role(this.label);

  final String label;

  /// Nilai selain 'admin' dianggap pelajar (hak paling rendah).
  static Role parse(Object? value) => value == 'admin' ? Role.admin : Role.pelajar;
}

/// Profil di `users/{uid}`.
class AppUser {
  const AppUser({required this.uid, required this.nama, required this.email, required this.role});

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      nama: (data['nama'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      role: Role.parse(data['role']),
    );
  }

  final String uid;
  final String nama;
  final String email;
  final Role role;

  bool get isAdmin => role == Role.admin;
}
