<<<<<<< HEAD
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SetorScreen extends StatefulWidget {
  const SetorScreen({super.key});

  @override
  State<SetorScreen> createState() => _SetorScreenState();
}

class _SetorScreenState extends State<SetorScreen> {
  static const Color _primaryGreen = Color(0xFF1B5E20);
  static const Color _accentGreen = Color(0xFF2E7D32);
  static const Color _softGreen = Color(0xFFE8F5E9);
  static const Color _bgColor = Color(0xFFF4F7F4);
  static const Color _borderColor = Color(0xFFDDE7DD);
  static const Color _textMuted = Color(0xFF5F6E61);

  static const List<_KategoriSampah> _kategoriStandar = [
    _KategoriSampah(nama: 'Plastik', hargaPerKg: 3000),
    _KategoriSampah(nama: 'Kertas', hargaPerKg: 2000),
    _KategoriSampah(nama: 'Kaleng/Logam', hargaPerKg: 8000),
    _KategoriSampah(nama: 'Kaca', hargaPerKg: 1500),
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _beratController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _kategoriStream;
  late final Stream<User?> _authStream;

  String? _selectedNamaKategori;
  bool _isSubmitting = false;
  int _formResetCounter = 0;

  @override
  void initState() {
    super.initState();
    _kategoriStream =
        FirebaseFirestore.instance.collection('kategori_sampah').snapshots();
    _authStream = FirebaseAuth.instance.authStateChanges();
    _beratController.addListener(_onBeratChanged);
  }

  @override
  void dispose() {
    _beratController.removeListener(_onBeratChanged);
    _beratController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  void _onBeratChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  double? _parseBerat(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    if (value == null || !value.isFinite) return null;
    return value;
  }

  List<_KategoriSampah> _resolveKategori(
    AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
  ) {
    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return _kategoriStandar;
    }

    final seen = <String>{};
    final result = <_KategoriSampah>[];

    for (final doc in snapshot.data!.docs) {
      final item = _KategoriSampah.fromFirestore(doc);
      if (item != null && seen.add(item.nama.toLowerCase())) {
        result.add(item);
      }
    }

    if (result.isEmpty) {
      return _kategoriStandar;
    }

    result.sort((a, b) => a.nama.compareTo(b.nama));
    return result;
  }

  bool _isUsingFirestoreData(
    AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
  ) {
    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return false;
    return snapshot.data!.docs.any((doc) => _KategoriSampah.fromFirestore(doc) != null);
  }

  _KategoriSampah? _findSelectedKategori(List<_KategoriSampah> list) {
    if (_selectedNamaKategori == null) return null;
    for (final item in list) {
      if (item.nama == _selectedNamaKategori) return item;
    }
    return null;
  }

  void _resetForm() {
    FocusScope.of(context).unfocus();
    _formKey.currentState?.reset();
    _beratController.clear();
    _catatanController.clear();
    setState(() {
      _selectedNamaKategori = null;
      _formResetCounter++;
    });
  }

  Future<void> _simpanSetoran(_KategoriSampah? selectedKategori) async {
    FocusScope.of(context).unfocus();

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || selectedKategori == null) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnackBar(
        'Silakan login terlebih dahulu untuk menyimpan setoran.',
        isError: true,
      );
      return;
    }

    final berat = _parseBerat(_beratController.text);
    if (berat == null || berat <= 0) {
      _showSnackBar('Masukkan berat sampah yang valid.', isError: true);
      return;
    }

    final total = (berat * selectedKategori.hargaPerKg).round();

    setState(() => _isSubmitting = true);

