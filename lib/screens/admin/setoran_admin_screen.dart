import 'package:flutter/material.dart';

import '../../services/deposit_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

enum _SetoranStatusFilter {
  menunggu,
  disetujui,
  ditolak,
}

/// Halaman Verifikasi Setoran Admin dengan data real-time dari Cloud Firestore.
class SetoranAdminScreen extends StatefulWidget {
  const SetoranAdminScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<AdminNavTab>? onSelectTab;

  @override
  State<SetoranAdminScreen> createState() => _SetoranAdminScreenState();
}

class _SetoranAdminScreenState extends State<SetoranAdminScreen> {
  final DepositService _depositService = const DepositService();
  _SetoranStatusFilter _activeFilter = _SetoranStatusFilter.menunggu;

  void _showNotificationsSheet(
    BuildContext context,
    List<DepositRecord> deposits,
  ) {
    final List<DepositRecord> pending =
        deposits.where((item) => item.status == 'Menunggu').toList();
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
                          : 'Notifikasi Setoran',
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
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.gutterXl),
                    child: Text(
                      'Belum ada notifikasi setoran baru.',
                      textAlign: TextAlign.center,
                    ),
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
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.borderMd,
                            side: const BorderSide(
                              color: AppColors.lightOutlineVariant,
                            ),
                          ),
                          title: Text(
                            '${item.userName} • Setor ${item.jenisSampah}',
                            style: AppTypography.titleMd(
                              color: AppColors.lightOnSurface,
                            ),
                          ),
                          subtitle: Text(
                            '${AppFormatters.formatWeight(item.beratKg)} kg • ${AppFormatters.formatRupiah(item.totalNilai)}',
                          ),
                          trailing: AdminStatusBadge(
                            label: item.status,
                            backgroundColor: isPending
                                ? AppColors.warningContainer
                                : AppColors.successContainer,
                            textColor: isPending
                                ? AppColors.onWarningContainer
                                : AppColors.onSuccessContainer,
                          ),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            _showDepositDetailDialog(context, item);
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

  void _showDepositDetailDialog(BuildContext context, DepositRecord item) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Detail Setoran • ${item.userName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _InfoRow(label: 'Jenis Sampah', value: item.jenisSampah),
              const SizedBox(height: 8),
              _InfoRow(
                label: 'Berat',
                value: '${AppFormatters.formatWeight(item.beratKg)} kg',
              ),
              const SizedBox(height: 8),
              _InfoRow(
                label: 'Total Nilai',
                value: AppFormatters.formatRupiah(item.totalNilai),
              ),
              const SizedBox(height: 8),
              _InfoRow(
                label: 'Metode',
                value: item.metodePenerimaan == 'saldo'
                    ? 'Saldo EcoBank'
                    : 'Tunai',
              ),
              const SizedBox(height: 8),
              _InfoRow(label: 'Status', value: item.status),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(AppSpacing.gutterMd),
                decoration: BoxDecoration(
                  color: AppColors.lightSurfaceContainerLow,
                  borderRadius: AppRadius.borderDefault,
                  border: Border.all(color: AppColors.lightOutlineVariant),
                ),
                child: Column(
                  children: <Widget>[
                    const Icon(
                      Icons.photo_outlined,
                      size: 36,
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Foto sampah belum tersimpan di server.\nPastikan foto diunggah & disimpan ke Firestore/Storage.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySm(
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: widget.showBottomNav
          ? AdminBottomNav(
              activeTab: AdminNavTab.setoran,
              onTabSelected: widget.onSelectTab,
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<List<DepositRecord>>(
          stream: _depositService.watchDeposits(),
          builder: (
            BuildContext context,
            AsyncSnapshot<List<DepositRecord>> snapshot,
          ) {
            final List<DepositRecord> deposits =
                snapshot.data ?? const <DepositRecord>[];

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
                        _buildHeader(context, deposits),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.pageMargin,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _buildSummaryRow(deposits),
                              const SizedBox(height: AppSpacing.gutterLg),
                              _buildStatusTabs(),
                              const SizedBox(height: AppSpacing.gutterLg),
                              _buildDepositList(context, deposits),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: AppSpacing.gutterXs,
                  runSpacing: AppSpacing.gutterXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      'Verifikasi Setoran',
                      style: AppTypography.headlineLg(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                    const AdminRoleBadge(label: 'Pengelola'),
                  ],
                ),
                Text(
                  'Periksa foto, timbang berat aktual, & setujui setoran',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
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

  Widget _buildSummaryRow(List<DepositRecord> deposits) {
    final int pendingCount =
        deposits.where((item) => item.status == 'Menunggu').length;
    final int completedCount = deposits
        .where((item) => item.status == 'Berhasil' || item.status == 'Disetujui')
        .length;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _SetoranSummaryCard(
              label: 'Menunggu Verifikasi',
              value: '$pendingCount pengajuan',
              valueColor: AppColors.lightOnSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _SetoranSummaryCard(
              label: 'Total Terverifikasi',
              value: '$completedCount setoran',
              valueColor: AppColors.lightPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTabs() {
    const List<({_SetoranStatusFilter filter, String label})> tabs = [
      (filter: _SetoranStatusFilter.menunggu, label: 'Menunggu'),
      (filter: _SetoranStatusFilter.disetujui, label: 'Disetujui'),
      (filter: _SetoranStatusFilter.ditolak, label: 'Ditolak'),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterXs),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLow,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
      ),
      child: Row(
        children: List<Widget>.generate(tabs.length, (int index) {
          final tab = tabs[index];
          final bool isActive = _activeFilter == tab.filter;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index < tabs.length - 1 ? AppSpacing.gutterXs : 0,
              ),
              child: InkWell(
                onTap: () => setState(() {
                  _activeFilter = tab.filter;
                }),
                borderRadius: AppRadius.borderSm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.gutterSm,
                    horizontal: AppSpacing.gutterXs,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.lightSurfaceContainerLowest
                        : Colors.transparent,
                    borderRadius: AppRadius.borderSm,
                    boxShadow: isActive ? AppShadows.sm : AppShadows.none,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm(
                      color: isActive
                          ? AppColors.lightPrimary
                          : AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDepositList(BuildContext context, List<DepositRecord> deposits) {
    final List<DepositRecord> filtered = switch (_activeFilter) {
      _SetoranStatusFilter.menunggu =>
        deposits.where((item) => item.status == 'Menunggu').toList(),
      _SetoranStatusFilter.disetujui => deposits
          .where(
            (item) => item.status == 'Disetujui' || item.status == 'Berhasil',
          )
          .toList(),
      _SetoranStatusFilter.ditolak =>
        deposits.where((item) => item.status == 'Ditolak').toList(),
    };

    if (filtered.isEmpty) {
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
              Icons.inventory_2_outlined,
              size: 28,
              color: AppColors.lightOnSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.gutterSm),
            Text(
              'Belum ada setoran sampah',
              textAlign: TextAlign.center,
              style: AppTypography.titleMd(color: AppColors.lightOnSurface),
            ),
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              'Pengajuan setoran sampah dari warga akan tampil di sini.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySm(
                color: AppColors.lightOnSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List<Widget>.generate(filtered.length, (int index) {
        final item = filtered[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < filtered.length - 1 ? AppSpacing.gutterSm : 0,
          ),
          child: _activeFilter == _SetoranStatusFilter.menunggu
              ? _PendingDepositVerifyCard(
                  deposit: item,
                  depositService: _depositService,
                  onTapPhoto: () => _showDepositDetailDialog(context, item),
                )
              : _ResolvedDepositCard(
                  deposit: item,
                  onTap: () => _showDepositDetailDialog(context, item),
                ),
        );
      }),
    );
  }
}

class _SetoranSummaryCard extends StatelessWidget {
  const _SetoranSummaryCard({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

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
            style: AppTypography.headlineMd(color: valueColor).copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingDepositVerifyCard extends StatefulWidget {
  const _PendingDepositVerifyCard({
    required this.deposit,
    required this.depositService,
    required this.onTapPhoto,
  });

  final DepositRecord deposit;
  final DepositService depositService;
  final VoidCallback onTapPhoto;

  @override
  State<_PendingDepositVerifyCard> createState() =>
      _PendingDepositVerifyCardState();
}

class _PendingDepositVerifyCardState extends State<_PendingDepositVerifyCard> {
  late final TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: widget.deposit.beratKg.toString(),
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  double get _actualWeight =>
      double.tryParse(_weightController.text.replaceAll(',', '.')) ?? 0.0;

  int get _calculatedTotal =>
      (_actualWeight * widget.deposit.hargaPerKg).round().clamp(0, 100000000);

  @override
  Widget build(BuildContext context) {
    final DepositRecord item = widget.deposit;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.userName,
                      style: AppTypography.titleMd(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      'Setor ${item.jenisSampah} • Perkiraan ${AppFormatters.formatWeight(item.beratKg)} kg',
                      style: AppTypography.bodySm(
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              const AdminStatusBadge(
                label: 'Menunggu',
                backgroundColor: AppColors.warningContainer,
                textColor: AppColors.onWarningContainer,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Material(
            color: AppColors.lightSurfaceContainerLow,
            borderRadius: AppRadius.borderDefault,
            child: InkWell(
              onTap: widget.onTapPhoto,
              borderRadius: AppRadius.borderDefault,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.gutterMd),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.borderDefault,
                  border: Border.all(
                    color: AppColors.lightOutlineVariant,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.photo_camera_outlined,
                      size: 20,
                      color: AppColors.lightPrimary,
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: Text(
                        item.metodePenerimaan == 'saldo'
                            ? 'Metode: Simpan ke Saldo EcoBank (Ketuk lihat foto)'
                            : 'Metode: Pembayaran Tunai (Ketuk lihat foto)',
                        style: AppTypography.bodySm(
                          color: AppColors.lightOnSurfaceVariant,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Berat Aktual (kg)',
                      style: AppTypography.bodySm(
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    TextField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      style: AppTypography.metricSm(
                        color: AppColors.lightOnSurface,
                      ),
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: AppColors.lightSurface,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterMd,
                          vertical: AppSpacing.gutterSm,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.borderDefault,
                          borderSide: BorderSide(
                            color: AppColors.lightOutlineVariant,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.borderDefault,
                          borderSide: BorderSide(
                            color: AppColors.lightOutlineVariant,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.borderDefault,
                          borderSide: BorderSide(
                            color: AppColors.lightPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      'Total (${AppFormatters.formatRupiah(item.hargaPerKg)}/kg)',
                      style: AppTypography.bodySm(
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      AppFormatters.formatRupiah(_calculatedTotal),
                      style: AppTypography.metricMd(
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
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  onPressed: () => widget.depositService.updateDepositStatus(
                    depositId: item.id,
                    status: 'Ditolak',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lightErrorContainer,
                    foregroundColor: AppColors.lightOnErrorContainer,
                    elevation: 0,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: AppSpacing.gutterSm,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.borderDefault,
                    ),
                  ),
                  child: Text(
                    'Tolak',
                    style: AppTypography.labelLg(
                      color: AppColors.lightOnErrorContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: FilledButton(
                  onPressed: () => widget.depositService.updateDepositStatus(
                    depositId: item.id,
                    status: 'Disetujui',
                    actualWeightKg: _actualWeight,
                    actualTotal: _calculatedTotal,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lightPrimary,
                    foregroundColor: AppColors.lightOnPrimary,
                    elevation: 0,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: AppSpacing.gutterSm,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.borderDefault,
                    ),
                  ),
                  child: Text(
                    'Setujui',
                    style: AppTypography.labelLg(
                      color: AppColors.lightOnPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResolvedDepositCard extends StatelessWidget {
  const _ResolvedDepositCard({
    required this.deposit,
    required this.onTap,
  });

  final DepositRecord deposit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isRejected = deposit.status == 'Ditolak';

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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          deposit.userName,
                          style: AppTypography.titleMd(
                            color: AppColors.lightOnSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Setor ${deposit.jenisSampah} • ${AppFormatters.formatWeight(deposit.beratKg)} kg',
                          style: AppTypography.bodySm(
                            color: AppColors.lightOnSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  AdminStatusBadge(
                    label: deposit.status,
                    backgroundColor: isRejected
                        ? AppColors.lightErrorContainer
                        : AppColors.successContainer,
                    textColor: isRejected
                        ? AppColors.lightOnErrorContainer
                        : AppColors.onSuccessContainer,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppColors.lightOutlineVariant,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${deposit.metodePenerimaan == 'saldo' ? 'Masuk ke Saldo EcoBank' : 'Pembayaran Tunai'} • ${AppFormatters.formatDate(deposit.tanggal ?? deposit.createdAt)}',
                        style: AppTypography.bodySm(
                          color: AppColors.lightOnSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Text(
                      isRejected
                          ? 'Rp 0'
                          : AppFormatters.formatRupiah(deposit.totalNilai),
                      style: AppTypography.metricMd(
                        color: isRejected
                            ? AppColors.lightOnSurface
                            : AppColors.lightPrimary,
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
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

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