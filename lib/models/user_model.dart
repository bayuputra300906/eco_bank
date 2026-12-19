import 'package:cloud_firestore/cloud_firestore.dart';

/// Model data pengguna yang tersimpan pada koleksi `users` di Cloud Firestore.
class UserModel {
  const UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.saldo,
    this.createdAt,
  });

  final String uid;
  final String nama;
  final String email;
  final int saldo;
  final DateTime? createdAt;

  /// Membuat [UserModel] dari dokumen Firestore.
  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserModel.fromMap(data, fallbackUid: doc.id);
  }

  /// Membuat [UserModel] dari `Map<String, dynamic>`.
  factory UserModel.fromMap(
    Map<String, dynamic> map, {
    String fallbackUid = '',
  }) {
    final rawCreatedAt = map['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    final rawSaldo = map['saldo'];
    final parsedSaldo = rawSaldo is num ? rawSaldo.toInt() : 0;

    return UserModel(
      uid: (map['uid'] as String?) ?? fallbackUid,
      nama: (map['nama'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      saldo: parsedSaldo,
      createdAt: parsedCreatedAt,
    );
  }

  /// Mengubah model menjadi Map untuk disimpan ke Cloud Firestore.
  ///
  /// Saat membuat pengguna baru, set [useServerTimestamp] ke `true`
  /// agar field `createdAt` diisi dengan [FieldValue.serverTimestamp].
  Map<String, dynamic> toMap({bool useServerTimestamp = false}) {
    return <String, dynamic>{
      'uid': uid,
      'nama': nama,
      'email': email,
      'saldo': saldo,
      'createdAt': useServerTimestamp
          ? FieldValue.serverTimestamp()
          : (createdAt != null ? Timestamp.fromDate(createdAt!) : null),
    };
  }
}
