import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/deposit_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'widgets/warga_bottom_nav.dart';
import 'widgets/warga_empty_state.dart';
import 'widgets/warga_transaction_card.dart';

/// Halaman Dashboard Warga EcoBank dengan data real-time dari Cloud Firestore.
class DashboardWargaScreen extends StatefulWidget {
  const DashboardWargaScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<WargaNavTab>? onSelectTab;

  @override
  State<DashboardWargaScreen> createState() => _DashboardWargaScreenState();
}

class _DashboardWargaScreenState extends State<DashboardWargaScreen> {
  final AuthService _authService = const AuthService();
  final DepositService _depositService = const DepositService();
  bool _isBalanceVisible = true;

  static const List<({String name, String price, IconData icon})> _wastePrices =
      <({String name, String price, IconData icon})>[
    (
      name: 'Plastik',
      price: 'Rp 3.500/kg',
      icon: Icons.local_drink_outlined,
    ),
    (
      name: 'Kardus',
      price: 'Rp 3.200/kg',
      icon: Icons.inventory_2_outlined,
    ),
    (
      name: 'Kertas',
      price: 'Rp 2.800/kg',
      icon: Icons.description_outlined,
    ),
    (
      name: 'Logam',
      price: 'Rp 14.500/kg',
      icon: Icons.hardware_outlined,
    ),
  ];

  void _toggleBalance() {
    setState(() {
      _isBalanceVisible = !_isBalanceVisible;
    });
  }

