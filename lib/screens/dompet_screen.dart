import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DompetScreen extends StatefulWidget {
  const DompetScreen({super.key});

  @override
  State<DompetScreen> createState() => _DompetScreenState();
}

class _DompetScreenState extends State<DompetScreen> {
  static const Color _primaryGreen = Color(0xFF1B5E20);
  static const Color _accentGreen = Color(0xFF2E7D32);
  static const Color _softGreen = Color(0xFFE8F5E9);
  static const Color _bgColor = Color(0xFFF4F7F4);
  static const Color _borderColor = Color(0xFFDDE7DD);
  static const Color _textMuted = Color(0xFF5F6E61);

  static const List<String> _metodeList = [
    'DANA',
    'GoPay',
    'OVO',
    'ShopeePay',
    'BCA',
    'BRI',
    'BNI',
    'Mandiri',
  ];

  static const Set<String> _eWalletMetode = {
    'DANA',
    'GoPay',
    'OVO',
    'ShopeePay',
  };

  static const List<int> _quickNominals = [10000, 25000, 50000];

  static const List<String> _bulanIndo = [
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

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey _withdrawSectionKey = GlobalKey();
  final TextEditingController _nominalController = TextEditingController();
  final TextEditingController _nomorTujuanController = TextEditingController();
  final FocusNode _nominalFocusNode = FocusNode();

  late final Stream<User?> _authStream;
  String? _cachedUid;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _userStream;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _penarikanStream;

  String? _selectedMetode;
  bool _isSubmitting = false;
  int _formResetCounter = 0;

  @override
  void initState() {
    super.initState();
    _authStream = FirebaseAuth.instance.authStateChanges();
  }

  void _ensureUserStreams(String uid) {
    if (_cachedUid == uid && _userStream != null && _penarikanStream != null) {
      return;
    }
    _cachedUid = uid;
    final firestore = FirebaseFirestore.instance;
    _userStream = firestore.collection('users').doc(uid).snapshots();
    _penarikanStream = firestore
        .collection('penarikan')
        .where('uid', isEqualTo: uid)
        .snapshots();
  }

  void _setNominalText(String text) {
    _nominalController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  void dispose() {
    _nominalController.dispose();
    _nomorTujuanController.dispose();
    _nominalFocusNode.dispose();
    super.dispose();
  }

  void _scrollToWithdrawForm() {
    final targetContext = _withdrawSectionKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
    _nominalFocusNode.requestFocus();
  }

  void _resetForm() {
    FocusScope.of(context).unfocus();
    _formKey.currentState?.reset();
    _nominalController.clear();
    _nomorTujuanController.clear();
    setState(() {
      _selectedMetode = null;
      _formResetCounter++;
    });
  }

  int? _parseNominal(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }

  double _extractSaldo(DocumentSnapshot<Map<String, dynamic>>? snapshot) {
    final data = snapshot?.data();
    final rawSaldo = data?['saldo'];
    if (rawSaldo is num && rawSaldo.isFinite) {
      return rawSaldo.toDouble();
    }
    return 0;
  }

  Future<void> _submitPenarikan({
    required User user,
    required double currentSaldo,
  }) async {
    FocusScope.of(context).unfocus();

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _selectedMetode == null) return;

    final nominal = _parseNominal(_nominalController.text);
    if (nominal == null || nominal <= 0) {
      _showSnackBar('Masukkan nominal penarikan yang valid.', isError: true);
      return;
    }

    if (nominal > currentSaldo) {
      _showSnackBar(
        'Saldo tidak mencukupi. Saldo tersedia: ${_formatRupiah(currentSaldo)}.',
        isError: true,
      );
      return;
    }

    final metode = _selectedMetode!;
    final nomorTujuan = _nomorTujuanController.text.trim();

    final confirmed = await _confirmPenarikanDialog(
      nominal: nominal,
      metode: metode,
      nomorTujuan: nomorTujuan,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);

    try {
      final firestore = FirebaseFirestore.instance;
      final userRef = firestore.collection('users').doc(user.uid);
      final penarikanRef = firestore.collection('penarikan').doc();

      await firestore.runTransaction((transaction) async {
        final userSnap = await transaction.get(userRef);
        if (!userSnap.exists) {
          throw _InsufficientBalanceException(
            'Data saldo pengguna belum ditemukan.',
          );
        }

        final rawSaldo = userSnap.data()?['saldo'];
        final latestSaldo =
            (rawSaldo is num && rawSaldo.isFinite) ? rawSaldo.toDouble() : 0.0;

        if (latestSaldo < nominal) {
          throw _InsufficientBalanceException(
            'Saldo tidak mencukupi. Saldo tersedia: ${_formatRupiah(latestSaldo)}.',
          );
        }

        transaction.set(penarikanRef, {
          'uid': user.uid,
          'nominal': nominal,
          'metode': metode,
          'nomorTujuan': nomorTujuan,
          'status': 'Menunggu',
          'tanggal': FieldValue.serverTimestamp(),
        });

        transaction.update(userRef, {
          'saldo': FieldValue.increment(-nominal),
        });
      });

      if (!mounted) return;
      _resetForm();
      _showSnackBar(
        'Permintaan tarik saldo ${_formatRupiah(nominal)} ke $metode berhasil diajukan!',
      );
    } on _InsufficientBalanceException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message, isError: true);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      _showSnackBar(
        e.message ?? 'Gagal memproses penarikan saldo. Coba lagi.',
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Terjadi kesalahan saat memproses penarikan. Silakan coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<bool> _confirmPenarikanDialog({
    required int nominal,
    required String metode,
    required String nomorTujuan,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Konfirmasi Penarikan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogRow('Nominal', _formatRupiah(nominal), highlight: true),
              const SizedBox(height: 8),
              _dialogRow('Metode', metode),
              const SizedBox(height: 8),
              _dialogRow(
                _eWalletMetode.contains(metode) ? 'No. E-Wallet' : 'No. Rekening',
                nomorTujuan,
              ),
              const SizedBox(height: 12),
              const Text(
                'Saldo akan langsung dikurangi dan pengajuan berstatus "Menunggu" hingga diproses.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: _textMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Konfirmasi'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Widget _dialogRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: _textMuted),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: highlight ? 15 : 13.5,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
              color: highlight ? _primaryGreen : const Color(0xFF1F2A20),
            ),
          ),
        ),
      ],
    );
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
          'Dompet Digital',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: _primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: StreamBuilder<User?>(
          stream: _authStream,
          builder: (context, authSnapshot) {
            if (authSnapshot.connectionState == ConnectionState.waiting &&
                FirebaseAuth.instance.currentUser == null) {
              return const Center(
                child: CircularProgressIndicator(color: _primaryGreen),
              );
            }

            final user = authSnapshot.data ?? FirebaseAuth.instance.currentUser;
            if (user == null) {
              return _buildUnauthenticatedState();
            }

            return _buildAuthenticatedBody(user);
          },
        ),
      ),
    );
  }

  Widget _buildUnauthenticatedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _softGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                size: 36,
                color: _primaryGreen,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum Masuk',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2A20),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Silakan login untuk melihat saldo tabungan sampah dan melakukan penarikan saldo.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: _textMuted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthenticatedBody(User user) {
    _ensureUserStreams(user.uid);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _userStream,
      builder: (context, userSnapshot) {
        final currentSaldo = _extractSaldo(userSnapshot.data);
        final isSaldoLoading =
            userSnapshot.connectionState == ConnectionState.waiting &&
                !userSnapshot.hasData;
        final saldoError = userSnapshot.hasError;

        final userData = userSnapshot.data?.data();
        final displayName = (userData?['nama'] ??
                userData?['name'] ??
                user.displayName ??
                user.email ??
                '')
            .toString()
            .trim();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _penarikanStream,
          builder: (context, penarikanSnapshot) {
            final docs = List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
              penarikanSnapshot.data?.docs ?? const [],
            );

            docs.sort((a, b) {
              final ta = a.data()['tanggal'];
              final tb = b.data()['tanggal'];
              if (ta == null && tb == null) return 0;
              if (ta == null) return -1;
              if (tb == null) return 1;
              if (ta is Timestamp && tb is Timestamp) {
                return tb.compareTo(ta);
              }
              return 0;
            });

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSaldoCard(
                    currentSaldo: currentSaldo,
                    isLoading: isSaldoLoading,
                    hasError: saldoError,
                    displayName: displayName,
                  ),
                  const SizedBox(height: 14),
                  _buildSummaryStrip(docs),
                  const SizedBox(height: 18),
                  Container(
                    key: _withdrawSectionKey,
                    child: _buildWithdrawFormCard(
                      user: user,
                      currentSaldo: currentSaldo,
                      isSaldoLoading: isSaldoLoading,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildRiwayatSection(
                    snapshot: penarikanSnapshot,
                    docs: docs,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSaldoCard({
    required double currentSaldo,
    required bool isLoading,
    required bool hasError,
    required String displayName,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primaryGreen, Color(0xFF388E3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _primaryGreen.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Saldo Tabungan Sampah',
                  style: TextStyle(
                    color: Color(0xFFE0F2E1),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 7, color: Color(0xFFA5D6A7)),
                    SizedBox(width: 5),
                    Text(
                      'Real-time',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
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
            const Text(
              'Gagal memuat saldo',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            Text(
              _formatRupiah(currentSaldo),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  displayName.isNotEmpty ? displayName : 'Akun EcoBank',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFD7ECD8),
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _scrollToWithdrawForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _primaryGreen,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.arrow_upward_rounded, size: 17),
                label: const Text(
                  'Tarik Saldo',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStrip(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    var pendingCount = 0;
    var totalDitarik = 0;

    for (final doc in docs) {
      final data = doc.data();
      final status = (data['status'] ?? '').toString().toLowerCase();
      final rawNominal = data['nominal'];
      final nominal = rawNominal is num ? rawNominal.round() : 0;

      if (status == 'menunggu') {
        pendingCount++;
      } else if (status == 'berhasil' ||
          status == 'selesai' ||
          status == 'disetujui') {
        totalDitarik += nominal;
      }
    }

    return Row(
      children: [
        Expanded(
          child: _summaryTile(
            icon: Icons.hourglass_top_rounded,
            iconColor: const Color(0xFFEF6C00),
            iconBg: const Color(0xFFFFF3E0),
            label: 'Menunggu',
            value: '$pendingCount pengajuan',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryTile(
            icon: Icons.check_circle_outline,
            iconColor: _accentGreen,
            iconBg: _softGreen,
            label: 'Total Berhasil',
            value: _formatRupiah(totalDitarik),
          ),
        ),
      ],
    );
  }

  Widget _summaryTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11.5, color: _textMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2A20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawFormCard({
    required User user,
    required double currentSaldo,
    required bool isSaldoLoading,
  }) {
    final isEWallet =
        _selectedMetode != null && _eWalletMetode.contains(_selectedMetode);
    final nomorLabel = _selectedMetode == null
        ? 'Nomor Rekening / E-Wallet'
        : isEWallet
            ? 'Nomor HP $_selectedMetode'
            : 'Nomor Rekening $_selectedMetode';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.payments_outlined,
                  color: _primaryGreen,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Tarik Saldo',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2A20),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _isSubmitting ? null : _resetForm,
                  child: const Text(
                    'Reset',
                    style: TextStyle(color: _accentGreen),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Nominal Penarikan (Rp)',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2A20),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nominalController,
              focusNode: _nominalFocusNode,
              enabled: !_isSubmitting,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _inputDecoration(
                hintText: 'Contoh: 25000',
                prefixIcon: Icons.money_outlined,
                prefixText: 'Rp ',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Masukkan nominal penarikan';
                }
                final nominal = _parseNominal(value);
                if (nominal == null || nominal <= 0) {
                  return 'Nominal harus lebih dari Rp 0';
                }
                if (!isSaldoLoading && nominal > currentSaldo) {
                  return 'Saldo tidak cukup (${_formatRupiah(currentSaldo)})';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ..._quickNominals.map((amount) {
                  final canUse = currentSaldo >= amount && !_isSubmitting;
                  return ActionChip(
                    label: Text(
                      _formatRupiah(amount),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: canUse ? _primaryGreen : const Color(0xFF9AA89B),
                      ),
                    ),
                    backgroundColor:
                        canUse ? _softGreen : const Color(0xFFF2F4F2),
                    side: BorderSide(
                      color: canUse ? const Color(0xFFC8E6C9) : _borderColor,
                    ),
                    onPressed: canUse
                        ? () => _setNominalText(amount.toString())
                        : null,
                  );
                }),
                ActionChip(
                  label: Text(
                    'Tarik Semua',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: (currentSaldo >= 1 && !_isSubmitting)
                          ? _primaryGreen
                          : const Color(0xFF9AA89B),
                    ),
                  ),
                  backgroundColor: (currentSaldo >= 1 && !_isSubmitting)
                      ? _softGreen
                      : const Color(0xFFF2F4F2),
                  side: BorderSide(
                    color: (currentSaldo >= 1 && !_isSubmitting)
                        ? const Color(0xFFC8E6C9)
                        : _borderColor,
                  ),
                  onPressed: (currentSaldo >= 1 && !_isSubmitting)
                      ? () => _setNominalText(currentSaldo.floor().toString())
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Metode Penarikan',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2A20),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('metode_$_formResetCounter'),
              initialValue: _selectedMetode,
              isExpanded: true,
              decoration: _inputDecoration(
                hintText: 'Pilih bank atau e-wallet',
                prefixIcon: Icons.account_balance_outlined,
              ),
              items: _metodeList.map((metode) {
                final isEw = _eWalletMetode.contains(metode);
                return DropdownMenuItem<String>(
                  value: metode,
                  child: Row(
                    children: [
                      Icon(
                        isEw
                            ? Icons.phone_android_outlined
                            : Icons.account_balance_outlined,
                        size: 18,
                        color: _accentGreen,
                      ),
                      const SizedBox(width: 8),
                      Text(metode),
                      const Spacer(),
                      Text(
                        isEw ? 'E-Wallet' : 'Bank',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: _textMuted,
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
                        _selectedMetode = value;
                      });
                    },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Pilih metode penarikan';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              nomorLabel,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2A20),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nomorTujuanController,
              enabled: !_isSubmitting,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _inputDecoration(
                hintText: isEWallet ? 'Contoh: 081234567890' : 'Contoh: 1234567890',
                prefixIcon: isEWallet
                    ? Icons.phone_android_outlined
                    : Icons.credit_card_outlined,
              ),
              validator: (value) {
                final cleaned = value?.trim() ?? '';
                if (cleaned.isEmpty) {
                  return 'Masukkan nomor rekening / e-wallet';
                }
                if (cleaned.length < 8) {
                  return 'Nomor tujuan minimal 8 digit';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: (_isSubmitting || isSaldoLoading)
                    ? null
                    : () => _submitPenarikan(
                          user: user,
                          currentSaldo: currentSaldo,
                        ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _primaryGreen.withValues(alpha: 0.55),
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
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  _isSubmitting ? 'Memproses...' : 'Ajukan Penarikan',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiwayatSection({
    required AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Riwayat Penarikan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2A20),
                ),
              ),
            ),
            if (docs.isNotEmpty)
              Text(
                '${docs.length} transaksi',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderColor),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: _primaryGreen),
            ),
          )
        else if (snapshot.hasError)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFCDD2)),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Color(0xFFC62828),
                  size: 32,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Gagal memuat riwayat penarikan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF1F2A20),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => setState(() {}),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          )
        else if (docs.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderColor),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 40,
                  color: Color(0xFF9AA89B),
                ),
                SizedBox(height: 10),
                Text(
                  'Belum ada riwayat penarikan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2A20),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pengajuan tarik saldo Anda akan tampil di sini secara real-time.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: _textMuted),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _buildRiwayatItem(docs[index].data()),
          ),
      ],
    );
  }

  Widget _buildRiwayatItem(Map<String, dynamic> data) {
    final metode = (data['metode'] ?? '-').toString();
    final nomorTujuan = (data['nomorTujuan'] ?? '-').toString();
    final status = (data['status'] ?? 'Menunggu').toString();
    final rawNominal = data['nominal'];
    final nominal = rawNominal is num ? rawNominal.round() : 0;
    final rawTanggal = data['tanggal'];
    final tanggalText =
        rawTanggal is Timestamp ? _formatTanggal(rawTanggal.toDate()) : 'Baru saja';

    final statusStyle = _statusStyle(status);
    final isEw = _eWalletMetode.contains(metode);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _softGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isEw
                  ? Icons.phone_android_outlined
                  : Icons.account_balance_outlined,
              color: _primaryGreen,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metode,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2A20),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  nomorTujuan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: _textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  tanggalText,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF839285),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '- ${_formatRupiah(nominal)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFC62828),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: statusStyle.bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusStyle.textColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _StatusStyle _statusStyle(String status) {
    switch (status.toLowerCase()) {
      case 'berhasil':
      case 'selesai':
      case 'disetujui':
        return const _StatusStyle(
          bgColor: Color(0xFFE8F5E9),
          textColor: Color(0xFF1B5E20),
        );
      case 'ditolak':
      case 'gagal':
        return const _StatusStyle(
          bgColor: Color(0xFFFFEBEE),
          textColor: Color(0xFFC62828),
        );
      case 'menunggu':
      case 'diproses':
        return const _StatusStyle(
          bgColor: Color(0xFFFFF3E0),
          textColor: Color(0xFFE65100),
        );
      default:
        return const _StatusStyle(
          bgColor: Color(0xFFECEFF1),
          textColor: Color(0xFF455A64),
        );
    }
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF96A598), fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: _accentGreen, size: 20),
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        color: _primaryGreen,
        fontWeight: FontWeight.w700,
        fontSize: 14.5,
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

  String _formatTanggal(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = _bulanIndo[local.month - 1];
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day $month $year, $hour:$minute';
  }
}

class _StatusStyle {
  const _StatusStyle({
    required this.bgColor,
    required this.textColor,
  });

  final Color bgColor;
  final Color textColor;
}

class _InsufficientBalanceException implements Exception {
  const _InsufficientBalanceException(this.message);

  final String message;
}
