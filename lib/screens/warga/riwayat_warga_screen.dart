import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/warga_bottom_nav.dart';
import 'widgets/warga_transaction_card.dart';

/// Halaman Riwayat Transaksi Warga sesuai referensi `design_ref/riwayat_warga.html`.
class RiwayatWargaScreen extends StatefulWidget {
  const RiwayatWargaScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<WargaNavTab>? onSelectTab;

  @override
  State<RiwayatWargaScreen> createState() => _RiwayatWargaScreenState();
}

class _RiwayatWargaScreenState extends State<RiwayatWargaScreen> {
  String _activeFilter = 'all';

  static const List<({String id, String label})> _filters = [
    (id: 'all', label: 'Semua'),
    (id: 'setoran', label: 'Setoran'),
    (id: 'saldo', label: 'Saldo Masuk'),
    (id: 'tarik', label: 'Penarikan'),
    (id: 'transfer', label: 'Transfer Bank'),
  ];

  static const List<WargaTransactionItem> _transactions = [
    WargaTransactionItem(
      title: 'Setor Kardus',
      subtitle: '17 Des 2026 • Perkiraan 5,0 kg',
      amount: 'Est. Rp 16.000',
      status: 'Menunggu',
      icon: Icons.hourglass_top,
      iconBg: AppColors.warningContainer,
      iconColor: AppColors.onWarningContainer,
      amountColor: AppColors.lightOnSurface,
      badgeBg: AppColors.warningContainer,
      badgeText: AppColors.onWarningContainer,
      filterType: 'setoran',
    ),
    WargaTransactionItem(
      title: 'Saldo Masuk • Plastik & Logam',
      subtitle: '15 Des 2026 • 6,4 kg',
      amount: '+Rp 38.400',
      status: 'Berhasil',
      icon: Icons.south_west,
      iconBg: AppColors.successContainer,
      iconColor: AppColors.onSuccessContainer,
      amountColor: AppColors.lightPrimary,
      badgeBg: AppColors.successContainer,
      badgeText: AppColors.onSuccessContainer,
      filterType: 'saldo',
    ),
    WargaTransactionItem(
      title: 'Transfer Bank BCA',
      subtitle: '12 Des 2026 • 14:20 WIB',
      amount: '-Rp 50.000',
      status: 'Berhasil',
      icon: Icons.account_balance_outlined,
      iconBg: AppColors.lightSurfaceContainerLow,
      iconColor: AppColors.lightOnSurface,
      amountColor: AppColors.lightOnSurface,
      badgeBg: AppColors.successContainer,
      badgeText: AppColors.onSuccessContainer,
      filterType: 'transfer',
    ),
    WargaTransactionItem(
      title: 'Setor Kardus & Kertas',
      subtitle: '08 Des 2026 • 9,5 kg',
      amount: '+Rp 28.700',
      status: 'Berhasil',
      icon: Icons.recycling,
      iconBg: AppColors.successContainer,
      iconColor: AppColors.onSuccessContainer,
      amountColor: AppColors.lightPrimary,
      badgeBg: AppColors.successContainer,
      badgeText: AppColors.onSuccessContainer,
      filterType: 'setoran',
    ),
    WargaTransactionItem(
      title: 'Penarikan Tunai',
      subtitle: '02 Des 2026 • Unit Melati 04',
      amount: '-Rp 86.500',
      status: 'Berhasil',
      icon: Icons.payments_outlined,
      iconBg: AppColors.lightSurfaceContainerLow,
      iconColor: AppColors.lightOnSurface,
      amountColor: AppColors.lightOnSurface,
      badgeBg: AppColors.successContainer,
      badgeText: AppColors.onSuccessContainer,
      filterType: 'tarik',
    ),
    WargaTransactionItem(
      title: 'Transfer Bank Mandiri',
      subtitle: '29 Nov 2026 • Gangguan jaringan',
      amount: 'Rp 40.000',
      status: 'Gagal',
      icon: Icons.error_outline,
      iconBg: AppColors.lightErrorContainer,
      iconColor: AppColors.lightOnErrorContainer,
      amountColor: AppColors.lightOnSurface,
      badgeBg: AppColors.lightErrorContainer,
      badgeText: AppColors.lightOnErrorContainer,
      filterType: 'transfer',
    ),
  ];

  List<WargaTransactionItem> get _filteredTransactions {
    if (_activeFilter == 'all') return _transactions;
    return _transactions
        .where((item) => item.filterType == _activeFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<WargaTransactionItem> items = _filteredTransactions;

    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: widget.showBottomNav
          ? WargaBottomNav(
              activeTab: WargaNavTab.riwayat,
              onTabSelected: widget.onSelectTab,
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.mobileViewportWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.section),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildHeader(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageMargin,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _buildFilterBar(),
                          const SizedBox(height: AppSpacing.gutterLg),
                          Column(
                            children: List<Widget>.generate(items.length, (
                              int index,
                            ) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index < items.length - 1
                                      ? AppSpacing.gutterSm
                                      : 0,
                                ),
                                child: WargaTransactionCard(item: items[index]),
                              );
                            }),
                          ),
                        ],
                      ),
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterXl,
        AppSpacing.pageMargin,
        AppSpacing.gutterMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Riwayat Transaksi',
            style: AppTypography.headlineLg(color: AppColors.lightOnSurface),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            'Pantau seluruh setoran sampah, saldo masuk, penarikan, dan transfer bank.',
            style: AppTypography.bodyMd(color: AppColors.lightOnSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterXs),
      child: Row(
        children: List<Widget>.generate(_filters.length, (int index) {
          final filter = _filters[index];
          final bool isActive = _activeFilter == filter.id;
          return Padding(
            padding: EdgeInsets.only(
              right: index < _filters.length - 1 ? AppSpacing.gutterSm : 0,
            ),
            child: InkWell(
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
            ),
          );
        }),
      ),
    );
  }
}
