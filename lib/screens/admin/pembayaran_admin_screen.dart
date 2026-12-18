import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

enum _PembayaranSegment {
  tunai,
  penarikan,
  transfer,
}

/// Halaman Pembayaran Admin sesuai referensi `design_ref/pembayaran_admin.html`.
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
  _PembayaranSegment _activeSegment = _PembayaranSegment.tunai;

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
                          _buildSummaryRow(),
                          const SizedBox(height: AppSpacing.gutterLg),
                          _buildSegmentTabs(),
                          const SizedBox(height: AppSpacing.gutterLg),
                          _buildActivePanel(),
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
          const AdminNotificationButton(),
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
            child: _SummaryBox(
              label: 'Menunggu Diserahkan',
              amount: 'Rp 185.000',
              amountColor: AppColors.lightOnSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _SummaryBox(
              label: 'Selesai Hari Ini',
              amount: 'Rp 420.500',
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

  Widget _buildActivePanel() {
    switch (_activeSegment) {
      case _PembayaranSegment.tunai:
        return _buildTunaiPanel();
      case _PembayaranSegment.penarikan:
        return _buildPenarikanPanel();
      case _PembayaranSegment.transfer:
        return _buildTransferPanel();
    }
  }

  Widget _buildTunaiPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _PaymentItemCard(
          title: 'Dewi Lestari',
          subtitle: 'Setor Plastik & Kardus • 12,0 kg',
          statusLabel: 'Menunggu',
          badgeBg: AppColors.warningContainer,
          badgeText: AppColors.onWarningContainer,
          detailLabel: 'Nominal Pembayaran Tunai',
          amount: 'Rp 40.500',
          amountColor: AppColors.lightPrimary,
          footer: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {},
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
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        const _PaymentItemCard(
          title: 'Hendra Wijaya',
          subtitle: 'Setor Logam • 4,5 kg',
          statusLabel: 'Berhasil',
          badgeBg: AppColors.successContainer,
          badgeText: AppColors.onSuccessContainer,
          detailLabel: 'Dibayar tunai hari ini, 10:15 WIB',
          amount: 'Rp 65.250',
          amountColor: AppColors.lightOnSurface,
        ),
      ],
    );
  }

  Widget _buildPenarikanPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _PaymentItemCard(
          title: 'Budi Santoso',
          subtitle: 'Ambil di Unit Melati 04 • Hari ini',
          statusLabel: 'Menunggu',
          badgeBg: AppColors.warningContainer,
          badgeText: AppColors.onWarningContainer,
          detailLabel: 'Nominal Penarikan',
          amount: 'Rp 100.000',
          amountColor: AppColors.lightOnSurface,
          footer: Row(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  onPressed: () {},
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
                  onPressed: () {},
                  style: _primaryActionStyle(),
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
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        _PaymentItemCard(
          title: 'Siti Aminah',
          subtitle: 'Disetujui • Menunggu serah terima',
          statusLabel: 'Disetujui',
          badgeBg: AppColors.lightPrimaryContainer,
          badgeText: AppColors.lightOnPrimaryContainer,
          detailLabel: 'Nominal Penarikan',
          amount: 'Rp 44.500',
          amountColor: AppColors.lightPrimary,
          footer: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {},
              style: _primaryActionStyle(),
              child: Text(
                'Konfirmasi Uang Diserahkan',
                style: AppTypography.labelLg(color: AppColors.lightOnPrimary),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransferPanel() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _PaymentItemCard(
          title: 'Rina Putri • Bank BRI',
          subtitle: 'Ref: ECO-TRF-20261217-019',
          statusLabel: 'Menunggu',
          badgeBg: AppColors.warningContainer,
          badgeText: AppColors.onWarningContainer,
          detailLabel: 'Nominal Transfer',
          amount: 'Rp 120.000',
          amountColor: AppColors.lightOnSurface,
          compactGap: true,
        ),
        SizedBox(height: AppSpacing.gutterSm),
        _PaymentItemCard(
          title: 'Budi Santoso • Bank BCA',
          subtitle: 'Ref: ECO-TRF-20261212-084',
          statusLabel: 'Berhasil',
          badgeBg: AppColors.successContainer,
          badgeText: AppColors.onSuccessContainer,
          detailLabel: 'Nominal Transfer',
          amount: 'Rp 50.000',
          amountColor: AppColors.lightPrimary,
          compactGap: true,
        ),
      ],
    );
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
    this.compactGap = false,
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
  final bool compactGap;

  @override
  Widget build(BuildContext context) {
    final double gap = compactGap ? AppSpacing.gutterSm : AppSpacing.gutterMd;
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
          SizedBox(height: gap),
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
            SizedBox(height: gap),
            footer!,
          ],
        ],
      ),
    );
  }
}