    try {
      await FirebaseFirestore.instance.collection('setoran').add({
        'uid': user.uid,
        'jenisSampah': selectedKategori.nama,
        'berat': berat,
        'hargaPerKg': selectedKategori.hargaPerKg,
        'total': total,
        'catatan': _catatanController.text.trim(),
        'status': 'Menunggu',
        'tanggal': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      _resetForm();
      _showSnackBar(
        'Setoran ${selectedKategori.nama} (${_formatBerat(berat)} kg) berhasil disimpan!',
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      _showSnackBar(
        e.message ?? 'Gagal menyimpan setoran ke server. Coba lagi.',
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Terjadi kesalahan saat menyimpan setoran. Silakan coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? const Color(0xFFC62828) : _accentGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text(
          'Setor Sampah',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: _primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _isSubmitting ? null : _resetForm,
            icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
            label: const Text(
              'Reset',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _kategoriStream,
          builder: (context, snapshot) {
            final kategoriList = _resolveKategori(snapshot);
            final fromFirestore = _isUsingFirestoreData(snapshot);
            final selectedKategori = _findSelectedKategori(kategoriList);
            final berat = _parseBerat(_beratController.text);
            final estimasiTotal =
                (selectedKategori != null && berat != null && berat > 0)
                    ? (berat * selectedKategori.hargaPerKg).round()
                    : 0;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderBanner(),
                    const SizedBox(height: 16),
                    _buildAuthWarningIfNeeded(),
                    _buildFormCard(
                      snapshot: snapshot,
                      kategoriList: kategoriList,
                      fromFirestore: fromFirestore,
                      selectedKategori: selectedKategori,
                    ),
                    const SizedBox(height: 16),
                    _buildEstimasiCard(
                      selectedKategori: selectedKategori,
                      berat: berat,
                      estimasiTotal: estimasiTotal,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting
                            ? null
                            : () => _simpanSetoran(selectedKategori),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryGreen,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              _primaryGreen.withValues(alpha: 0.55),
                          disabledForegroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _isSubmitting ? 'Menyimpan...' : 'Simpan Setoran',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: _textMuted,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Setoran akan tercatat dengan status "Menunggu" dan diverifikasi oleh petugas sebelum masuk ke saldo dompet Anda.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: _textMuted,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primaryGreen, _accentGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.recycling,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Formulir Setor Sampah',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pilih jenis sampah, masukkan berat, lalu simpan pengajuan setoran Anda.',
                  style: TextStyle(
                    color: Color(0xFFE0F2E1),
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthWarningIfNeeded() {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        final user = snapshot.data ?? FirebaseAuth.instance.currentUser;
        if (user != null) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFE082)),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFE65100),
                size: 20,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Anda belum login. Silakan masuk terlebih dahulu agar setoran dapat disimpan.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF6D4C00),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFormCard({
    required AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
    required List<_KategoriSampah> kategoriList,
    required bool fromFirestore,
    required _KategoriSampah? selectedKategori,
  }) {
    String sourceNote;
    if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
      sourceNote = 'Memuat harga kategori dari server...';
    } else if (fromFirestore) {
      sourceNote = 'Harga diperbarui otomatis dari kategori_sampah';
    } else {
      sourceNote = 'Menggunakan daftar harga standar';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Jenis Sampah',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2A20),
                ),
              ),
              const Spacer(),
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _accentGreen,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            key: ValueKey(
              'kategori_${_formResetCounter}_${selectedKategori?.nama ?? ''}',
            ),
            initialValue: selectedKategori?.nama,
            isExpanded: true,
            decoration: _inputDecoration(
              hintText: 'Pilih jenis sampah',
              prefixIcon: Icons.category_outlined,
            ),
            items: kategoriList.map((item) {
              return DropdownMenuItem<String>(
                value: item.nama,
                child: Row(
                  children: [
                    Icon(
                      _iconForKategori(item.nama),
                      size: 18,
                      color: _accentGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.nama,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${_formatRupiah(item.hargaPerKg)}/kg',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _accentGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: _isSubmitting
                ? null
                : (value) {
                    setState(() {
                      _selectedNamaKategori = value;
                    });
                  },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Pilih jenis sampah terlebih dahulu';
              }
              return null;
            },
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                fromFirestore ? Icons.cloud_done_outlined : Icons.list_alt,
                size: 14,
                color: _textMuted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  sourceNote,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: _textMuted,
                  ),
                ),
              ),
            ],
          ),
          if (selectedKategori != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _softGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    _iconForKategori(selectedKategori.nama),
                    size: 18,
                    color: _primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Harga ${selectedKategori.nama}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _primaryGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${_formatRupiah(selectedKategori.hargaPerKg)} / kg',
                    style: const TextStyle(
                      fontSize: 13,
                      color: _primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          const Text(
            'Berat Sampah (kg)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2A20),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _beratController,
            enabled: !_isSubmitting,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            inputFormatters: [
              _DecimalInputFormatter(),
            ],
            decoration: _inputDecoration(
              hintText: 'Contoh: 2.5',
              prefixIcon: Icons.scale_outlined,
              suffixText: 'kg',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Masukkan berat sampah';
              }
              final parsed = _parseBerat(value);
              if (parsed == null) {
                return 'Format berat tidak valid';
              }
              if (parsed <= 0) {
                return 'Berat harus lebih dari 0 kg';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Catatan (Opsional)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2A20),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _catatanController,
            enabled: !_isSubmitting,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: _inputDecoration(
              hintText: 'Misal: Botol plastik sudah dicuci bersih & dipilah',
              prefixIcon: Icons.notes_outlined,
              alignTop: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimasiCard({
    required _KategoriSampah? selectedKategori,
    required double? berat,
    required int estimasiTotal,
  }) {
    final validBerat = (berat != null && berat > 0) ? berat : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _softGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.calculate_outlined,
                size: 18,
                color: _primaryGreen,
              ),
              SizedBox(width: 6),
              Text(
                'Estimasi Pendapatan',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: _primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Perhitungan',
                style: TextStyle(fontSize: 12.5, color: _textMuted),
              ),
              Text(
                selectedKategori != null
                    ? '${_formatBerat(validBerat)} kg × ${_formatRupiah(selectedKategori.hargaPerKg)}'
                    : '-',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF1F2A20),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFC8E6C9)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Estimasi Total',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: _primaryGreen,
                ),
              ),
              Text(
                _formatRupiah(estimasiTotal),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _primaryGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    String? suffixText,
    bool alignTop = false,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF96A598), fontSize: 14),
      prefixIcon: alignTop
          ? Padding(
              padding: const EdgeInsets.only(bottom: 36),
              child: Icon(prefixIcon, color: _accentGreen, size: 20),
            )
          : Icon(prefixIcon, color: _accentGreen, size: 20),
      suffixText: suffixText,
      suffixStyle: const TextStyle(
        color: _primaryGreen,
        fontWeight: FontWeight.w700,
      ),
      filled: true,
      fillColor: const Color(0xFFFAFCFA),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _accentGreen, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFC62828)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.5),
      ),
    );
  }

