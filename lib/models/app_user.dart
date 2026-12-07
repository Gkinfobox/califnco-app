class AppUser {
  final String uid, name, email, role, status;
  AppUser({required this.uid, required this.name, required this.email,
    required this.role, required this.status});

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
    uid: uid,
    name: m['name'] ?? '',
    email: m['email'] ?? '',
    role: m['role'] ?? 'customer',
    status: m['status'] ?? 'active',
  );
}