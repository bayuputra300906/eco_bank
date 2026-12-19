import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

/// Layanan terpusat untuk autentikasi Firebase dan data pengguna di Firestore.
class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  /// Stream perubahan status autentikasi pengguna.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Pengguna yang sedang login saat ini.
  User? get currentUser => _auth.currentUser;

  /// Stream dokumen pengguna dari koleksi `users` di Cloud Firestore.
  Stream<UserModel?> streamUser(String uid) {
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return UserModel.fromFirestore(snapshot);
    });
  }

  /// Masuk menggunakan email dan kata sandi.
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Mendaftarkan pengguna baru sekaligus menyimpan profil awal ke Firestore.
  ///
  /// Field yang disimpan pada koleksi `users/{uid}`:
  /// `uid`, `nama`, `email`, `saldo: 0`, dan `createdAt: FieldValue.serverTimestamp()`.
  Future<UserCredential> registerWithEmailAndPassword({
    required String nama,
    required String email,
    required String password,
  }) async {
    final trimmedNama = nama.trim();
    final trimmedEmail = email.trim();

    final credential = await _auth.createUserWithEmailAndPassword(
      email: trimmedEmail,
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(trimmedNama);

      final userModel = UserModel(
        uid: user.uid,
        nama: trimmedNama,
        email: trimmedEmail,
        saldo: 0,
      );

      await _usersCollection.doc(user.uid).set(
            userModel.toMap(useServerTimestamp: true),
          );
    }

    return credential;
  }

  /// Mengirim tautan reset kata sandi ke email pengguna.
  Future<void> sendPasswordResetEmail({required String email}) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Keluar dari akun saat ini.
  Future<void> signOut() {
    return _auth.signOut();
  }

  /// Mengubah kode error [FirebaseAuthException] menjadi pesan Bahasa Indonesia.
  static String mapAuthErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan. Hubungi administrator.';
      case 'user-not-found':
        return 'Akun dengan email tersebut tidak ditemukan.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah. Silakan periksa kembali.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
      case 'operation-not-allowed':
        return 'Metode login Email/Password belum diaktifkan di Firebase.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Silakan coba beberapa saat lagi.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan Anda.';
      case 'requires-recent-login':
        return 'Sesi sudah lama. Silakan masuk ulang untuk melanjutkan.';
      default:
        return error.message ?? 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
    }
  }
}