  IconData _iconForKategori(String nama) {
    final lower = nama.toLowerCase();
    if (lower.contains('plastik')) return Icons.local_drink_outlined;
    if (lower.contains('kertas') || lower.contains('kardus')) {
      return Icons.description_outlined;
    }
    if (lower.contains('kaleng') ||
        lower.contains('logam') ||
        lower.contains('besi')) {
      return Icons.inventory_2_outlined;
    }
    if (lower.contains('kaca') || lower.contains('beling')) {
      return Icons.wine_bar_outlined;
    }
    return Icons.eco_outlined;
  }

  String _formatRupiah(num value) {
    final rounded = value.round();
    final isNegative = rounded < 0;
    final digits = rounded.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final positionFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '- ' : ''}Rp $buffer';
  }

  String _formatBerat(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    final formatted = value.toStringAsFixed(2);
    return formatted.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}

class _KategoriSampah {
  const _KategoriSampah({
    required this.nama,
    required this.hargaPerKg,
  });

  final String nama;
  final int hargaPerKg;

  static _KategoriSampah? fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final rawNama = data['nama'] ??
        data['jenisSampah'] ??
        data['jenis'] ??
        data['name'] ??
        doc.id;
    final nama = rawNama.toString().trim();
    if (nama.isEmpty) return null;

    final rawHarga = data['hargaPerKg'] ??
        data['harga'] ??
        data['harga_per_kg'] ??
        data['price'];

    int? harga;
    if (rawHarga is num) {
      harga = rawHarga.round();
    } else if (rawHarga is String) {
      final parsed = double.tryParse(
        rawHarga.replaceAll('.', '').replaceAll(',', '.').trim(),
      );
      if (parsed != null && parsed.isFinite) {
        harga = parsed.round();
      }
    }

    if (harga == null || harga <= 0) return null;
    return _KategoriSampah(nama: nama, hargaPerKg: harga);
  }
}

class _DecimalInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    final validPattern = RegExp(r'^\d*([.,]\d{0,3})?$');
    if (validPattern.hasMatch(text)) {
      return newValue;
    }
    return oldValue;
  }
=======
import 'package:flutter/material.dart';

/// Placeholder halaman Setor Sampah.
///
/// TODO(fitur-setor): Kembangkan formulir pencatatan setor sampah, jenis,
/// berat (kg), dan estimasi nilai saldo di branch `fitur-setor` yang terhubung
/// ke Cloud Firestore.
class SetorScreen extends StatelessWidget {
  const SetorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setor Sampah'),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(
                        Icons.recycling_rounded,
                        size: 38,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Halaman Setor Sampah',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Area ini siap dikembangkan pada branch fitur-setor '
                      'untuk fitur pengajuan dan pencatatan setoran sampah '
                      'yang tersimpan di Cloud Firestore.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Chip(
                      avatar: Icon(
                        Icons.account_tree_outlined,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      label: const Text('branch: fitur-setor'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
>>>>>>> 115c237c7d4786b67141fe9f3d9c33cf7bdab5d3
}
