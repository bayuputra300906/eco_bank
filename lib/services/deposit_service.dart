import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Representasi data setoran sampah pada koleksi `setoran` Cloud Firestore.
class DepositRecord {
  const DepositRecord({
    required this.id,
    required this.userId,
    required this.userName,
    required this.jenisSampah,
    required this.hargaPerKg,
    required this.beratKg,
    required this.totalNilai,
    required this.tanggal,
    required this.catatan,
    required this.metodePenerimaan,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String jenisSampah;
  final int hargaPerKg;
  final double beratKg;
  final int totalNilai;
  final DateTime? tanggal;
  final String catatan;
  final String metodePenerimaan; // 'saldo' atau 'tunai'
  final String status; // 'Menunggu', 'Disetujui', 'Ditolak'
  final DateTime? createdAt;

  factory DepositRecord.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? <String, dynamic>{};
    final dynamic rawTanggal = data['tanggal'];
    final dynamic rawCreatedAt = data['createdAt'];

    return DepositRecord(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      userName: (data['userName'] as String?) ?? 'Warga EcoBank',
      jenisSampah:
          (data['jenisSampah'] as String?) ??
          (data['categoryName'] as String?) ??
          'Sampah',
      hargaPerKg:
          ((data['hargaPerKg'] ?? data['pricePerKg']) as num?)?.toInt() ?? 0,
      beratKg:
          ((data['beratKg'] ?? data['estimatedWeightKg']) as num?)?.toDouble() ??
          0.0,
      totalNilai:
          ((data['totalNilai'] ?? data['estimatedTotal']) as num?)?.toInt() ??
          0,
      tanggal: rawTanggal is Timestamp ? rawTanggal.toDate() : null,
      catatan: (data['catatan'] as String?) ?? (data['notes'] as String?) ?? '',
      metodePenerimaan:
          (data['metodePenerimaan'] as String?) ??
          (data['paymentMethod'] as String?) ??
          'saldo',
      status: (data['status'] as String?) ?? 'Menunggu',
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'userName': userName,
      'jenisSampah': jenisSampah,
      'hargaPerKg': hargaPerKg,
      'beratKg': beratKg,
      'totalNilai': totalNilai,
      'tanggal': tanggal != null
          ? Timestamp.fromDate(tanggal!)
          : FieldValue.serverTimestamp(),
      'catatan': catatan,
      'metodePenerimaan': metodePenerimaan,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

/// Layanan untuk menyimpan dan membaca data setoran sampah dari Cloud Firestore.
class DepositService {
  const DepositService();

  static const String collectionName = 'setoran';
  static const String usersCollection = 'users';

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  /// Menyimpan pengajuan setoran baru dengan status awal `Menunggu`.
  /// Saldo warga BELUM bertambah sampai Admin menyetujui setoran.
  Future<String> saveDeposit({
    required String jenisSampah,
    required int hargaPerKg,
    required double beratKg,
    required int totalNilai,
    required DateTime tanggal,
    required String metodePenerimaan,
    String catatan = '',
  }) async {
    if (!isFirebaseReady) {
      throw StateError('Layanan Firebase belum diinisialisasi.');
    }

    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw StateError('Silakan masuk terlebih dahulu untuk menyetor sampah.');
    }

    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final depositRef = firestore.collection(collectionName).doc();
    final userRef = firestore.collection(usersCollection).doc(currentUser.uid);

    final String fallbackName =
        (currentUser.displayName?.trim().isNotEmpty ?? false)
        ? currentUser.displayName!.trim()
        : (currentUser.email ?? 'Warga EcoBank');

    await firestore.runTransaction((Transaction transaction) async {
      final userSnap = await transaction.get(userRef);

      final userData = userSnap.data();
      final String userName =
          ((userData?['nama'] as String?) ??
                  (userData?['fullName'] as String?) ??
                  fallbackName)
              .trim();

      final DepositRecord record = DepositRecord(
        id: depositRef.id,
        userId: currentUser.uid,
        userName: userName.isNotEmpty ? userName : 'Warga EcoBank',
        jenisSampah: jenisSampah,
        hargaPerKg: hargaPerKg,
        beratKg: beratKg,
        totalNilai: totalNilai,
        tanggal: tanggal,
        catatan: catatan.trim(),
        metodePenerimaan: metodePenerimaan,
        status: 'Menunggu',
        createdAt: null,
      );

      transaction.set(depositRef, record.toMap());
    });

    return depositRef.id;
  }

  /// Membaca daftar data setoran sampah satu kali dari Cloud Firestore.
  Future<List<DepositRecord>> getDeposits({String? userId}) async {
    if (!isFirebaseReady) return const <DepositRecord>[];

    final snapshot = await _buildQuery(userId: userId).get();
    final List<DepositRecord> records = snapshot.docs
        .map(DepositRecord.fromFirestore)
        .toList();
    records.sort(_sortByNewest);
    return records;
  }

  /// Memantau data setoran sampah secara real-time dari Cloud Firestore.
  Stream<List<DepositRecord>> watchDeposits({String? userId}) {
    if (!isFirebaseReady) {
      return Stream<List<DepositRecord>>.value(const <DepositRecord>[]);
    }

    return _buildQuery(userId: userId).snapshots().map((snapshot) {
      final List<DepositRecord> records = snapshot.docs
          .map(DepositRecord.fromFirestore)
          .toList();
      records.sort(_sortByNewest);
      return records;
    });
  }

  /// Memperbarui status verifikasi setoran oleh Admin (`Disetujui` atau `Ditolak`).
  /// Jika disetujui dan metode penerimaan adalah `saldo`, saldo warga otomatis ditambahkan.
  Future<void> updateDepositStatus({
    required String depositId,
    required String status,
    double? actualWeightKg,
    int? actualTotal,
  }) async {
    if (!isFirebaseReady) return;

    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final depositRef = firestore.collection(collectionName).doc(depositId);

    await firestore.runTransaction((Transaction transaction) async {
      final depositSnap = await transaction.get(depositRef);
      if (!depositSnap.exists) return;

      final data = depositSnap.data() ?? <String, dynamic>{};
      final String previousStatus = (data['status'] as String?) ?? 'Menunggu';
      final String userId = (data['userId'] as String?) ?? '';
      final String metodePenerimaan =
          (data['metodePenerimaan'] as String?) ?? 'saldo';
      final int finalTotal =
          actualTotal ??
          ((data['totalNilai'] ?? data['estimatedTotal']) as num?)?.toInt() ??
          0;

      final Map<String, dynamic> updates = <String, dynamic>{
        'status': status,
      };
      if (actualWeightKg != null) {
        updates['beratKg'] = actualWeightKg;
      }
      if (actualTotal != null) {
        updates['totalNilai'] = actualTotal;
      }

      transaction.update(depositRef, updates);

      // Tambah saldo hanya ketika status berubah dari Menunggu -> Disetujui
      final bool wasApproved =
          previousStatus == 'Disetujui' || previousStatus == 'Berhasil';
      if (status == 'Disetujui' &&
          !wasApproved &&
          metodePenerimaan == 'saldo' &&
          userId.isNotEmpty &&
          finalTotal > 0) {
        final userRef = firestore.collection(usersCollection).doc(userId);
        transaction.set(
          userRef,
          <String, dynamic>{
            'saldo': FieldValue.increment(finalTotal),
          },
          SetOptions(merge: true),
        );
      }
    });
  }

  Query _buildQuery({String? userId}) {
    final collection = FirebaseFirestore.instance.collection(collectionName);
    if (userId != null && userId.isNotEmpty) {
      return collection.where('userId', isEqualTo: userId);
    }
    return collection;
  }

  int _sortByNewest(DepositRecord a, DepositRecord b) {
    final DateTime aTime =
        a.createdAt ?? a.tanggal ?? DateTime.fromMillisecondsSinceEpoch(0);
    final DateTime bTime =
        b.createdAt ?? b.tanggal ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bTime.compareTo(aTime);
  }
}