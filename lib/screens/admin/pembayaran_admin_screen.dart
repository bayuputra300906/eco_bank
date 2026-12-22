import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/deposit_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

enum _PembayaranSegment {
  tunai,
  penarikan,
  transfer,
}

/// Halaman Pembayaran Admin dengan data real-time dari Cloud Firestore.
class PembayaranAdminScreen extends StatefulWidget {
  const PembayaranAdminScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<AdminNavTab>? onSelectTab;

  @override
  State<PembayaranAdminScreen> createState() => _PembayaranAdminScreenState();
}

class _PembayaranAdminScreenState extends State<PembayaranAdminScreen> {
  final DepositService _depositService = const DepositService();
  _PembayaranSegment _activeSegment = _PembayaranSegment.tunai;

  /// Stream real-time dari koleksi `penarikan` di Cloud Firestore.
  /// Jika nama koleksimu berbeda (misalnya `withdrawals`), ubah `'penarikan'` di bawah.
 Stream<QuerySnapshot> _watchWithdrawals() {
  return FirebaseFirestore.instance.collection('penarikan').snapshots();
}

  Future<void> _updateWithdrawalStatus({
    required String docId,
    required String status,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('penarikan')
          .doc(docId)
          .update(<String, dynamic>{'status': status});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status penarikan diubah menjadi $status.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui status: $e')),
      );
    }
  }

  void _showNotificationsSheet(
    BuildContext context,
    List<DepositRecord> deposits,
  ) {
    final List<DepositRecord> pendingCash = deposits
        .where(
          (item) =>
              item.metodePenerimaan == 'tunai' && item.status == 'Menunggu',
        )
        .toList();
    final List<DepositRecord> listToShow = pendingCash.isNotEmpty
        ? pendingCash
        : deposits
              .where((item) => item.metodePenerimaan == 'tunai')
              .take(5)
              .toList();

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
                      pendingCash.isNotEmpty
                          ? 'Notifikasi (${pendingCash.length} Tunai Menunggu)'
                          : 'Notifikasi Pembayaran',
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
                      'Belum ada notifikasi pembayaran tunai.',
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
                            '${item.userName} • Tunai ${item.jenisSampah}',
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
                            setState(() {
                              _activeSegment = _PembayaranSegment.tunai;
                            });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: widget.showBottomNav
          ? AdminBottomNav(
              activeTab: AdminNavTab.pembayaran,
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
                              _buildSegmentTabs(),
                              const SizedBox(height: AppSpacing.gutterLg),
                              _buildActivePanel(deposits),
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
                      'Pembayaran',
                      style: AppTypography.headlineLg(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                    const AdminRoleBadge(label: 'Pengelola'),
                  ],
                ),
                Text(
                  'Kelola tunai setoran, penarikan, & transfer bank',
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
    final List<DepositRecord> cashDeposits = deposits
        .where((item) => item.metodePenerimaan == 'tunai')
        .toList();
    final int pendingTotal = cashDeposits
        .where((item) => item.status == 'Menunggu')
        .fold<int>(0, (int sum, DepositRecord item) => sum + item.totalNilai);
    final int doneTotal = cashDeposits
        .where((item) => item.status == 'Berhasil' || item.status == 'Disetujui')
        .fold<int>(0, (int sum, DepositRecord item) => sum + item.totalNilai);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _SummaryBox(
              label: 'Menunggu Diserahkan',
              amount: AppFormatters.formatRupiah(pendingTotal),
              amountColor: AppColors.lightOnSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _SummaryBox(
              label: 'Total Tunai Selesai',
              amount: AppFormatters.formatRupiah(doneTotal),
              amountColor: AppColors.lightPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentTabs() {
    const List<({_PembayaranSegment segment, String label})> tabs = [
      (segment: _PembayaranSegment.tunai, label: 'Tunai Setoran'),
      (segment: _PembayaranSegment.penarikan, label: 'Penarikan'),
      (segment: _PembayaranSegment.transfer, label: 'Transfer Bank'),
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
          final bool isActive = _activeSegment == tab.segment;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index < tabs.length - 1 ? AppSpacing.gutterXs : 0,
              ),
              child: InkWell(
                onTap: () => setState(() {
                  _activeSegment = tab.segment;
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

  Widget _buildActivePanel(List<DepositRecord> deposits) {
    switch (_activeSegment) {
      case _PembayaranSegment.tunai:
        final List<DepositRecord> cashDeposits = deposits
            .where((item) => item.metodePenerimaan == 'tunai')
            .toList();
        if (cashDeposits.isEmpty) {
          return const _EmptyPaymentCard(
            message: 'Belum ada pembayaran tunai',
            subtitle:
                'Setoran warga yang memilih pembayaran tunai akan muncul di sini.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: List<Widget>.generate(cashDeposits.length, (int index) {
            final item = cashDeposits[index];
            final bool isPending = item.status == 'Menunggu';
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < cashDeposits.length - 1
                    ? AppSpacing.gutterSm
                    : 0,
              ),
              child: _PaymentItemCard(
                title: item.userName,
                subtitle:
                    'Setor ${item.jenisSampah} • ${AppFormatters.formatWeight(item.beratKg)} kg',
                statusLabel: item.status,
                badgeBg: isPending
                    ? AppColors.warningContainer
                    : AppColors.successContainer,
                badgeText: isPending
                    ? AppColors.onWarningContainer
                    : AppColors.onSuccessContainer,
                detailLabel: isPending
                    ? 'Nominal Pembayaran Tunai'
                    : 'Dibayar tunai • ${AppFormatters.formatDate(item.tanggal ?? item.createdAt)}',
                amount: AppFormatters.formatRupiah(item.totalNilai),
                amountColor: isPending
                    ? AppColors.lightPrimary
                    : AppColors.lightOnSurface,
                footer: isPending
                    ? SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () =>
                              _depositService.updateDepositStatus(
                            depositId: item.id,
                            status: 'Berhasil',
                          ),
                          style: _primaryActionStyle(),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(
                                Icons.check_circle_outline,
                                size: 18,
                                color: AppColors.lightOnPrimary,
                              ),
                              const SizedBox(width: AppSpacing.gutterXs),
                              Text(
                                'Konfirmasi Uang Diserahkan',
                                style: AppTypography.labelLg(
                                  color: AppColors.lightOnPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : null,
              ),
            );
          }),
        );

      case _PembayaranSegment.penarikan:
        return StreamBuilder<QuerySnapshot>(
          stream: _watchWithdrawals(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.gutterXl),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            final docs = snapshot.data?.docs ?? const [];
            final cashWithdrawals = docs.where((doc) {
              final data = (doc.data() as Map<String, dynamic>?) ?? <String, dynamic>{};
              final method =
                  ((data['metode'] ?? data['method'] ?? 'tunai') as String)
                      .toLowerCase();
              return !method.contains('bank') && !method.contains('transfer');
            }).toList();

            if (cashWithdrawals.isEmpty) {
              return const _EmptyPaymentCard(
                message: 'Belum ada permintaan penarikan tunai',
                subtitle:
                    'Permintaan tarik tunai dari warga akan muncul di panel ini.',
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(cashWithdrawals.length, (index) {
                final doc = cashWithdrawals[index];
                final data = (doc.data() as Map<String, dynamic>?) ?? <String, dynamic>{};
                final String userName =
                    (data['userName'] ?? data['nama'] ?? 'Warga EcoBank')
                        .toString();
                final int amount =
                    ((data['jumlah'] ?? data['nominal'] ?? data['amount'])
                            as num?)
                        ?.toInt() ??
                    0;
                final String status =
                    (data['status'] ?? 'Menunggu').toString();
                final bool isPending =
                    status.toLowerCase() == 'menunggu' ||
                    status.toLowerCase() == 'pending';

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < cashWithdrawals.length - 1
                        ? AppSpacing.gutterSm
                        : 0,
                  ),
                  child: _PaymentItemCard(
                    title: userName,
                    subtitle: 'Penarikan Tunai',
                    statusLabel: status,
                    badgeBg: isPending
                        ? AppColors.warningContainer
                        : AppColors.successContainer,
                    badgeText: isPending
                        ? AppColors.onWarningContainer
                        : AppColors.onSuccessContainer,
                    detailLabel: 'Nominal Penarikan',
                    amount: AppFormatters.formatRupiah(amount),
                    amountColor: isPending
                        ? AppColors.lightPrimary
                        : AppColors.lightOnSurface,
                    footer: isPending
                        ? SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () => _updateWithdrawalStatus(
                                docId: doc.id,
                                status: 'Berhasil',
                              ),
                              style: _primaryActionStyle(),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(
                                    Icons.check_circle_outline,
                                    size: 18,
                                    color: AppColors.lightOnPrimary,
                                  ),
                                  const SizedBox(width: AppSpacing.gutterXs),
                                  Text(
                                    'Konfirmasi Penarikan Selesai',
                                    style: AppTypography.labelLg(
                                      color: AppColors.lightOnPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : null,
                  ),
                );
              }),
            );
          },
        );

      case _PembayaranSegment.transfer:
        return StreamBuilder<QuerySnapshot>(
          stream: _watchWithdrawals(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.gutterXl),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            final docs = snapshot.data?.docs ?? const [];
            final bankTransfers = docs.where((doc) {
              final data = (doc.data() as Map<String, dynamic>?) ?? <String, dynamic>{};
              final method =
                  ((data['metode'] ?? data['method'] ?? '') as String)
                      .toLowerCase();
              return method.contains('bank') || method.contains('transfer');
            }).toList();

            if (bankTransfers.isEmpty) {
              return const _EmptyPaymentCard(
                message: 'Belum ada transaksi transfer bank',
                subtitle:
                    'Riwayat transfer ke rekening bank warga akan tampil di panel ini.',
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(bankTransfers.length, (index) {
                final doc = bankTransfers[index];
               final data = (doc.data() as Map<String, dynamic>?) ?? <String, dynamic>{};
                final String userName =
                    (data['userName'] ?? data['nama'] ?? 'Warga EcoBank')
                        .toString();
                final String bankName =
                    (data['bank'] ?? data['namaBank'] ?? 'Bank').toString();
                final String rekening =
                    (data['rekening'] ?? data['noRekening'] ?? '').toString();
                final int amount =
                    ((data['jumlah'] ?? data['nominal'] ?? data['amount'])
                            as num?)
                        ?.toInt() ??
                    0;
                final String status =
                    (data['status'] ?? 'Menunggu').toString();
                final bool isPending =
                    status.toLowerCase() == 'menunggu' ||
                    status.toLowerCase() == 'pending';

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < bankTransfers.length - 1
                        ? AppSpacing.gutterSm
                        : 0,
                  ),
                  child: _PaymentItemCard(
                    title: userName,
                    subtitle: rekening.isNotEmpty
                        ? 'Transfer $bankName • $rekening'
                        : 'Transfer $bankName',
                    statusLabel: status,
                    badgeBg: isPending
                        ? AppColors.warningContainer
                        : AppColors.successContainer,
                    badgeText: isPending
                        ? AppColors.onWarningContainer
                        : AppColors.onSuccessContainer,
                    detailLabel: 'Nominal Transfer',
                    amount: AppFormatters.formatRupiah(amount),
                    amountColor: isPending
                        ? AppColors.lightPrimary
                        : AppColors.lightOnSurface,
                    footer: isPending
                        ? SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () => _updateWithdrawalStatus(
                                docId: doc.id,
                                status: 'Berhasil',
                              ),
                              style: _primaryActionStyle(),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(
                                    Icons.check_circle_outline,
                                    size: 18,
                                    color: AppColors.lightOnPrimary,
                                  ),
                                  const SizedBox(width: AppSpacing.gutterXs),
                                  Text(
                                    'Konfirmasi Transfer Selesai',
                                    style: AppTypography.labelLg(
                                      color: AppColors.lightOnPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : null,
                  ),
                );
              }),
            );
          },
        );
    }
  }

  ButtonStyle _primaryActionStyle() {
    return FilledButton.styleFrom(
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
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.label,
    required this.amount,
    required this.amountColor,
  });

  final String label;
  final String amount;
  final Color amountColor;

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
            amount,
            style: AppTypography.headlineMd(color: amountColor).copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentItemCard extends StatelessWidget {
  const _PaymentItemCard({
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.badgeBg,
    required this.badgeText,
    required this.detailLabel,
    required this.amount,
    required this.amountColor,
    this.footer,
  });

  final String title;
  final String subtitle;
  final String statusLabel;
  final Color badgeBg;
  final Color badgeText;
  final String detailLabel;
  final String amount;
  final Color amountColor;
  final Widget? footer;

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
              const SizedBox(width: AppSpacing.gutterSm),
              AdminStatusBadge(
                label: statusLabel,
                backgroundColor: badgeBg,
                textColor: badgeText,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    detailLabel,
                    style: AppTypography.bodySm(
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Text(
                  amount,
                  style: AppTypography.metricMd(color: amountColor).copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (footer != null) ...<Widget>[
            const SizedBox(height: AppSpacing.gutterMd),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _EmptyPaymentCard extends StatelessWidget {
  const _EmptyPaymentCard({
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
            Icons.payments_outlined,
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