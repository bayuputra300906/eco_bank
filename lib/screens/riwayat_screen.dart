import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  // EcoBank Design Tokens (sesuai design_ref/riwayat_warga.html)
  static const Color _primary = Color(0xFF087F5B);
  static const Color _primaryContainer = Color(0xFFDDF5E9);
  static const Color _onPrimaryContainer = Color(0xFF087C59);
  static const Color _warningContainer = Color(0xFFFEF3C7);
  static const Color _onWarningContainer = Color(0xFF92400E);
  static const Color _error = Color(0xFFE45757);
  static const Color _errorContainer = Color(0xFFFEE2E2);
  static const Color _onErrorContainer = Color(0xFF991B1B);
  static const Color _surface = Color(0xFFF8FAF9);
  static const Color _surfaceCard = Color(0xFFFFFFFF);
  static const Color _surfaceLow = Color(0xFFF1F5F3);
  static const Color _onSurface = Color(0xFF172B24);
  static const Color _onSurfaceVariant = Color(0xFF5C6B64);
  static const Color _outlineVariant = Color(0xFFD5E0DA);

  static const List<String> _filterOptions = [
    'Semua',
    'Menunggu',
    'Diterima',
    'Ditolak',
  ];

  static const List<String> _bulanPendek = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _selectedFilter = 'Semua';
  int _streamRetrySeed = 0;
  String? _deletingDocId;

  String _normalizeStatus(dynamic rawStatus) {
    final value = (rawStatus ?? 'Menunggu').toString().trim().toLowerCase();
    switch (value) {
      case 'diterima':
      case 'selesai':
      case 'berhasil':
        return 'Diterima';
      case 'ditolak':
      case 'gagal':
        return 'Ditolak';
      case 'menunggu':
      case 'pending':
      default:
        return 'Menunggu';
    }
  }

  _StatusStyle _statusStyle(String status) {
    switch (status) {
      case 'Diterima':
        return const _StatusStyle(
          label: 'Diterima',
          bgColor: _primaryContainer,
          fgColor: _onPrimaryContainer,
          icon: Icons.check_circle_outline_rounded,
        );
      case 'Ditolak':
        return const _StatusStyle(
          label: 'Ditolak',
          bgColor: _errorContainer,
          fgColor: _onErrorContainer,
          icon: Icons.cancel_outlined,
        );
      case 'Menunggu':
      default:
        return const _StatusStyle(
          label: 'Menunggu',
          bgColor: _warningContainer,
          fgColor: _onWarningContainer,
          icon: Icons.hourglass_top_rounded,
        );
    }
  }

  double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final normalized = value.replaceAll(',', '.').trim();
      return double.tryParse(normalized) ?? 0.0;
    }
    return 0.0;
  }

  int _parseInt(dynamic value) {
    if (value is num) return value.round();
    if (value is String) {
      final digits = value.replaceAll(RegExp(r'[^0-9.-]'), '');
      return double.tryParse(digits)?.round() ?? 0;
    }
    return 0;
  }

  DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  String _formatRupiah(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp ${buffer.toString()}';
  }

  String _formatBerat(double beratKg) {
    if (beratKg == beratKg.roundToDouble()) {
      return '${beratKg.toInt()} kg';
    }
    final formatted = beratKg
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '')
        .replaceAll('.', ',');
    return '$formatted kg';
  }

  String _formatTanggal(DateTime? date) {
    if (date == null) return 'Tanggal tidak tersedia';
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = _bulanPendek[local.month - 1];
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day $month $year • $hour:$minute';
  }

  _SetoranItem _mapDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final jenisRaw =
        data['jenisSampah'] ?? data['jenis_sampah'] ?? data['kategori'];
    final jenis = (jenisRaw == null || jenisRaw.toString().trim().isEmpty)
        ? 'Sampah tidak diketahui'
        : jenisRaw.toString().trim();

    final berat = _parseDouble(
      data['berat'] ?? data['beratKg'] ?? data['berat_kg'],
    );
    final total = _parseInt(
      data['total'] ??
          data['totalRupiah'] ??
          data['total_rupiah'] ??
          data['totalHarga'] ??
          data['total_harga'],
    );
    final catatanRaw = (data['catatan'] ?? '').toString().trim();
    final tanggal = _parseDate(
      data['tanggal'] ?? data['createdAt'] ?? data['created_at'],
    );
    final status = _normalizeStatus(data['status']);

    return _SetoranItem(
      id: doc.id,
      jenisSampah: jenis,
      beratKg: berat,
      totalRupiah: total,
      catatan: catatanRaw,
      tanggal: tanggal,
      status: status,
    );
  }

  Future<void> _confirmAndDelete(_SetoranItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: _error),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Hapus Setoran?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _onSurface,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pengajuan setoran berikut akan dihapus permanen:',
                style: TextStyle(fontSize: 14, color: _onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _surfaceLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.jenisSampah,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatBerat(item.beratKg)} • ${_formatRupiah(item.totalRupiah)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: _onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(foregroundColor: _onSurfaceVariant),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: _error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deletingDocId = item.id);
    try {
      await FirebaseFirestore.instance
          .collection('setoran')
          .doc(item.id)
          .delete();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Setoran ${item.jenisSampah} berhasil dihapus.'),
          backgroundColor: _primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus setoran: ${e.message ?? e.code}',
          ),
          backgroundColor: _error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Terjadi kesalahan saat menghapus setoran.'),
          backgroundColor: _error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingDocId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final currentUid = currentUser?.uid;

    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat Setoran',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _onSurface,
                      letterSpacing: -0.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pantau seluruh setoran sampah dan status verifikasinya secara real-time.',
                    style: TextStyle(
                      fontSize: 14,
                      color: _onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filterOptions.map((filter) {
                        final isSelected = _selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () {
                              setState(() => _selectedFilter = filter);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? _primary : _surfaceCard,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isSelected
                                      ? _primary
                                      : _outlineVariant,
                                ),
                              ),
                              child: Text(
                                filter,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? Colors.white : _onSurface,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: currentUid == null
                  ? _buildEmptyState(
                      icon: Icons.person_off_outlined,
                      title: 'Belum Masuk Akun',
                      subtitle:
                          'Silakan login terlebih dahulu untuk melihat riwayat setoran kamu.',
                    )
                  : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      key: ValueKey('setoran-$currentUid-$_streamRetrySeed'),
                      stream: FirebaseFirestore.instance
                          .collection('setoran')
                          .where('uid', isEqualTo: currentUid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(color: _primary),
                          );
                        }

                        if (snapshot.hasError) {
                          return _buildErrorState(
                            errorMessage: snapshot.error.toString(),
                            onRetry: () {
                              setState(() => _streamRetrySeed++);
                            },
                          );
                        }

                        final docs = snapshot.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return _buildEmptyState(
                            icon: Icons.recycling_outlined,
                            title: 'Belum Ada Riwayat Setoran',
                            subtitle:
                                'Pengajuan setoran sampah yang kamu kirim akan tampil secara otomatis di sini.',
                          );
                        }

                        // Sort di client agar tidak memerlukan composite index Firestore
                        final allItems = docs.map(_mapDoc).toList()
                          ..sort((a, b) {
                            final da = a.tanggal;
                            final db = b.tanggal;
                            if (da == null && db == null) return 0;
                            if (da == null) return 1;
                            if (db == null) return -1;
                            return db.compareTo(da);
                          });

                        final filteredItems = _selectedFilter == 'Semua'
                            ? allItems
                            : allItems
                                  .where(
                                    (item) => item.status == _selectedFilter,
                                  )
                                  .toList();

                        final acceptedItems = allItems.where(
                          (item) => item.status == 'Diterima',
                        );
                        final totalBeratDiterima = acceptedItems.fold<double>(
                          0.0,
                          (acc, item) => acc + item.beratKg,
                        );
                        final totalRupiahDiterima = acceptedItems.fold<int>(
                          0,
                          (acc, item) => acc + item.totalRupiah,
                        );

                        if (filteredItems.isEmpty) {
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  4,
                                  16,
                                  8,
                                ),
                                child: _buildSummaryStrip(
                                  totalTransaksi: allItems.length,
                                  totalBeratDiterima: totalBeratDiterima,
                                  totalRupiahDiterima: totalRupiahDiterima,
                                ),
                              ),
                              Expanded(
                                child: _buildEmptyState(
                                  icon: Icons.filter_list_off_rounded,
                                  title: 'Tidak Ada Status "$_selectedFilter"',
                                  subtitle:
                                      'Belum ada transaksi setoran dengan status $_selectedFilter.',
                                  actionLabel: 'Tampilkan Semua',
                                  onAction: () {
                                    setState(() => _selectedFilter = 'Semua');
                                  },
                                ),
                              ),
                            ],
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: filteredItems.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _buildSummaryStrip(
                                  totalTransaksi: allItems.length,
                                  totalBeratDiterima: totalBeratDiterima,
                                  totalRupiahDiterima: totalRupiahDiterima,
                                ),
                              );
                            }
                            final item = filteredItems[index - 1];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _buildSetoranCard(item),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStrip({
    required int totalTransaksi,
    required double totalBeratDiterima,
    required int totalRupiahDiterima,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              label: 'Total Setoran',
              value: '$totalTransaksi',
            ),
          ),
          Container(
            width: 1,
            height: 30,
            color: _onPrimaryContainer.withValues(alpha: 0.2),
          ),
          Expanded(
            child: _SummaryMetric(
              label: 'Berat Diterima',
              value: _formatBerat(totalBeratDiterima),
            ),
          ),
          Container(
            width: 1,
            height: 30,
            color: _onPrimaryContainer.withValues(alpha: 0.2),
          ),
          Expanded(
            child: _SummaryMetric(
              label: 'Total Diterima',
              value: _formatRupiah(totalRupiahDiterima),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetoranCard(_SetoranItem item) {
    final style = _statusStyle(item.status);
    final isMenunggu = item.status == 'Menunggu';
    final isDeleting = _deletingDocId == item.id;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _outlineVariant),
        boxShadow: [
          BoxShadow(
            color: _onSurface.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris utama: Ikon, jenis sampah, tanggal, total rupiah, badge status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: style.bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(style.icon, color: style.fgColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.jenisSampah,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatTanggal(item.tanggal),
                      style: const TextStyle(
                        fontSize: 12,
                        color: _onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: style.bgColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  style.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: style.fgColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Info berat & total rupiah
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _surfaceLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.scale_outlined,
                  size: 16,
                  color: _onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatBerat(item.beratKg),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _onSurface,
                  ),
                ),
                const Spacer(),
                Text(
                  item.status == 'Diterima'
                      ? '+${_formatRupiah(item.totalRupiah)}'
                      : _formatRupiah(item.totalRupiah),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: item.status == 'Diterima' ? _primary : _onSurface,
                  ),
                ),
              ],
            ),
          ),
          // Catatan
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.notes_rounded,
                  size: 15,
                  color: _onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.catatan.isNotEmpty
                      ? item.catatan
                      : 'Tidak ada catatan.',
                  style: TextStyle(
                    fontSize: 12,
                    color: item.catatan.isNotEmpty
                        ? _onSurface
                        : _onSurfaceVariant,
                    fontStyle: item.catatan.isNotEmpty
                        ? FontStyle.normal
                        : FontStyle.italic,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          // Tombol Hapus hanya untuk status Menunggu
          if (isMenunggu) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: _outlineVariant),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: isDeleting ? null : () => _confirmAndDelete(item),
                style: TextButton.styleFrom(
                  backgroundColor: _errorContainer,
                  foregroundColor: _onErrorContainer,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: isDeleting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _onErrorContainer,
                        ),
                      )
                    : const Icon(Icons.delete_outline_rounded, size: 17),
                label: Text(
                  isDeleting ? 'Menghapus...' : 'Hapus',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: _primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, size: 38, color: _primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: _onSurfaceVariant,
                height: 1.45,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState({
    required String errorMessage,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _errorContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 34,
                color: _onErrorContainer,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Data',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: _onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetoranItem {
  const _SetoranItem({
    required this.id,
    required this.jenisSampah,
    required this.beratKg,
    required this.totalRupiah,
    required this.catatan,
    required this.tanggal,
    required this.status,
  });

  final String id;
  final String jenisSampah;
  final double beratKg;
  final int totalRupiah;
  final String catatan;
  final DateTime? tanggal;
  final String status;
}

class _StatusStyle {
  const _StatusStyle({
    required this.label,
    required this.bgColor,
    required this.fgColor,
    required this.icon,
  });

  final String label;
  final Color bgColor;
  final Color fgColor;
  final IconData icon;
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF087C59),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF087C59),
          ),
        ),
      ],
    );
  }
}
