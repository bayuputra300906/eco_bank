import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/deposit_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

/// Halaman Dashboard Admin EcoBank dengan data real-time dari Cloud Firestore.
class DashboardAdminScreen extends StatelessWidget {
  const DashboardAdminScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<AdminNavTab>? onSelectTab;

  static const List<({String name, double alpha})> _chartCategories = [
    (name: 'Plastik', alpha: 1.0),
    (name: 'Kardus', alpha: 0.8),
    (name: 'Kertas', alpha: 0.6),
    (name: 'Logam', alpha: 0.45),
    (name: 'Kaca', alpha: 0.3),
  ];

  void _showNotificationsSheet(
    BuildContext context,
    List<DepositRecord> deposits,
  ) {
    final List<DepositRecord> pending = deposits
        .where((item) => item.status == 'Menunggu')
        .toList();
    final List<DepositRecord> listToShow =
        pending.isNotEmpty ? pending : deposits.take(5).toList();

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
                      pending.isNotEmpty
                          ? 'Notifikasi (${pending.length} Menunggu)'
                          : 'Notifikasi Admin',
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
                if (listToShow.isEmpty)
                  const _AdminEmptyCard(
                    message: 'Belum ada notifikasi',
                    subtitle:
                        'Pengajuan setoran baru dari warga akan muncul di sini.',
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: listToShow.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.gutterSm),
                      itemBuilder: (BuildContext ctx, int index) {
                        final DepositRecord item = listToShow[index];
                        final bool isPending = item.status == 'Menunggu';
                        final bool isRejected = item.status == 'Ditolak';

                        return _ActivityRowCard(
                          title: '${item.userName} • Setor ${item.jenisSampah}',
                          subtitle:
                              '${AppFormatters.formatWeight(item.beratKg)} kg • ${AppFormatters.formatRupiah(item.totalNilai)}',
                          statusLabel: item.status,
                          badgeBg: isPending
                              ? AppColors.warningContainer
                              : (isRejected
                                  ? AppColors.lightErrorContainer
                                  : AppColors.successContainer),
                          badgeText: isPending
                              ? AppColors.onWarningContainer
                              : (isRejected
                                  ? AppColors.lightOnErrorContainer
                                  : AppColors.onSuccessContainer),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            _showActivityDetailDialog(context, item);
                          },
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

  void _showCitizensSheet(BuildContext context, List<UserProfile> citizens) {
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
                      'Warga Terdaftar (${citizens.length})',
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
                if (citizens.isEmpty)
                  const _AdminEmptyCard(
                    message: 'Belum ada warga terdaftar',
                    subtitle: 'Data warga yang mendaftar akan muncul di sini.',
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: citizens.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1),
                      itemBuilder: (BuildContext ctx, int index) {
                        final UserProfile c = citizens[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.lightPrimaryContainer,
                            child: Text(
                              AppFormatters.initials(c.nama),
                              style: AppTypography.labelSm(
                                color: AppColors.lightOnPrimaryContainer,
                              ),
                            ),
                          ),
                          title: Text(c.nama),
                          subtitle: Text(
                            c.email.isNotEmpty ? c.email : c.telepon,
                          ),
                          trailing: Text(
                            AppFormatters.formatRupiah(c.saldo),
                            style: AppTypography.labelSm(
                              color: AppColors.lightPrimary,
                            ),
                          ),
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

  void _showWasteBreakdownDialog(
    BuildContext context,
    List<DepositRecord> deposits,
    double totalKg,
  ) {
    final Map<String, double> byCat = <String, double>{};
    for (final d in deposits) {
      byCat.update(
        d.jenisSampah,
        (double val) => val + d.beratKg,
        ifAbsent: () => d.beratKg,
      );
    }

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Rincian Sampah Terkumpul'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Total: ${AppFormatters.formatWeight(totalKg)} kg',
                style: AppTypography.titleMd(color: AppColors.lightPrimary),
              ),
              const SizedBox(height: 12),
              if (byCat.isEmpty)
                const Text('Belum ada data sampah terkumpul.')
              else
                ...byCat.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(entry.key),
                        Text(
                          '${AppFormatters.formatWeight(entry.value)} kg',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showTransactionValueDialog(
    BuildContext context,
    List<DepositRecord> deposits,
    int totalNilai,
  ) {
    final int saldoTotal = deposits
        .where((d) => d.metodePenerimaan == 'saldo')
        .fold<int>(0, (int sum, DepositRecord d) => sum + d.totalNilai);
    final int tunaiTotal = deposits
        .where((d) => d.metodePenerimaan != 'saldo')
        .fold<int>(0, (int sum, DepositRecord d) => sum + d.totalNilai);

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Rincian Nilai Transaksi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _DetailRow(
                label: 'Total Nilai',
                value: AppFormatters.formatRupiah(totalNilai),
              ),
              const SizedBox(height: 8),
              _DetailRow(
                label: 'Via Saldo EcoBank',
                value: AppFormatters.formatRupiah(saldoTotal),
              ),
              const SizedBox(height: 8),
              _DetailRow(
                label: 'Via Tunai',
                value: AppFormatters.formatRupiah(tunaiTotal),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showActivityDetailDialog(
    BuildContext context,
    DepositRecord item,
  ) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Detail Setoran'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _DetailRow(label: 'Warga', value: item.userName),
              const SizedBox(height: 8),
              _DetailRow(label: 'Jenis Sampah', value: item.jenisSampah),
              const SizedBox(height: 8),
              _DetailRow(
                label: 'Berat',
                value: '${AppFormatters.formatWeight(item.beratKg)} kg',
              ),
              const SizedBox(height: 8),
              _DetailRow(
                label: 'Total Nilai',
                value: AppFormatters.formatRupiah(item.totalNilai),
              ),
              const SizedBox(height: 8),
              _DetailRow(
                label: 'Metode',
                value: item.metodePenerimaan == 'saldo'
                    ? 'Saldo EcoBank'
                    : 'Tunai',
              ),
              const SizedBox(height: 8),
              _DetailRow(label: 'Status', value: item.status),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
            if (onSelectTab != null)
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  onSelectTab?.call(AdminNavTab.setoran);
                },
                child: const Text('Kelola Setoran'),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const AuthService authService = AuthService();
    const DepositService depositService = DepositService();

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
        child: StreamBuilder<List<UserProfile>>(
          stream: authService.watchCitizens(),
          builder: (
            BuildContext context,
            AsyncSnapshot<List<UserProfile>> citizensSnapshot,
          ) {
            final List<UserProfile> citizens =
                citizensSnapshot.data ?? const <UserProfile>[];

            return StreamBuilder<List<DepositRecord>>(
              stream: depositService.watchDeposits(),
              builder: (
                BuildContext context,
                AsyncSnapshot<List<DepositRecord>> depositsSnapshot,
              ) {
                final List<DepositRecord> deposits =
                    depositsSnapshot.data ?? const <DepositRecord>[];

                return SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSpacing.mobileViewportWidth,
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.section),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _buildHeader(context, deposits),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.pageMargin,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _buildMetricsGrid(
                                    context,
                                    citizens,
                                    deposits,
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXl),
                                  _buildPendingActions(deposits),
                                  const SizedBox(height: AppSpacing.gutterXl),
                                  _buildWasteChartCard(deposits),
                                  const SizedBox(height: AppSpacing.gutterXl),
                                  _buildRecentActivities(context, deposits),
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

  Widget _buildHeader(BuildContext context, List<DepositRecord> deposits) {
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
                        'Administrasi Bank Sampah Digital',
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
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _showNotificationsSheet(context, deposits),
              child: const IgnorePointer(
                child: AdminNotificationButton(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(
    BuildContext context,
    List<UserProfile> citizens,
    List<DepositRecord> deposits,
  ) {
    final double totalKg = deposits.fold<double>(
      0.0,
      (double sum, DepositRecord item) => sum + item.beratKg,
    );
    final int totalNilai = deposits.fold<int>(
      0,
      (int sum, DepositRecord item) => sum + item.totalNilai,
    );

    return Column(
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _AdminMetricCard(
                  label: 'Warga Terdaftar',
                  value: '${citizens.length}',
                  icon: Icons.group_outlined,
                  valueStyle: AppTypography.headlineLg(
                    color: AppColors.lightOnSurface,
                  ),
                  onTap: () => _showCitizensSheet(context, citizens),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: _AdminMetricCard(
                  label: 'Sampah Terkumpul',
                  value: '${AppFormatters.formatWeight(totalKg)} kg',
                  icon: Icons.scale_outlined,
                  valueStyle: AppTypography.headlineLg(
                    color: AppColors.lightPrimary,
                  ),
                  onTap: () => _showWasteBreakdownDialog(
                    context,
                    deposits,
                    totalKg,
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
                  value: '${deposits.length}',
                  icon: Icons.inventory_2_outlined,
                  valueStyle: AppTypography.headlineLg(
                    color: AppColors.lightOnSurface,
                  ),
                  onTap: () => onSelectTab?.call(AdminNavTab.setoran),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: _AdminMetricCard(
                  label: 'Nilai Transaksi',
                  value: AppFormatters.formatRupiah(totalNilai),
                  icon: Icons.payments_outlined,
                  valueStyle: AppTypography.headlineMd(
                    color: AppColors.lightOnSurface,
                  ),
                  onTap: () => _showTransactionValueDialog(
                    context,
                    deposits,
                    totalNilai,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPendingActions(List<DepositRecord> deposits) {
    final int pendingDeposits = deposits
        .where((item) => item.status == 'Menunggu')
        .length;
    final int cashDeposits = deposits
        .where((item) => item.metodePenerimaan == 'tunai')
        .length;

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
          subtitle: pendingDeposits == 0
              ? 'Belum ada pengajuan menunggu'
              : '$pendingDeposits pengajuan menunggu ditimbang',
          pillLabel: 'Tinjau',
          pillBg: AppColors.lightPrimary,
          pillTextColor: AppColors.lightOnPrimary,
          onTap: () => onSelectTab?.call(AdminNavTab.setoran),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        _ActionQueueCard(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Pembayaran Tunai',
          subtitle: cashDeposits == 0
              ? 'Belum ada pembayaran tunai'
              : '$cashDeposits transaksi tunai tercatat',
          pillLabel: 'Proses',
          pillBg: AppColors.lightPrimaryContainer,
          pillTextColor: AppColors.lightOnPrimaryContainer,
          onTap: () => onSelectTab?.call(AdminNavTab.pembayaran),
        ),
      ],
    );
  }

  Widget _buildWasteChartCard(List<DepositRecord> deposits) {
    final Map<String, double> totalsByCategory = <String, double>{
      for (final item in _chartCategories) item.name: 0.0,
    };
    for (final deposit in deposits) {
      totalsByCategory.update(
        deposit.jenisSampah,
        (double current) => current + deposit.beratKg,
        ifAbsent: () => deposit.beratKg,
      );
    }

    double maxKg = 0.0;
    for (final item in _chartCategories) {
      final double kg = totalsByCategory[item.name] ?? 0.0;
      if (kg > maxKg) maxKg = kg;
    }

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
                      'Total akumulasi (kg)',
                      style: AppTypography.bodySm(
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              AdminStatusBadge(
                label: '${deposits.length} setoran',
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
                children: List<Widget>.generate(_chartCategories.length, (
                  int index,
                ) {
                  final cat = _chartCategories[index];
                  final double kg = totalsByCategory[cat.name] ?? 0.0;
                  final double barHeight = maxKg > 0
                      ? (kg / maxKg * 88.0).clamp(8.0, 88.0)
                      : 8.0;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < _chartCategories.length - 1
                            ? AppSpacing.gutterSm
                            : 0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            AppFormatters.formatWeight(kg),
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
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: AppColors.lightPrimary.withValues(
                                alpha: kg > 0 ? cat.alpha : 0.15,
                              ),
                              borderRadius: AppRadius.borderSm,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            cat.name,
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

  Widget _buildRecentActivities(
    BuildContext context,
    List<DepositRecord> deposits,
  ) {
    final List<DepositRecord> recent = deposits.take(5).toList();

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
              onTap: () => onSelectTab?.call(AdminNavTab.setoran),
              child: Text(
                'Semua',
                style: AppTypography.labelSm(color: AppColors.lightPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (recent.isEmpty)
          const _AdminEmptyCard(
            message: 'Belum ada setoran sampah',
            subtitle:
                'Aktivitas setoran warga akan tampil di sini secara real-time.',
          )
        else
          Column(
            children: List<Widget>.generate(recent.length, (int index) {
              final item = recent[index];
              final bool isPending = item.status == 'Menunggu';
              final bool isRejected = item.status == 'Ditolak';

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < recent.length - 1 ? AppSpacing.gutterSm : 0,
                ),
                child: _ActivityRowCard(
                  title: '${item.userName} • Setor ${item.jenisSampah}',
                  subtitle:
                      '${AppFormatters.formatWeight(item.beratKg)} kg • ${item.metodePenerimaan == 'saldo' ? 'Saldo EcoBank' : 'Tunai'}',
                  statusLabel: item.status,
                  badgeBg: isPending
                      ? AppColors.warningContainer
                      : (isRejected
                          ? AppColors.lightErrorContainer
                          : AppColors.successContainer),
                  badgeText: isPending
                      ? AppColors.onWarningContainer
                      : (isRejected
                          ? AppColors.lightOnErrorContainer
                          : AppColors.onSuccessContainer),
                  onTap: () => _showActivityDetailDialog(context, item),
                ),
              );
            }),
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
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final TextStyle valueStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lightSurfaceContainerLowest,
      borderRadius: AppRadius.borderMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          decoration: BoxDecoration(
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
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ),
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
    return Material(
      color: AppColors.lightSurfaceContainerLowest,
      borderRadius: AppRadius.borderMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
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
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String statusLabel;
  final Color badgeBg;
  final Color badgeText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lightSurfaceContainerLowest,
      borderRadius: AppRadius.borderMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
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
              const SizedBox(width: AppSpacing.gutterMd),
              AdminStatusBadge(
                label: statusLabel,
                backgroundColor: badgeBg,
                textColor: badgeText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.bodySm(color: AppColors.lightOnSurfaceVariant),
        ),
        Text(
          value,
          style: AppTypography.titleMd(color: AppColors.lightOnSurface),
        ),
      ],
    );
  }
}

class _AdminEmptyCard extends StatelessWidget {
  const _AdminEmptyCard({
    required this.message,
    required this.subtitle,
  });

  final String message;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.inbox_outlined,
            size: 28,
            color: AppColors.lightOnSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd(color: AppColors.lightOnSurface),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm(color: AppColors.lightOnSurfaceVariant),
          ),
        ],
      ),
    );
  }
}