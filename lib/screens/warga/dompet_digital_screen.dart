import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/deposit_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'widgets/warga_bottom_nav.dart';
import 'widgets/warga_empty_state.dart';
import 'widgets/warga_transaction_card.dart';

/// Halaman Dompet Digital Warga dengan data saldo & mutasi real-time dari Firestore.
class DompetDigitalScreen extends StatefulWidget {
  const DompetDigitalScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<WargaNavTab>? onSelectTab;

  @override
  State<DompetDigitalScreen> createState() => _DompetDigitalScreenState();
}

class _DompetDigitalScreenState extends State<DompetDigitalScreen> {
  final AuthService _authService = const AuthService();
  final DepositService _depositService = const DepositService();
  bool _isBalanceVisible = true;
  String _activeFilter = 'all';

  static const List<({String id, String label})> _filters = [
    (id: 'all', label: 'Semua'),
    (id: 'in', label: 'Uang Masuk'),
    (id: 'out', label: 'Uang Keluar'),
  ];

  List<WargaTransactionItem> _buildFilteredMutations(
    List<DepositRecord> deposits,
  ) {
    final List<WargaTransactionItem> inMutations = deposits
        .where((item) => item.metodePenerimaan == 'saldo')
        .map(
          (item) => WargaTransactionItem.fromDeposit(
            item,
            isMutationView: true,
          ),
        )
        .toList();

    if (_activeFilter == 'out') {
      return const <WargaTransactionItem>[];
    }
    return inMutations;
  }

