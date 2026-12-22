import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Pengecualian autentikasi dengan pesan yang ramah dalam Bahasa Indonesia.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Representasi profil pengguna pada koleksi `users` Cloud Firestore.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.nama,
    required this.email,
    required this.telepon,
    required this.alamat,
    required this.role,
    required this.status,
    required this.saldo,
  });

  final String uid;
  final String nama;
  final String email;
  final String telepon;
  final String alamat;
  final String role;
  final String status;
  final int saldo;

  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    User? fallbackUser,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    final String rawName =
        (data['nama'] as String?) ??
        (data['fullName'] as String?) ??
        fallbackUser?.displayName ??
        '';
    final String rawEmail =
        (data['email'] as String?) ?? fallbackUser?.email ?? '';

    return UserProfile(
      uid: doc.id,
      nama: rawName.trim().isNotEmpty ? rawName.trim() : 'Warga EcoBank',
      email: rawEmail,
      telepon: (data['telepon'] as String?) ?? (data['phone'] as String?) ?? '',
      alamat: (data['alamat'] as String?) ?? (data['address'] as String?) ?? '',
      role: (data['role'] as String?) ?? 'citizen',
      status: (data['status'] as String?) ?? 'Aktif',
      saldo: ((data['saldo'] ?? data['balance']) as num?)?.toInt() ?? 0,
    );
  }
}

/// Layanan autentikasi Warga & profil `users` berbasis Firebase Authentication + Cloud Firestore.
class AuthService {
  const AuthService();

  static const String usersCollection = 'users';

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  User? get currentUser =>
      isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  /// Memantau profil akun pengguna yang sedang login dari koleksi `users`.
  Stream<UserProfile?> watchCurrentUserProfile() {
    if (!isFirebaseReady) {
      return Stream<UserProfile?>.value(null);
    }
    final User? user = currentUser;
    if (user == null) {
      return Stream<UserProfile?>.value(null);
    }

    return FirebaseFirestore.instance
        .collection(usersCollection)
        .doc(user.uid)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) {
            return UserProfile(
              uid: user.uid,
              nama: (user.displayName?.trim().isNotEmpty ?? false)
                  ? user.displayName!.trim()
                  : (user.email ?? 'Warga EcoBank'),
              email: user.email ?? '',
              telepon: '',
              alamat: '',
              role: 'citizen',
              status: 'Aktif',
              saldo: 0,
            );
          }
          return UserProfile.fromFirestore(snapshot, fallbackUser: user);
        });
  }

  /// Memantau daftar seluruh warga (role `citizen`) untuk portal Admin.
  Stream<List<UserProfile>> watchCitizens() {
    if (!isFirebaseReady) {
      return Stream<List<UserProfile>>.value(const <UserProfile>[]);
    }

    return FirebaseFirestore.instance
        .collection(usersCollection)
        .where('role', whereIn: const <String>['citizen', 'warga'])
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserProfile.fromFirestore(doc))
              .toList(),
        );
  }

  /// Masuk menggunakan email dan kata sandi melalui Firebase Authentication.
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw const AuthFailure('Email dan kata sandi wajib diisi.');
    }
    if (!isFirebaseReady) {
      throw const AuthFailure('Layanan Firebase belum siap.');
    }

    try {
      return await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e.code));
    } catch (_) {
      throw const AuthFailure('Terjadi kesalahan saat masuk. Silakan coba lagi.');
    }
  }

  /// Mendaftarkan akun warga baru (role `citizen`) ke Firebase Auth
  /// dan menyimpan datanya ke koleksi `users` di Firestore dengan `saldo: 0`.
  Future<UserCredential> registerCitizen({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  }) async {
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();
    final trimmedAddress = address.trim();

    if (trimmedName.isEmpty || trimmedEmail.isEmpty || password.isEmpty) {
      throw const AuthFailure('Nama, email, dan kata sandi wajib diisi.');
    }
    if (!isFirebaseReady) {
      throw const AuthFailure('Layanan Firebase belum siap.');
    }

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: trimmedEmail,
            password: password,
          );

      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(trimmedName);
        await FirebaseFirestore.instance
            .collection(usersCollection)
            .doc(user.uid)
            .set(<String, dynamic>{
              'uid': user.uid,
              'nama': trimmedName,
              'email': trimmedEmail,
              'telepon': trimmedPhone,
              'alamat': trimmedAddress,
              'role': 'citizen',
              'status': 'Aktif',
              'saldo': 0,
              'createdAt': FieldValue.serverTimestamp(),
            });
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e.code));
    } catch (_) {
      throw const AuthFailure('Gagal mendaftar akun. Silakan coba lagi.');
    }
  }

  /// Mengirim email pemulihan kata sandi melalui Firebase Authentication.
  Future<void> sendPasswordResetEmail(String email) async {
    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty) {
      throw const AuthFailure('Masukkan alamat email terlebih dahulu.');
    }
    if (!isFirebaseReady) {
      throw const AuthFailure('Layanan Firebase belum siap.');
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: normalizedEmail,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e.code));
    } catch (_) {
      throw const AuthFailure('Gagal mengirim email pemulihan.');
    }
  }

  /// Keluar dari sesi Firebase Authentication saat ini.
  Future<void> signOut() async {
    if (!isFirebaseReady) return;
    await FirebaseAuth.instance.signOut();
  }

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-disabled':
        return 'Akun ini sedang dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba beberapa saat lagi.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan Anda.';
      default:
        return 'Autentikasi gagal ($code).';
    }
  }
}
