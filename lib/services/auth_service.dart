import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // Register: buat akun + simpan profil ke Firestore
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore.collection('users').doc(credential.user!.uid).set({
        'name': name,
        'email': email,
        'instagram': '',
        'photoUrl': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _saveSession(credential.user!.uid, email);
      return null; // null artinya sukses
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Pendaftaran gagal';
    }
  }

  // Login: validasi + simpan session ke SharedPreferences
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _saveSession(credential.user!.uid, email);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Login gagal';
    }
  }

  // Forgot Password: kirim email reset
  Future<String?> sendResetPasswordEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Gagal mengirim email reset password';
    }
  }

  // Logout: hapus session lokal + sign out Firebase
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _auth.signOut();
  }

  Future<void> _saveSession(String uid, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('uid', uid);
    await prefs.setString('email', email);
  }

  // Dipakai Splash Screen untuk cek sesi tersimpan
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('isLoggedIn') ?? false;
    // Tetap validasi dengan Firebase, jaga-jaga token expired
    return loggedIn && _auth.currentUser != null;
  }
}
