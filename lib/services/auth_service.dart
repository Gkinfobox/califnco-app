import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();

  Stream<AppUser?> userStream(String uid) =>
      _db.collection('users').doc(uid).snapshots().map(
              (d) => d.exists ? AppUser.fromMap(uid, d.data()!) : null);

  Future<void> register({
    required String name, required String email,
    required String phone, required String password, required bool isDealer,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name, 'email': email, 'phone': phone,
      'role': isDealer ? 'dealer' : 'customer',
      'status': isDealer ? 'pending' : 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> logout() => _auth.signOut();
}