  /// Dialog untuk menambah / mengedit Rekening Bank di Firestore (users/{uid})
  void _showBankAccountDialog(
    BuildContext context, {
    String currentBank = '',
    String currentNumber = '',
    String currentOwner = '',
  }) {
    final TextEditingController bankCtrl =
        TextEditingController(text: currentBank);
    final TextEditingController numberCtrl =
        TextEditingController(text: currentNumber);
    final TextEditingController ownerCtrl =
        TextEditingController(text: currentOwner);

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        bool isSaving = false;
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setStateDialog) {
            return AlertDialog(
              title: const Text('Rekening Bank Tersimpan'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: bankCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Bank / E-Wallet (cth: BRI, DANA)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: numberCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Rekening / HP',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: ownerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Pemilik Rekening',
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final User? user = FirebaseAuth.instance.currentUser;
                          if (user == null) return;
                          if (bankCtrl.text.trim().isEmpty ||
                              numberCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Nama bank dan nomor rekening wajib diisi.',
                                ),
                              ),
                            );
                            return;
                          }
                          setStateDialog(() => isSaving = true);
                          try {
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(user.uid)
                                .set(
                              <String, dynamic>{
                                'rekeningBank': <String, String>{
                                  'bank': bankCtrl.text.trim(),
                                  'nomor': numberCtrl.text.trim(),
                                  'atasNama': ownerCtrl.text.trim(),
                                },
                              },
                              SetOptions(merge: true),
                            );
                            if (!context.mounted) return;
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Rekening bank berhasil disimpan.',
                                ),
                              ),
                            );
                          } catch (e) {
                            setStateDialog(() => isSaving = false);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Gagal menyimpan rekening: $e'),
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Dialog untuk Tarik Tunai
  void _showTarikTunaiDialog(BuildContext context, int saldo) {
    final TextEditingController amountCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Tarik Tunai'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Saldo tersedia: ${AppFormatters.formatRupiah(saldo)}',
                style: AppTypography.bodySm(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal Tarik Tunai (Rp)',
                  hintText: 'Contoh: 5000',
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final int? nominal = int.tryParse(amountCtrl.text.trim());
                if (nominal == null || nominal <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Masukkan nominal yang valid.'),
                    ),
                  );
                  return;
                }
                if (nominal > saldo) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nominal melebihi saldo tersedia.'),
                    ),
                  );
                  return;
                }
                final User? user = FirebaseAuth.instance.currentUser;
                if (user == null) return;
                try {
                  final String userName =
                      user.displayName ?? user.email ?? 'Warga EcoBank';

                  // 1. Potong saldo warga
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .set(
                    <String, dynamic>{
                      'saldo': FieldValue.increment(-nominal),
                    },
                    SetOptions(merge: true),
                  );

                  // 2. Catat permintaan ke koleksi 'penarikan' agar muncul di Admin
                  await FirebaseFirestore.instance.collection('penarikan').add(
                    <String, dynamic>{
                      'userId': user.uid,
                      'userName': userName,
                      'jumlah': nominal,
                      'metode': 'tunai',
                      'status': 'Menunggu',
                      'createdAt': FieldValue.serverTimestamp(),
                    },
                  );

                  if (!context.mounted) return;
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Penarikan tunai ${AppFormatters.formatRupiah(nominal)} berhasil diajukan.',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal memproses penarikan: $e')),
                  );
                }
              },
              child: const Text('Tarik Saldo'),
            ),
          ],
        );
      },
    );
  }

  /// Dialog untuk Transfer Bank
  void _showTransferBankDialog(
    BuildContext context,
    int saldo,
    Map<String, dynamic>? savedBank,
  ) {
    final String bankName = (savedBank?['bank'] ?? '').toString();
    final String bankNumber = (savedBank?['nomor'] ?? '').toString();
    final String bankOwner = (savedBank?['atasNama'] ?? '').toString();

    if (bankName.isEmpty || bankNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan simpan Rekening Bank terlebih dahulu sebelum transfer.',
          ),
        ),
      );
      _showBankAccountDialog(context);
      return;
    }

    final TextEditingController amountCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Transfer Bank'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Tujuan: $bankName - $bankNumber'
                '${bankOwner.isNotEmpty ? " ($bankOwner)" : ""}',
                style: AppTypography.bodySm(color: AppColors.lightOnSurface),
              ),
              const SizedBox(height: 4),
              Text(
                'Saldo tersedia: ${AppFormatters.formatRupiah(saldo)}',
                style: AppTypography.bodySm(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal Transfer (Rp)',
                  hintText: 'Contoh: 5000',
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final int? nominal = int.tryParse(amountCtrl.text.trim());
                if (nominal == null || nominal <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Masukkan nominal yang valid.'),
                    ),
                  );
                  return;
                }
                if (nominal > saldo) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nominal melebihi saldo tersedia.'),
                    ),
                  );
                  return;
                }
                final User? user = FirebaseAuth.instance.currentUser;
                if (user == null) return;
                try {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .set(
                    <String, dynamic>{
                      'saldo': FieldValue.increment(-nominal),
                    },
                    SetOptions(merge: true),
                  );
                  if (!context.mounted) return;
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Transfer ${AppFormatters.formatRupiah(nominal)} ke $bankName berhasil.',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal memproses transfer: $e')),
                  );
                }
              },
              child: const Text('Transfer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? userId = _authService.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: widget.showBottomNav
          ? WargaBottomNav(
              activeTab: WargaNavTab.dompet,
              onTabSelected: widget.onSelectTab,
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<UserProfile?>(
          stream: _authService.watchCurrentUserProfile(),
          builder: (
            BuildContext context,
            AsyncSnapshot<UserProfile?> userSnapshot,
          ) {
            final int saldo = userSnapshot.data?.saldo ?? 0;

           return StreamBuilder<DocumentSnapshot>(
              stream: userId == null
                  ? const Stream<DocumentSnapshot>.empty()
                  : FirebaseFirestore.instance
                      .collection('users')
                      .doc(userId)
                      .snapshots(),
              builder: (
                BuildContext context,
                AsyncSnapshot<DocumentSnapshot> docSnap,
              ) {
                final data = docSnap.data?.data() as Map<String, dynamic>?;
                final Map<String, dynamic>? rawBank =
                    data?['rekeningBank'] as Map<String, dynamic>?;

                return StreamBuilder<List<DepositRecord>>(
                  stream: _depositService.watchDeposits(userId: userId),
                  builder: (
                    BuildContext context,
                    AsyncSnapshot<List<DepositRecord>> depositSnapshot,
                  ) {
                    final List<DepositRecord> deposits =
                        depositSnapshot.data ?? const <DepositRecord>[];
                    final int totalUangMasuk = deposits
                        .where((item) => item.metodePenerimaan == 'saldo')
                        .fold<int>(
                          0,
                          (int sum, DepositRecord item) =>
                              sum + item.totalNilai,
                        );

                    return SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppSpacing.mobileViewportWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.section,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                _buildHeader(rawBank),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.pageMargin,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      _buildWalletHeroCard(saldo, rawBank),
                                      const SizedBox(
                                        height: AppSpacing.gutterXl,
                                      ),
                                      _buildSummaryRow(totalUangMasuk),
                                      const SizedBox(
                                        height: AppSpacing.gutterXl,
                                      ),
                                      _buildSavedBankCard(rawBank),
                                      const SizedBox(
                                        height: AppSpacing.gutterXl,
                                      ),
                                      _buildMutationsSection(deposits),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic>? rawBank) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterXl,
        AppSpacing.pageMargin,
        AppSpacing.gutterMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Dompet EcoBank',
                  style: AppTypography.headlineLg(
                    color: AppColors.lightOnSurface,
                  ),
                ),
                Text(
                  'Kelola saldo hasil setoran sampah',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showBankAccountDialog(
                context,
                currentBank: (rawBank?['bank'] ?? '').toString(),
                currentNumber: (rawBank?['nomor'] ?? '').toString(),
                currentOwner: (rawBank?['atasNama'] ?? '').toString(),
              ),
              borderRadius: AppRadius.borderFull,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterSm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightSurfaceContainerLowest,
                  borderRadius: AppRadius.borderFull,
                  border: Border.all(
                    color: AppColors.lightOutlineVariant,
                    width: 1,
                  ),
                  boxShadow: AppShadows.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.credit_card_outlined,
                      size: 18,
                      color: AppColors.lightPrimary,
                    ),
                    const SizedBox(width: AppSpacing.gutterXs),
                    Text(
                      'Rekening',
                      style: AppTypography.labelSm(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletHeroCard(int saldo, Map<String, dynamic>? rawBank) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: const BoxDecoration(
        color: AppColors.lightPrimary,
        borderRadius: AppRadius.borderLg,
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 20,
                    color: AppColors.lightPrimaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Text(
                    'Saldo Tersedia',
                    style: AppTypography.titleMd(
                      color: AppColors.lightOnPrimary,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => setState(() {
                  _isBalanceVisible = !_isBalanceVisible;
                }),
                borderRadius: AppRadius.borderFull,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lightOnPrimary.withValues(alpha: 0.1),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    _isBalanceVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                    color: AppColors.lightOnPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Text(
            _isBalanceVisible ? AppFormatters.formatRupiah(saldo) : 'Rp ••••••',
            style: AppTypography.metricLg(color: AppColors.lightOnPrimary)
                .copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            'Saldo terverifikasi • Bebas biaya admin penarikan tunai',
            style: AppTypography.bodySm(color: AppColors.lightOnPrimary),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _WalletActionButton(
                    icon: Icons.payments_outlined,
                    label: 'Tarik Tunai',
                    backgroundColor: AppColors.lightSurfaceContainerLowest,
                    foregroundColor: AppColors.lightPrimary,
                    onTap: () => _showTarikTunaiDialog(context, saldo),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: _WalletActionButton(
                    icon: Icons.account_balance_outlined,
                    label: 'Transfer Bank',
                    backgroundColor: AppColors.lightPrimaryContainer,
                    foregroundColor: AppColors.lightOnPrimaryContainer,
                    onTap: () =>
                        _showTransferBankDialog(context, saldo, rawBank),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(int totalUangMasuk) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _MutationSummaryCard(
              icon: Icons.south_west,
              iconBg: AppColors.successContainer,
              iconColor: AppColors.onSuccessContainer,
              label: 'Total Uang Masuk',
              amount: AppFormatters.formatRupiah(totalUangMasuk),
              amountColor: AppColors.lightPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          const Expanded(
            child: _MutationSummaryCard(
              icon: Icons.north_east,
              iconBg: AppColors.lightSurfaceContainerLow,
              iconColor: AppColors.lightOnSurface,
              label: 'Total Uang Keluar',
              amount: 'Rp 0',
              amountColor: AppColors.lightOnSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedBankCard(Map<String, dynamic>? rawBank) {
    final String bankName = (rawBank?['bank'] ?? '').toString();
    final String bankNumber = (rawBank?['nomor'] ?? '').toString();
    final String bankOwner = (rawBank?['atasNama'] ?? '').toString();
    final bool hasBank = bankName.isNotEmpty && bankNumber.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showBankAccountDialog(
          context,
          currentBank: bankName,
          currentNumber: bankNumber,
          currentOwner: bankOwner,
        ),
        borderRadius: AppRadius.borderMd,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
            color: AppColors.lightSurfaceContainerLowest,
            borderRadius: AppRadius.borderMd,
            border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.lightPrimaryContainer,
                        borderRadius: AppRadius.borderDefault,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.account_balance_outlined,
                        size: 20,
                        color: AppColors.lightOnPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Rekening Bank Tersimpan',
                            style: AppTypography.titleMd(
                              color: AppColors.lightOnSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            hasBank
                                ? '$bankName • $bankNumber'
                                    '${bankOwner.isNotEmpty ? " ($bankOwner)" : ""}'
                                : 'Belum ada rekening bank tersimpan',
                            style: AppTypography.bodySm(
                              color: AppColors.lightOnSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.lightOnSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMutationsSection(List<DepositRecord> deposits) {
    final List<WargaTransactionItem> items = _buildFilteredMutations(deposits);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Riwayat Mutasi Saldo',
              style: AppTypography.headlineMd(color: AppColors.lightOnSurface),
            ),
            GestureDetector(
              onTap: () => widget.onSelectTab?.call(WargaNavTab.riwayat),
              child: Text(
                'Semua',
                style: AppTypography.labelSm(color: AppColors.lightPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        Wrap(
          spacing: AppSpacing.gutterSm,
          runSpacing: AppSpacing.gutterSm,
          children: _filters.map((filter) {
            final bool isActive = _activeFilter == filter.id;
            return InkWell(
              onTap: () => setState(() {
                _activeFilter = filter.id;
              }),
              borderRadius: AppRadius.borderFull,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.lightPrimary
                      : AppColors.lightSurfaceContainerLowest,
                  borderRadius: AppRadius.borderFull,
                  border: isActive
                      ? null
                      : Border.all(
                          color: AppColors.lightOutlineVariant,
                          width: 1,
                        ),
                ),
                child: Text(
                  filter.label,
                  style: AppTypography.labelSm(
                    color: isActive
                        ? AppColors.lightOnPrimary
                        : AppColors.lightOnSurface,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (items.isEmpty)
          const WargaEmptyState(
            icon: Icons.account_balance_wallet_outlined,
            message: 'Belum ada mutasi saldo',
            subtitle:
                'Mutasi akan muncul otomatis setelah Anda menyetor sampah ke saldo.',
          )
        else
          Column(
            children: List<Widget>.generate(items.length, (int index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < items.length - 1 ? AppSpacing.gutterSm : 0,
                ),
                child: WargaTransactionCard(item: items[index]),
              );
            }),
          ),
      ],
    );
  }
}

class _WalletActionButton extends StatelessWidget {
  const _WalletActionButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: AppRadius.borderDefault,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderDefault,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 18, color: foregroundColor),
              const SizedBox(width: AppSpacing.gutterXs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLg(color: foregroundColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MutationSummaryCard extends StatelessWidget {
  const _MutationSummaryCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.amount,
    required this.amountColor,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String amount;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: AppRadius.borderDefault,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            amount,
            style: AppTypography.metricMd(color: amountColor).copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}