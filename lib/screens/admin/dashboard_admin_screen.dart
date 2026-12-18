import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

/// Halaman Dashboard Admin EcoBank sesuai referensi `design_ref/dashboard_admin.html`.
class DashboardAdminScreen extends StatelessWidget {
  const DashboardAdminScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<AdminNavTab>? onSelectTab;

  static const List<({String label, String value, double barHeight, double alpha})>
      _chartBars = [
    (label: 'Plastik', value: '480', barHeight: 96, alpha: 1.0),
    (label: 'Kardus', value: '390', barHeight: 80, alpha: 0.8),
    (label: 'Kertas', value: '265', barHeight: 56, alpha: 0.6),
    (label: 'Logam', value: '188', barHeight: 40, alpha: 0.45),
    (label: 'Kaca', value: '105', barHeight: 24, alpha: 0.3),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: showBottomNav
          ? AdminBottomNav(
              activeTab: AdminNavTab.dashboard,
              onTabSelected: onSelectTab,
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
                          _buildMetricsGrid(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildPendingActions(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildWasteChartCard(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildRecentActivities(),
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
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.lightPrimary,
                    borderRadius: AppRadius.borderMd,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.eco_outlined,
                    size: 24,
                    color: AppColors.lightOnPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: AppSpacing.gutterXs,
                        runSpacing: AppSpacing.gutterXs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            'EcoBank Admin',
                            style: AppTypography.titleMd(
                              color: AppColors.lightOnSurface,
                            ),
                          ),
                          const AdminRoleBadge(label: 'Pengelola'),
                        ],
                      ),
                      Text(
                        'Unit Bank Sampah Melati 04',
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
          const SizedBox(width: AppSpacing.gutterSm),
          const AdminNotificationButton(),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return Column(
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _AdminMetricCard(
                  label: 'Warga Terdaftar',
                  value: '184',
                  icon: Icons.group_outlined,
                  valueStyle: AppTypography.headlineLg(
                    color: AppColors.lightOnSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: _AdminMetricCard(
                  label: 'Sampah Terkumpul',
                  value: '1.428 kg',
                  icon: Icons.scale_outlined,
                  valueStyle: AppTypography.headlineLg(
                    color: AppColors.lightPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _AdminMetricCard(
                  label: 'Total Setoran',
                  value: '312',
                  icon: Icons.inventory_2_outlined,
                  valueStyle: AppTypography.headlineLg(
                    color: AppColors.lightOnSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: _AdminMetricCard(
                  label: 'Nilai Transaksi',
                  value: 'Rp 6,42 jt',
                  icon: Icons.payments_outlined,
                  valueStyle: AppTypography.headlineMd(
                    color: AppColors.lightOnSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPendingActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Perlu Tindakan',
          style: AppTypography.headlineMd(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        _ActionQueueCard(
          icon: Icons.fact_check_outlined,
          title: 'Verifikasi Setoran',
          subtitle: '5 pengajuan menunggu ditimbang',
          pillLabel: 'Tinjau',
          pillBg: AppColors.lightPrimary,
          pillTextColor: AppColors.lightOnPrimary,
          onTap: () => onSelectTab?.call(AdminNavTab.setoran),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        _ActionQueueCard(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Persetujuan Penarikan',
          subtitle: '3 permintaan tarik tunai',
          pillLabel: 'Proses',
          pillBg: AppColors.lightPrimaryContainer,
          pillTextColor: AppColors.lightOnPrimaryContainer,
          onTap: () => onSelectTab?.call(AdminNavTab.pembayaran),
        ),
      ],
    );
  }

  Widget _buildWasteChartCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Statistik Sampah per Kategori',
                      style: AppTypography.titleMd(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                    Text(
                      'Desember 2026 (kg)',
                      style: AppTypography.bodySm(
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              const AdminStatusBadge(
                label: '+12%',
                backgroundColor: AppColors.lightPrimaryContainer,
                textColor: AppColors.lightOnPrimaryContainer,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
            child: SizedBox(
              height: 144,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List<Widget>.generate(_chartBars.length, (int index) {
                  final bar = _chartBars[index];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < _chartBars.length - 1
                            ? AppSpacing.gutterSm
                            : 0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            bar.value,
                            style: AppTypography.bodySm(
                              color: AppColors.lightOnSurface,
                            ).copyWith(
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Container(
                            width: double.infinity,
                            height: bar.barHeight,
                            decoration: BoxDecoration(
                              color: AppColors.lightPrimary.withValues(
                                alpha: bar.alpha,
                              ),
                              borderRadius: AppRadius.borderSm,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            bar.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm(
                              color: AppColors.lightOnSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                'Aktivitas Terbaru',
                style: AppTypography.headlineMd(color: AppColors.lightOnSurface),
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            GestureDetector(
              onTap: () {},
              child: Text(
                'Laporan',
                style: AppTypography.labelSm(color: AppColors.lightPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        const _ActivityRowCard(
          title: 'Siti Aminah • Setor Kardus',
          subtitle: 'Perkiraan 7,5 kg • Saldo EcoBank',
          statusLabel: 'Menunggu',
          badgeBg: AppColors.warningContainer,
          badgeText: AppColors.onWarningContainer,
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        const _ActivityRowCard(
          title: 'Agus Wijaya • Tarik Tunai',
          subtitle: 'Rp 75.000 • Diserahkan di lokasi',
          statusLabel: 'Berhasil',
          badgeBg: AppColors.successContainer,
          badgeText: AppColors.onSuccessContainer,
        ),
      ],
    );
  }
}

class _AdminMetricCard extends StatelessWidget {
  const _AdminMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.valueStyle,
  });

  final String label;
  final String value;
  final IconData icon;
  final TextStyle valueStyle;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterXs),
              Icon(icon, size: 18, color: AppColors.lightPrimary),
            ],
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

class _ActionQueueCard extends StatelessWidget {
  const _ActionQueueCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.pillLabel,
    required this.pillBg,
    required this.pillTextColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String pillLabel;
  final Color pillBg;
  final Color pillTextColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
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
                      color: AppColors.warningContainer,
                      borderRadius: AppRadius.borderDefault,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      icon,
                      size: 20,
                      color: AppColors.onWarningContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: AppTypography.titleMd(
                            color: AppColors.lightOnSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          subtitle,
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
            const SizedBox(width: AppSpacing.gutterMd),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterXs,
              ),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: AppRadius.borderFull,
              ),
              child: Text(
                pillLabel,
                style: AppTypography.labelSm(color: pillTextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityRowCard extends StatelessWidget {
  const _ActivityRowCard({
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.badgeBg,
    required this.badgeText,
  });

  final String title;
  final String subtitle;
  final String statusLabel;
  final Color badgeBg;
  final Color badgeText;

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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTypography.titleMd(color: AppColors.lightOnSurface),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  subtitle,
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          AdminStatusBadge(
            label: statusLabel,
            backgroundColor: badgeBg,
            textColor: badgeText,
          ),
        ],
      ),
    );
  }
}
