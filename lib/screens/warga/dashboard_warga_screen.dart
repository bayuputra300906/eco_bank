import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/warga_bottom_nav.dart';
import 'widgets/warga_transaction_card.dart';

/// Halaman Dashboard Warga EcoBank sesuai referensi `design_ref/dashboard_warga.html`.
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

  static const List<WargaTransactionItem> _recentTransactions = [
    WargaTransactionItem(
      title: 'Setor Kardus',
      subtitle: 'Hari ini • Perkiraan 5,0 kg',
      amount: 'Est. Rp 16.000',
      status: 'Menunggu',
      icon: Icons.hourglass_top,
      iconBg: AppColors.warningContainer,
      iconColor: AppColors.onWarningContainer,
      amountColor: AppColors.lightOnSurface,
      badgeBg: AppColors.warningContainer,
      badgeText: AppColors.onWarningContainer,
    ),
    WargaTransactionItem(
      title: 'Setor Plastik & Logam',
      subtitle: '15 Des 2026 • 6,4 kg',
      amount: '+Rp 38.400',
      status: 'Berhasil',
      icon: Icons.recycling,
      iconBg: AppColors.successContainer,
      iconColor: AppColors.onSuccessContainer,
      amountColor: AppColors.lightPrimary,
      badgeBg: AppColors.successContainer,
      badgeText: AppColors.onSuccessContainer,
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
    ),
  ];

  void _toggleBalance() {
    setState(() {
      _isBalanceVisible = !_isBalanceVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                          _buildBalanceCard(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildSummaryStats(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildLatestPrices(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildRecentTransactions(),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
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
                  'BS',
                  style: AppTypography.labelLg(
                    color: AppColors.lightOnPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Selamat siang,',
                    style: AppTypography.bodySm(
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Budi Santoso',
                    style: AppTypography.headlineMd(
                      color: AppColors.lightOnSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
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
                child: IconButton(
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  tooltip: 'Notifikasi',
                  icon: const Icon(
                    Icons.notifications_outlined,
                    size: 20,
                    color: AppColors.lightOnSurface,
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lightError,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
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
            _isBalanceVisible ? 'Rp 245.500' : 'Rp ••••••',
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

  Widget _buildSummaryStats() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _StatCard(
              label: 'Total Sampah',
              value: '42,5 kg',
              valueStyle: AppTypography.metricMd(color: AppColors.lightPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _StatCard(
              label: 'Transaksi',
              value: '14 kali',
              valueStyle:
                  AppTypography.metricMd(color: AppColors.lightOnSurface),
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _StatCard(
              label: 'Pendapatan',
              value: 'Rp 382.000',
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

  Widget _buildRecentTransactions() {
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
        Column(
          children: List<Widget>.generate(_recentTransactions.length, (index) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < _recentTransactions.length - 1
                    ? AppSpacing.gutterSm
                    : 0,
              ),
              child: WargaTransactionCard(item: _recentTransactions[index]),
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
