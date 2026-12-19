import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Halaman Dashboard Admin EcoBank.
///
/// Fitur utama (real-time tanpa data dummy):
/// - Ringkasan statistik dari koleksi `setoran`: total berat sampah (kg)
///   berstatus `Diterima` dan jumlah setoran berstatus `Menunggu`.
/// - Daftar seluruh setoran masuk dari semua nasabah, diurutkan dari terbaru,
///   dilengkapi filter chip: `Semua`, `Menunggu`, `Diterima`, `Ditolak`.
/// - Aksi verifikasi pada setoran berstatus `Menunggu`:
///   - `Terima`: mengubah `status` menjadi `'Diterima'` dan menambahkan `total`
///     ke field `saldo` nasabah di koleksi `users` memakai
///     `FieldValue.increment(total)` secara atomik via transaksi Firestore.
///   - `Tolak`: mengubah `status` menjadi `'Ditolak'` tanpa menambah saldo.
/// - Dialog tambah kategori sampah yang menyimpan dokumen baru ke koleksi
///   `kategori_sampah`.
/// - Tombol Logout pada AppBar yang memanggil `FirebaseAuth.instance.signOut()`.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

enum _SetoranFilter { semua, menunggu, diterima, ditolak }

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const Color _primaryGreen = Color(0xFF1B5E20);
  static const Color _accentGreen = Color(0xFF2E7D32);
  static const Color _surfaceTint = Color(0xFFF3F8F4);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Set<String> _processingIds = <String>{};
  _SetoranFilter _selectedFilter = _SetoranFilter.semua;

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

  String _formatTanggal(DateTime? dateTime) {
    if (dateTime == null) return 'Waktu belum tercatat';
    const bulan = <String>[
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
    final jam = dateTime.hour.toString().padLeft(2, '0');
    final menit = dateTime.minute.toString().padLeft(2, '0');
    return '${dateTime.day} ${bulan[dateTime.month - 1]} ${dateTime.year} • $jam:$menit';
  }

  String _readString(
    Map<String, dynamic> data,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return fallback;
  }

  num _readNum(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is num) return value;
      if (value is String) {
        final parsed = num.tryParse(value.replaceAll(',', '.').trim());
        if (parsed != null) return parsed;
      }
    }
    return 0;
  }

  DateTime? _readDateTime(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      if (value is String) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  _SetoranItem _parseSetoran(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final nasabahUid = _readString(
      data,
      ['uid', 'userId', 'user_id', 'nasabahId', 'nasabah_id'],
    );
    final namaNasabah = _readString(
      data,
      ['namaNasabah', 'nama_nasabah', 'nama', 'userName', 'user_name', 'email'],
    );
    final kategori = _readString(
      data,
      ['kategori', 'namaKategori', 'nama_kategori', 'jenis', 'jenisSampah', 'jenis_sampah'],
      fallback: 'Sampah',
    );
    final beratKg = _readNum(
      data,
      ['berat_kg', 'beratKg', 'berat', 'weight'],
    ).toDouble();
    final hargaPerKg = _readNum(
      data,
      ['harga_per_kg', 'hargaPerKg', 'harga'],
    ).toDouble();
    final rawTotal = _readNum(
      data,
      ['total', 'totalHarga', 'total_harga', 'estimasi', 'subtotal', 'hargaTotal', 'harga_total'],
    ).toDouble();
    final total = rawTotal > 0 ? rawTotal : (beratKg * hargaPerKg);
    final rawStatus = _readString(data, ['status'], fallback: 'Menunggu');
    final catatan = _readString(data, ['catatan', 'keterangan', 'note']);
    final createdAt = _readDateTime(
      data,
      ['createdAt', 'created_at', 'tanggal', 'timestamp', 'waktu'],
    );

    return _SetoranItem(
      id: doc.id,
      nasabahUid: nasabahUid,
      namaNasabah: namaNasabah,
      kategori: kategori,
      beratKg: beratKg,
      total: total.round(),
      rawStatus: rawStatus,
      catatan: catatan,
      createdAt: createdAt,
    );
  }

  String _normalizeStatus(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower == 'diterima' || lower == 'disetujui' || lower == 'selesai') {
      return 'Diterima';
    }
    if (lower == 'ditolak') {
      return 'Ditolak';
    }
    if (lower == 'menunggu' || lower == 'pending' || lower == 'diproses') {
      return 'Menunggu';
    }
    return raw.trim().isEmpty ? 'Menunggu' : raw.trim();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Diterima':
        return _accentGreen;
      case 'Ditolak':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFFEF6C00);
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Diterima':
        return Icons.check_circle_rounded;
      case 'Ditolak':
        return Icons.cancel_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  String _filterLabel(_SetoranFilter filter) {
    switch (filter) {
      case _SetoranFilter.semua:
        return 'Semua';
      case _SetoranFilter.menunggu:
        return 'Menunggu';
      case _SetoranFilter.diterima:
        return 'Diterima';
      case _SetoranFilter.ditolak:
        return 'Ditolak';
    }
  }

  bool _matchesFilter(_SetoranItem item, _SetoranFilter filter) {
    final normalized = _normalizeStatus(item.rawStatus);
    switch (filter) {
      case _SetoranFilter.semua:
        return true;
      case _SetoranFilter.menunggu:
        return normalized == 'Menunggu';
      case _SetoranFilter.diterima:
        return normalized == 'Diterima';
      case _SetoranFilter.ditolak:
        return normalized == 'Ditolak';
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : _accentGreen,
        ),
      );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Keluar dari Akun Admin'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari Dashboard Admin EcoBank?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    try {
      await FirebaseAuth.instance.signOut();
    } on FirebaseAuthException catch (e) {
      _showSnackBar(
        'Gagal logout: ${e.message ?? e.code}',
        isError: true,
      );
    } catch (_) {
      _showSnackBar(
        'Gagal keluar dari akun. Silakan coba lagi.',
        isError: true,
      );
    }
  }

  Future<void> _handleTerima(_SetoranItem item) async {
    if (_processingIds.contains(item.id)) return;

    if (item.nasabahUid.isEmpty) {
      _showSnackBar(
        'UID nasabah pada dokumen setoran tidak ditemukan, saldo tidak bisa ditambah.',
        isError: true,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Terima Setoran?'),
          content: Text(
            'Setoran ${item.kategori} (${_formatBerat(item.beratKg)}) akan '
            'ditandai Diterima dan saldo nasabah bertambah '
            '${_formatRupiah(item.total)}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                backgroundColor: _accentGreen,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Terima'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _processingIds.add(item.id));
    try {
      final adminUid = FirebaseAuth.instance.currentUser?.uid;
      final setoranRef = _firestore.collection('setoran').doc(item.id);
      final userRef = _firestore.collection('users').doc(item.nasabahUid);

      await _firestore.runTransaction((transaction) async {
        final setoranSnap = await transaction.get(setoranRef);
        if (!setoranSnap.exists) {
          throw StateError('Dokumen setoran tidak ditemukan.');
        }
        final currentStatus = _normalizeStatus(
          (setoranSnap.data()?['status'] ?? 'Menunggu').toString(),
        );
        if (currentStatus != 'Menunggu') {
          throw StateError('Setoran ini sudah diproses sebelumnya ($currentStatus).');
        }

        final userSnap = await transaction.get(userRef);

        transaction.update(setoranRef, <String, dynamic>{
          'status': 'Diterima',
          'verifiedAt': FieldValue.serverTimestamp(),
          'verifiedBy': ?adminUid,
        });

        if (userSnap.exists) {
          transaction.update(userRef, <String, dynamic>{
            'saldo': FieldValue.increment(item.total),
          });
        } else {
          transaction.set(
            userRef,
            <String, dynamic>{
              'uid': item.nasabahUid,
              'saldo': FieldValue.increment(item.total),
            },
            SetOptions(merge: true),
          );
        }
      });

      _showSnackBar(
        'Setoran diterima. Saldo nasabah bertambah ${_formatRupiah(item.total)}.',
      );
    } on StateError catch (e) {
      _showSnackBar(e.message, isError: true);
    } on FirebaseException catch (e) {
      _showSnackBar(
        'Gagal menerima setoran: ${e.message ?? e.code}',
        isError: true,
      );
    } catch (_) {
      _showSnackBar(
        'Terjadi kesalahan saat memverifikasi setoran.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _processingIds.remove(item.id));
      }
    }
  }

  Future<void> _handleTolak(_SetoranItem item) async {
    if (_processingIds.contains(item.id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Tolak Setoran?'),
          content: Text(
            'Setoran ${item.kategori} (${_formatBerat(item.beratKg)}) akan '
            'ditandai Ditolak. Saldo nasabah tidak akan berubah.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Tolak'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _processingIds.add(item.id));
    try {
      final adminUid = FirebaseAuth.instance.currentUser?.uid;
      final setoranRef = _firestore.collection('setoran').doc(item.id);

      await _firestore.runTransaction((transaction) async {
        final setoranSnap = await transaction.get(setoranRef);
        if (!setoranSnap.exists) {
          throw StateError('Dokumen setoran tidak ditemukan.');
        }
        final currentStatus = _normalizeStatus(
          (setoranSnap.data()?['status'] ?? 'Menunggu').toString(),
        );
        if (currentStatus != 'Menunggu') {
          throw StateError('Setoran ini sudah diproses sebelumnya ($currentStatus).');
        }

        transaction.update(setoranRef, <String, dynamic>{
          'status': 'Ditolak',
          'verifiedAt': FieldValue.serverTimestamp(),
          'verifiedBy': ?adminUid,
        });
      });

      _showSnackBar('Setoran telah ditolak. Saldo nasabah tidak ditambah.');
    } on StateError catch (e) {
      _showSnackBar(e.message, isError: true);
    } on FirebaseException catch (e) {
      _showSnackBar(
        'Gagal menolak setoran: ${e.message ?? e.code}',
        isError: true,
      );
    } catch (_) {
      _showSnackBar(
        'Terjadi kesalahan saat menolak setoran.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _processingIds.remove(item.id));
      }
    }
  }

  Future<void> _showTambahKategoriDialog() async {
    final formKey = GlobalKey<FormState>();
    final namaController = TextEditingController();
    final hargaController = TextEditingController();
    final deskripsiController = TextEditingController();
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submit() async {
              if (!(formKey.currentState?.validate() ?? false)) return;

              final nama = namaController.text.trim();
              final harga = int.parse(hargaController.text.trim());
              final deskripsi = deskripsiController.text.trim();
              final adminUid = FirebaseAuth.instance.currentUser?.uid;

              setDialogState(() => isSaving = true);
              try {
                await _firestore.collection('kategori_sampah').add(<String, dynamic>{
                  'nama': nama,
                  'harga_per_kg': harga,
                  'satuan': 'kg',
                  if (deskripsi.isNotEmpty) 'deskripsi': deskripsi,
                  'createdAt': FieldValue.serverTimestamp(),
                  'createdBy': ?adminUid,
                });

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                _showSnackBar(
                  'Kategori "$nama" (${_formatRupiah(harga)}/kg) berhasil ditambahkan.',
                );
              } on FirebaseException catch (e) {
                setDialogState(() => isSaving = false);
                _showSnackBar(
                  'Gagal menambah kategori: ${e.message ?? e.code}',
                  isError: true,
                );
              } catch (_) {
                setDialogState(() => isSaving = false);
                _showSnackBar(
                  'Terjadi kesalahan saat menyimpan kategori sampah.',
                  isError: true,
                );
              }
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Row(
                children: [
                  Icon(Icons.add_circle_outline_rounded, color: _accentGreen),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tambah Kategori Sampah',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: namaController,
                        enabled: !isSaving,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama Kategori',
                          hintText: 'Contoh: Botol Plastik PET',
                          prefixIcon: Icon(Icons.recycling_rounded),
                        ),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'Nama kategori wajib diisi';
                          }
                          if (trimmed.length < 2) {
                            return 'Minimal 2 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: hargaController,
                        enabled: !isSaving,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Harga per kg (Rp)',
                          hintText: 'Contoh: 3500',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'Harga per kg wajib diisi';
                          }
                          final parsed = int.tryParse(trimmed);
                          if (parsed == null || parsed <= 0) {
                            return 'Masukkan angka lebih dari 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: deskripsiController,
                        enabled: !isSaving,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi (opsional)',
                          hintText: 'Catatan kondisi sampah yang diterima',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    backgroundColor: _accentGreen,
                  ),
                  onPressed: isSaving ? null : submit,
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    namaController.dispose();
    hargaController.dispose();
    deskripsiController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surfaceTint,
      appBar: AppBar(
        backgroundColor: _primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings_rounded, size: 22),
            SizedBox(width: 8),
            Text(
              'Dashboard Admin',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Tambah Kategori Sampah',
            onPressed: _showTambahKategoriDialog,
            icon: const Icon(Icons.add_box_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _accentGreen,
        foregroundColor: Colors.white,
        onPressed: _showTambahKategoriDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Kategori Sampah',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _firestore.collection('setoran').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildStateView(
              icon: Icons.cloud_off_rounded,
              color: Colors.redAccent,
              title: 'Gagal Memuat Data Setoran',
              subtitle:
                  'Tidak dapat terhubung ke Cloud Firestore: ${snapshot.error}',
            );
          }

          final docs = snapshot.data?.docs ?? const [];
          final allItems = docs.map(_parseSetoran).toList()
            ..sort((a, b) {
              final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
              final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
              return bTime.compareTo(aTime);
            });

          double totalBeratDiterima = 0;
          int countMenunggu = 0;
          int countDiterima = 0;
          int countDitolak = 0;

          for (final item in allItems) {
            final normalized = _normalizeStatus(item.rawStatus);
            if (normalized == 'Diterima') {
              countDiterima++;
              totalBeratDiterima += item.beratKg;
            } else if (normalized == 'Ditolak') {
              countDitolak++;
            } else {
              countMenunggu++;
            }
          }

          final filteredItems = allItems
              .where((item) => _matchesFilter(item, _selectedFilter))
              .toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildStatsHeader(
                  totalBeratDiterima: totalBeratDiterima,
                  countMenunggu: countMenunggu,
                ),
              ),
              SliverToBoxAdapter(
                child: _buildFilterBar(
                  totalAll: allItems.length,
                  countMenunggu: countMenunggu,
                  countDiterima: countDiterima,
                  countDitolak: countDitolak,
                ),
              ),
              if (allItems.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildStateView(
                    icon: Icons.inbox_outlined,
                    color: _accentGreen,
                    title: 'Belum Ada Setoran Masuk',
                    subtitle:
                        'Daftar pengajuan setoran dari seluruh nasabah akan muncul di sini secara real-time.',
                  ),
                )
              else if (filteredItems.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildStateView(
                    icon: Icons.filter_list_off_rounded,
                    color: Colors.grey.shade600,
                    title: 'Tidak Ada Data ${_filterLabel(_selectedFilter)}',
                    subtitle:
                        'Belum ada setoran dengan status "${_filterLabel(_selectedFilter)}".',
                    actionLabel: 'Tampilkan Semua',
                    onAction: () {
                      setState(() => _selectedFilter = _SetoranFilter.semua);
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  sliver: SliverList.separated(
                    itemCount: filteredItems.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildSetoranCard(filteredItems[index]);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsHeader({
    required double totalBeratDiterima,
    required int countMenunggu,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: _primaryGreen,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Real-Time',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.scale_rounded,
                  label: 'Total Diterima',
                  value: _formatBerat(totalBeratDiterima),
                  iconColor: const Color(0xFF1B5E20),
                  bgColor: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.hourglass_top_rounded,
                  label: 'Menunggu Verifikasi',
                  value: '$countMenunggu setoran',
                  iconColor: const Color(0xFFEF6C00),
                  bgColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar({
    required int totalAll,
    required int countMenunggu,
    required int countDiterima,
    required int countDitolak,
  }) {
    final counts = <_SetoranFilter, int>{
      _SetoranFilter.semua: totalAll,
      _SetoranFilter.menunggu: countMenunggu,
      _SetoranFilter.diterima: countDiterima,
      _SetoranFilter.ditolak: countDitolak,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Setoran Nasabah',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1B3A23),
                  ),
                ),
              ),
              Text(
                '$totalAll total',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _SetoranFilter.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = _SetoranFilter.values[index];
              final isSelected = _selectedFilter == filter;
              final count = counts[filter] ?? 0;

              return FilterChip(
                selected: isSelected,
                label: Text('${_filterLabel(filter)} ($count)'),
                onSelected: (_) {
                  setState(() => _selectedFilter = filter);
                },
                selectedColor: _accentGreen,
                backgroundColor: Colors.white,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF1B3A23),
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
                side: BorderSide(
                  color: isSelected
                      ? _accentGreen
                      : Colors.green.shade200,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildSetoranCard(_SetoranItem item) {
    final normalizedStatus = _normalizeStatus(item.rawStatus);
    final statusColor = _statusColor(normalizedStatus);
    final isMenunggu = normalizedStatus == 'Menunggu';
    final isProcessing = _processingIds.contains(item.id);
    final displayNasabah = item.namaNasabah.isNotEmpty
        ? item.namaNasabah
        : (item.nasabahUid.isNotEmpty
            ? 'UID: ${item.nasabahUid}'
            : 'Nasabah tidak diketahui');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMenunggu
              ? Colors.orange.shade200
              : Colors.green.shade100,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.recycling_rounded,
                  color: statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.kategori,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B3A23),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayNasabah,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatTanggal(item.createdAt),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _statusIcon(normalizedStatus),
                      size: 14,
                      color: statusColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      normalizedStatus,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _surfaceTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    label: 'Berat Sampah',
                    value: _formatBerat(item.beratKg),
                  ),
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: Colors.green.shade200,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoItem(
                    label: 'Total Nilai',
                    value: _formatRupiah(item.total),
                    valueColor: _primaryGreen,
                  ),
                ),
              ],
            ),
          ),
          if (item.catatan.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notes_rounded,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.catatan,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (isMenunggu) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      foregroundColor: const Color(0xFFC62828),
                      side: const BorderSide(color: Color(0xFFC62828)),
                    ),
                    onPressed: isProcessing ? null : () => _handleTolak(item),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: _accentGreen,
                    ),
                    onPressed: isProcessing ? null : () => _handleTerima(item),
                    icon: isProcessing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 18),
                    label: Text(isProcessing ? 'Memproses' : 'Terima'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStateView({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 46, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B3A23),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SetoranItem {
  const _SetoranItem({
    required this.id,
    required this.nasabahUid,
    required this.namaNasabah,
    required this.kategori,
    required this.beratKg,
    required this.total,
    required this.rawStatus,
    required this.catatan,
    required this.createdAt,
  });

  final String id;
  final String nasabahUid;
  final String namaNasabah;
  final String kategori;
  final double beratKg;
  final int total;
  final String rawStatus;
  final String catatan;
  final DateTime? createdAt;
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    required this.bgColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1B3A23),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: valueColor ?? const Color(0xFF1B3A23),
          ),
        ),
      ],
    );
  }
}
