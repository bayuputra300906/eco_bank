import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/deposit_service.dart';
import '../../theme/app_theme.dart';
import 'widgets/warga_bottom_nav.dart';
import 'widgets/warga_empty_state.dart';
import 'widgets/warga_transaction_card.dart';

/// Halaman Riwayat Transaksi Warga yang terhubung real-time ke Cloud Firestore.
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
  final AuthService _authService = const AuthService();
  final DepositService _depositService = const DepositService();
  String _activeFilter = 'all';

  static const List<({String id, String label})> _filters = [
    (id: 'all', label: 'Semua'),
    (id: 'setoran', label: 'Setoran'),
    (id: 'saldo', label: 'Saldo Masuk'),
    (id: 'tarik', label: 'Penarikan'),
    (id: 'transfer', label: 'Transfer Bank'),
  ];

  List<WargaTransactionItem> _filterItems(List<DepositRecord> deposits) {
    final List<WargaTransactionItem> mapped = deposits
        .map((deposit) => WargaTransactionItem.fromDeposit(deposit))
        .toList();

    if (_activeFilter == 'all') return mapped;
    if (_activeFilter == 'setoran') return mapped;
    return mapped.where((item) => item.filterType == _activeFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final String? userId = _authService.currentUser?.uid;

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
                          StreamBuilder<List<DepositRecord>>(
                            stream: _depositService.watchDeposits(
                              userId: userId,
                            ),
                            builder: (
                              BuildContext context,
                              AsyncSnapshot<List<DepositRecord>> snapshot,
                            ) {
                              if (snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  !snapshot.hasData) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: AppSpacing.section,
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.lightPrimary,
                                    ),
                                  ),
                                );
                              }

                              final items = _filterItems(
                                snapshot.data ?? const <DepositRecord>[],
                              );
                              if (items.isEmpty) {
                                return const WargaEmptyState(
                                  message: 'Belum ada setoran sampah',
                                  subtitle:
                                      'Semua setoran dan transaksi Anda akan tercatat secara otomatis di sini.',
                                );
                              }

                              return Column(
                                children: List<Widget>.generate(items.length, (
                                  int index,
                                ) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: index < items.length - 1
                                          ? AppSpacing.gutterSm
                                          : 0,
                                    ),
                                    child: WargaTransactionCard(
                                      item: items[index],
                                    ),
                                  );
                                }),
                              );
                            },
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
