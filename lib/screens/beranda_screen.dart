import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import 'kategori_sampah_screen.dart';
import 'riwayat_screen.dart';
import 'setor_screen.dart';

/// Halaman Beranda (Dashboard Warga) EcoBank.
///
/// Menggunakan data real-time dari Cloud Firestore:
/// - Koleksi `users/{uid}` (via [UserModel]): `uid`, `nama`, `email`, `saldo`
/// - Koleksi `setoran`: difilter berdasarkan `uid`, membaca jumlah dokumen serta
///   field opsional `berat_kg` / `beratKg` / `berat` dan `status`.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({
    super.key,
    this.uid,
    this.onKategoriTap,
    this.onSetorTap,
    this.onDompetTap,
  });

  /// UID pengguna opsional. Jika null, otomatis memakai FirebaseAuth currentUser.
  final String? uid;

  /// Callback opsional untuk tombol Kategori Sampah.
  final VoidCallback? onKategoriTap;

  /// Callback opsional untuk tombol Setor Sampah.
  final VoidCallback? onSetorTap;

  /// Callback opsional untuk tombol Dompet Digital.
  final VoidCallback? onDompetTap;

  static const Color _primaryGreen = Color(0xFF1B5E20);
  static const Color _accentGreen = Color(0xFF2E7D32);
  static const Color _surfaceTint = Color(0xFFF3F8F4);

  String _formatRupiah(num value) {
    final isNegative = value < 0;
    final digits = value.round().abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final positionFromRight = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromRight > 1 && positionFromRight % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp ${buffer.toString()}';
  }

  String _formatBerat(double kg) {
    if (kg == kg.roundToDouble()) {
      return '${kg.toInt()} kg';
    }
    return '${kg.toStringAsFixed(1)} kg';
  }

  num _readNum(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is num) return value;
      if (value is String) {
        final parsed = num.tryParse(value.replaceAll(',', '.'));
        if (parsed != null) return parsed;
      }
    }
    return 0;
  }

  String _resolveUserName(UserModel? userModel, User? authUser) {
    if (userModel != null && userModel.nama.trim().isNotEmpty) {
      return userModel.nama.trim();
    }
    final displayName = authUser?.displayName;
    if (displayName != null && displayName.trim().isNotEmpty) {
      return displayName.trim();
    }
    final email = authUser?.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'Warga EcoBank';
  }

  void _openKategori(BuildContext context) {
    if (onKategoriTap != null) {
      onKategoriTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const KategoriSampahScreen(),
      ),
    );
  }

  void _openSetor(BuildContext context) {
    if (onSetorTap != null) {
      onSetorTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SetorScreen(),
      ),
    );
  }

  void _openDompet(BuildContext context) {
    if (onDompetTap != null) {
      onDompetTap!();
      return;
    }
    try {
      Navigator.of(context).pushNamed('/dompet-digital');
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Halaman Dompet Digital belum terhubung. Anda dapat melihat riwayat saldo.',
          ),
          action: SnackBarAction(
            label: 'Riwayat',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RiwayatScreen(),
                ),
              );
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final activeUid = uid ?? currentUser?.uid;

    return Scaffold(
      backgroundColor: _surfaceTint,
      appBar: AppBar(
        backgroundColor: _primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.eco_rounded, size: 22),
            SizedBox(width: 8),
            Text(
              'EcoBank',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Kategori Sampah',
            onPressed: () => _openKategori(context),
            icon: const Icon(Icons.category_outlined),
          ),
        ],
      ),
      body: activeUid == null || activeUid.isEmpty
          ? _buildLoggedOutState()
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(activeUid)
                  .snapshots(),
              builder: (context, userSnapshot) {
                final doc = userSnapshot.data;
                final userModel = (doc != null && doc.exists)
                    ? UserModel.fromFirestore(doc)
                    : null;
                final namaUser = _resolveUserName(userModel, currentUser);
                final saldo = userModel?.saldo ?? 0;
                final isUserLoading =
                    userSnapshot.connectionState == ConnectionState.waiting &&
                        !userSnapshot.hasData;
                final hasUserError = userSnapshot.hasError;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    _buildGreetingAndBalanceCard(
                      namaUser: namaUser,
                      saldo: saldo,
                      isLoading: isUserLoading,
                      hasError: hasUserError,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Menu Cepat',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B3A23),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickMenuButton(
                            icon: Icons.recycling_rounded,
                            label: 'Kategori\nSampah',
                            color: _accentGreen,
                            onTap: () => _openKategori(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickMenuButton(
                            icon: Icons.add_box_rounded,
                            label: 'Setor\nSampah',
                            color: const Color(0xFF00796B),
                            onTap: () => _openSetor(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickMenuButton(
                            icon: Icons.account_balance_wallet_rounded,
                            label: 'Dompet\nDigital',
                            color: const Color(0xFF1565C0),
                            onTap: () => _openDompet(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Ringkasan Setoran',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B3A23),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSetoranSummary(context, activeUid),
                    const SizedBox(height: 20),
                    _buildHargaSampahBanner(context),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildLoggedOutState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_off_outlined,
              size: 64,
              color: Colors.grey.shade500,
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum Masuk Akun',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Silakan login terlebih dahulu untuk melihat saldo dan ringkasan setoran Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingAndBalanceCard({
    required String namaUser,
    required num saldo,
    required bool isLoading,
    required bool hasError,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primaryGreen, _accentGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _primaryGreen.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isLoading ? 'Halo...' : 'Halo, $namaUser!',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Total Saldo EcoBank Anda',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            )
          else if (hasError)
            const Row(
              children: [
                Icon(Icons.error_outline, color: Colors.amberAccent, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Gagal memuat saldo. Periksa koneksi internet Anda.',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            )
          else
            Text(
              _formatRupiah(saldo),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sync_rounded, color: Colors.white, size: 14),
                SizedBox(width: 4),
                Text(
                  'Saldo diperbarui real-time',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetoranSummary(BuildContext context, String activeUid) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('setoran')
          .where('uid', isEqualTo: activeUid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return _buildSummaryContainer(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildSummaryContainer(
            child: Row(
              children: [
                const Icon(Icons.cloud_off_rounded, color: Colors.redAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Gagal memuat ringkasan setoran. Pastikan koneksi aktif.',
                    style: TextStyle(color: Colors.grey.shade800),
                  ),
                ),
              ],
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        final totalSetoran = docs.length;
        double totalBerat = 0;
        int selesaiCount = 0;
        int prosesCount = 0;

        for (final doc in docs) {
          final data = doc.data();
          totalBerat += _readNum(
            data,
            ['berat_kg', 'beratKg', 'berat', 'weight'],
          ).toDouble();
          final status = (data['status'] ?? '').toString().toLowerCase();
          if (status.contains('selesai') || status.contains('disetujui')) {
            selesaiCount++;
          } else if (status.isNotEmpty) {
            prosesCount++;
          }
        }

        if (totalSetoran == 0) {
          return _buildSummaryContainer(
            child: Column(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 40,
                  color: Colors.green.shade700,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Belum ada setoran sampah',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mulai setor sampah pertama Anda untuk menambah saldo EcoBank.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _accentGreen,
                  ),
                  onPressed: () => _openSetor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Setor Sampah Sekarang'),
                ),
              ],
            ),
          );
        }

        return _buildSummaryContainer(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.receipt_long_rounded,
                      label: 'Total Setoran',
                      value: '$totalSetoran kali',
                      color: _accentGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.scale_rounded,
                      label: 'Total Berat',
                      value: _formatBerat(totalBerat),
                      color: const Color(0xFF00796B),
                    ),
                  ),
                ],
              ),
              if (selesaiCount > 0 || prosesCount > 0) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatusMiniChip(
                      label: 'Selesai',
                      count: selesaiCount,
                      color: Colors.green.shade700,
                    ),
                    _StatusMiniChip(
                      label: 'Diproses / Menunggu',
                      count: prosesCount,
                      color: Colors.orange.shade800,
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildHargaSampahBanner(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openKategori(context),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.shade100),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.price_check_rounded,
                  color: _accentGreen,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cek Harga Sampah per kg',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Lihat daftar kategori sampah terbaru dari Firestore.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _accentGreen),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickMenuButton extends StatelessWidget {
  const _QuickMenuButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.shade100),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusMiniChip extends StatelessWidget {
  const _StatusMiniChip({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }
}