  String _greetingByTime() {
    final int hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi,';
    if (hour < 15) return 'Selamat siang,';
    if (hour < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

  void _showNotificationsSheet(
    BuildContext context,
    List<DepositRecord> deposits,
  ) {
    final List<DepositRecord> recent = deposits.take(5).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.lightSurfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.gutterMd,
              AppSpacing.pageMargin,
              AppSpacing.gutterXl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.lightOutlineVariant,
                      borderRadius: AppRadius.borderFull,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Notifikasi',
                      style: AppTypography.headlineMd(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                if (recent.isEmpty)
                  const WargaEmptyState(
                    icon: Icons.notifications_none_outlined,
                    message: 'Belum ada notifikasi',
                    subtitle:
                        'Aktivitas setoran dan mutasi saldo Anda akan muncul di sini.',
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: recent.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.gutterSm),
                      itemBuilder: (BuildContext ctx, int index) {
                        return WargaTransactionCard(
                          item: WargaTransactionItem.fromDeposit(recent[index]),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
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
              activeTab: WargaNavTab.beranda,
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
            final UserProfile? profile = userSnapshot.data;
            final String displayName =
                profile?.nama ??
                _authService.currentUser?.displayName ??
                _authService.currentUser?.email ??
                'Warga EcoBank';
            final int saldo = profile?.saldo ?? 0;

            return StreamBuilder<List<DepositRecord>>(
              stream: _depositService.watchDeposits(userId: userId),
              builder: (
                BuildContext context,
                AsyncSnapshot<List<DepositRecord>> depositSnapshot,
              ) {
                final List<DepositRecord> deposits =
                    depositSnapshot.data ?? const <DepositRecord>[];

                return SingleChildScrollView(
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
                            _buildHeader(displayName, deposits),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.pageMargin,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _buildBalanceCard(saldo),
                                  const SizedBox(height: AppSpacing.gutterXl),
                                  _buildSummaryStats(deposits),
                                  const SizedBox(height: AppSpacing.gutterXl),
                                  _buildLatestPrices(),
                                  const SizedBox(height: AppSpacing.gutterXl),
                                  _buildRecentTransactions(
                                    deposits,
                                    isLoading:
                                        depositSnapshot.connectionState ==
                                        ConnectionState.waiting,
                                  ),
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
        ),
      ),
    );
  }

  Widget _buildHeader(String displayName, List<DepositRecord> deposits) {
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
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lightPrimaryContainer,
                    border: Border.all(
                      color: AppColors.lightOutlineVariant,
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    AppFormatters.initials(displayName),
                    style: AppTypography.labelLg(
                      color: AppColors.lightOnPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _greetingByTime(),
                        style: AppTypography.bodySm(
                          color: AppColors.lightOnSurfaceVariant,
                        ),
                      ),
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineMd(
                          color: AppColors.lightOnSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightSurfaceContainerLowest,
              border: Border.all(
                color: AppColors.lightOutlineVariant,
                width: 1,
              ),
              boxShadow: AppShadows.sm,
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: IconButton(
                onPressed: () => _showNotificationsSheet(context, deposits),
                padding: EdgeInsets.zero,
                tooltip: 'Notifikasi',
                icon: const Icon(
                  Icons.notifications_outlined,
                  size: 20,
                  color: AppColors.lightOnSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(int saldo) {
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
                    'Saldo EcoBank',
                    style: AppTypography.titleMd(
                      color: AppColors.lightOnPrimary,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: _toggleBalance,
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
                .copyWith(fontFeatures: const <FontFeature>[
              FontFeature.tabularFigures(),
            ]),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            'Saldo terverifikasi • Siap ditarik atau ditransfer',
            style: AppTypography.bodySm(color: AppColors.lightOnPrimary),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _BalanceActionButton(
                    icon: Icons.recycling,
                    label: 'Setor Sampah',
                    backgroundColor: AppColors.lightSurfaceContainerLowest,
                    foregroundColor: AppColors.lightPrimary,
                    onTap: () => widget.onSelectTab?.call(WargaNavTab.setor),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: _BalanceActionButton(
                    icon: Icons.payments_outlined,
                    label: 'Tarik Tunai',
                    backgroundColor: AppColors.lightPrimaryContainer,
                    foregroundColor: AppColors.lightOnPrimaryContainer,
                    onTap: () => widget.onSelectTab?.call(WargaNavTab.dompet),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: _BalanceActionButton(
                    icon: Icons.account_balance_outlined,
                    label: 'Transfer Bank',
                    backgroundColor: AppColors.lightPrimaryContainer,
                    foregroundColor: AppColors.lightOnPrimaryContainer,
                    onTap: () => widget.onSelectTab?.call(WargaNavTab.dompet),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStats(List<DepositRecord> deposits) {
    final double totalKg = deposits.fold<double>(
      0.0,
      (double sum, DepositRecord item) => sum + item.beratKg,
    );
    final int totalIncome = deposits.fold<int>(
      0,
      (int sum, DepositRecord item) => sum + item.totalNilai,
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _StatCard(
              label: 'Total Sampah',
              value: '${AppFormatters.formatWeight(totalKg)} kg',
              valueStyle: AppTypography.metricMd(color: AppColors.lightPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _StatCard(
              label: 'Transaksi',
              value: '${deposits.length} kali',
              valueStyle:
                  AppTypography.metricMd(color: AppColors.lightOnSurface),
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _StatCard(
              label: 'Pendapatan',
              value: AppFormatters.formatRupiah(totalIncome),
              valueStyle:
                  AppTypography.metricSm(color: AppColors.lightOnSurface),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestPrices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                'Harga Sampah Terbaru',
                style: AppTypography.headlineMd(color: AppColors.lightOnSurface),
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            GestureDetector(
              onTap: () => widget.onSelectTab?.call(WargaNavTab.setor),
              child: Text(
                'Lihat semua',
                style: AppTypography.labelSm(color: AppColors.lightPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: _PriceTile(item: _wastePrices[0])),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(child: _PriceTile(item: _wastePrices[1])),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterSm),
            Row(
              children: <Widget>[
                Expanded(child: _PriceTile(item: _wastePrices[2])),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(child: _PriceTile(item: _wastePrices[3])),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentTransactions(
    List<DepositRecord> deposits, {
    required bool isLoading,
  }) {
    final List<DepositRecord> recent = deposits.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                'Transaksi Terakhir',
                style: AppTypography.headlineMd(color: AppColors.lightOnSurface),
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            GestureDetector(
              onTap: () => widget.onSelectTab?.call(WargaNavTab.riwayat),
              child: Text(
                'Selengkapnya',
                style: AppTypography.labelSm(color: AppColors.lightPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (isLoading && deposits.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.gutterLg),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.lightPrimary),
            ),
          )
        else if (recent.isEmpty)
          const WargaEmptyState(
            message: 'Belum ada setoran sampah',
            subtitle:
                'Ajukan setoran sampah pertama Anda untuk mulai menabung di EcoBank.',
          )
        else
          Column(
            children: List<Widget>.generate(recent.length, (int index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < recent.length - 1 ? AppSpacing.gutterSm : 0,
                ),
                child: WargaTransactionCard(
                  item: WargaTransactionItem.fromDeposit(recent[index]),
                ),
              );
            }),
          ),
      ],
    );
  }
}

class _BalanceActionButton extends StatelessWidget {
  const _BalanceActionButton({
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
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.gutterMd,
            horizontal: AppSpacing.gutterXs,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 20, color: foregroundColor),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSm(color: foregroundColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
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
          Text(
            label,
            style: AppTypography.bodySm(color: AppColors.lightOnSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            value,
            style: valueStyle.copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceTile extends StatelessWidget {
  const _PriceTile({required this.item});

  final ({String name, String price, IconData icon}) item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.lightPrimaryContainer,
              borderRadius: AppRadius.borderDefault,
            ),
            alignment: Alignment.center,
            child: Icon(
              item.icon,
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
                  item.name,
                  style: AppTypography.titleMd(color: AppColors.lightOnSurface),
                ),
                Text(
                  item.price,
                  style: AppTypography.metricSm(
                    color: AppColors.lightPrimary,
                  ).copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}