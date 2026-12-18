import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/warga_bottom_nav.dart';
import 'widgets/warga_transaction_card.dart';

/// Halaman Dompet Digital Warga sesuai referensi `design_ref/dompet_digital.html`.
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
  bool _isBalanceVisible = true;
  String _activeFilter = 'all';

  static const List<({String id, String label})> _filters = [
    (id: 'all', label: 'Semua'),
    (id: 'in', label: 'Uang Masuk'),
    (id: 'out', label: 'Uang Keluar'),
  ];

  static const List<WargaTransactionItem> _mutations = [
    WargaTransactionItem(
      title: 'Setor Plastik & Logam',
      subtitle: '15 Des 2026 • Saldo masuk',
      amount: '+Rp 38.400',
      status: 'Berhasil',
      icon: Icons.south_west,
      iconBg: AppColors.successContainer,
      iconColor: AppColors.onSuccessContainer,
      amountColor: AppColors.lightPrimary,
      badgeBg: AppColors.successContainer,
      badgeText: AppColors.onSuccessContainer,
      filterType: 'in',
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
      filterType: 'out',
    ),
    WargaTransactionItem(
      title: 'Setor Kardus & Kertas',
      subtitle: '08 Des 2026 • Saldo masuk',
      amount: '+Rp 28.700',
      status: 'Berhasil',
      icon: Icons.south_west,
      iconBg: AppColors.successContainer,
      iconColor: AppColors.onSuccessContainer,
      amountColor: AppColors.lightPrimary,
      badgeBg: AppColors.successContainer,
      badgeText: AppColors.onSuccessContainer,
      filterType: 'in',
    ),
    WargaTransactionItem(
      title: 'Tarik Tunai',
      subtitle: '02 Des 2026 • Unit Melati 04',
      amount: '-Rp 86.500',
      status: 'Berhasil',
      icon: Icons.payments_outlined,
      iconBg: AppColors.lightSurfaceContainerLow,
      iconColor: AppColors.lightOnSurface,
      amountColor: AppColors.lightOnSurface,
      badgeBg: AppColors.successContainer,
      badgeText: AppColors.onSuccessContainer,
      filterType: 'out',
    ),
  ];

  List<WargaTransactionItem> get _filteredMutations {
    if (_activeFilter == 'all') return _mutations;
    return _mutations
        .where((item) => item.filterType == _activeFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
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
                          _buildWalletHeroCard(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildSummaryRow(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildSavedBankCard(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildMutationsSection(),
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
          InkWell(
            onTap: () {},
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
        ],
      ),
    );
  }

  Widget _buildWalletHeroCard() {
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
            _isBalanceVisible ? 'Rp 245.500' : 'Rp ••••••',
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
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: _WalletActionButton(
                    icon: Icons.account_balance_outlined,
                    label: 'Transfer Bank',
                    backgroundColor: AppColors.lightPrimaryContainer,
                    foregroundColor: AppColors.lightOnPrimaryContainer,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow() {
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
              amount: 'Rp 382.000',
              amountColor: AppColors.lightPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _MutationSummaryCard(
              icon: Icons.north_east,
              iconBg: AppColors.lightSurfaceContainerLow,
              iconColor: AppColors.lightOnSurface,
              label: 'Total Uang Keluar',
              amount: 'Rp 136.500',
              amountColor: AppColors.lightOnSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedBankCard() {
    return InkWell(
      onTap: () {},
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
                          'Bank BCA •••• 4821',
                          style: AppTypography.titleMd(
                            color: AppColors.lightOnSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Rekening utama • Budi Santoso',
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
    );
  }

  Widget _buildMutationsSection() {
    final List<WargaTransactionItem> items = _filteredMutations;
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
