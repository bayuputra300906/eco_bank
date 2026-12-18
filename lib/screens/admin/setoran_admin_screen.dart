import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

enum _SetoranStatusFilter {
  menunggu,
  disetujui,
  ditolak,
}

/// Halaman Verifikasi Setoran Admin untuk tab `Setoran`.
///
/// Mengikuti spesifikasi fitur Verifikasi Setoran di `PRD.md` serta gaya
/// komponen dari `dashboard_admin.html` dan `pembayaran_admin.html`.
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
  _SetoranStatusFilter _activeFilter = _SetoranStatusFilter.menunggu;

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
                          _buildStatusTabs(),
                          const SizedBox(height: AppSpacing.gutterLg),
                          _buildDepositList(),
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
            child: _SetoranSummaryCard(
              label: 'Menunggu Verifikasi',
              value: '5 pengajuan',
              valueColor: AppColors.lightOnSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _SetoranSummaryCard(
              label: 'Selesai Hari Ini',
              value: '18 setoran',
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

  Widget _buildDepositList() {
    switch (_activeFilter) {
      case _SetoranStatusFilter.menunggu:
        return Column(
          children: const <Widget>[
            _PendingDepositVerifyCard(
              citizenName: 'Siti Aminah',
              categorySummary: 'Setor Kardus • Perkiraan 7,5 kg',
              paymentMethod: 'Metode: Simpan ke Saldo EcoBank',
              initialWeightText: '7.5',
              pricePerKg: 3200,
            ),
            SizedBox(height: AppSpacing.gutterSm),
            _PendingDepositVerifyCard(
              citizenName: 'Budi Santoso',
              categorySummary: 'Setor Kardus • Perkiraan 5,0 kg',
              paymentMethod: 'Metode: Simpan ke Saldo EcoBank',
              initialWeightText: '5.0',
              pricePerKg: 3200,
            ),
          ],
        );
      case _SetoranStatusFilter.disetujui:
        return const _ResolvedDepositCard(
          citizenName: 'Budi Santoso',
          subtitle: 'Setor Plastik & Logam • Aktual 6,4 kg',
          methodNote: 'Masuk ke Saldo EcoBank • 15 Des 2026',
          totalAmount: 'Rp 38.400',
          statusLabel: 'Disetujui',
          badgeBg: AppColors.successContainer,
          badgeText: AppColors.onSuccessContainer,
          amountColor: AppColors.lightPrimary,
        );
      case _SetoranStatusFilter.ditolak:
        return const _ResolvedDepositCard(
          citizenName: 'Rahmat Hidayat',
          subtitle: 'Setor Kertas • Perkiraan 3,0 kg',
          methodNote: 'Alasan: Kertas masih basah dan tercampur residu',
          totalAmount: 'Rp 0',
          statusLabel: 'Ditolak',
          badgeBg: AppColors.lightErrorContainer,
          badgeText: AppColors.lightOnErrorContainer,
          amountColor: AppColors.lightOnSurface,
        );
    }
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
    required this.citizenName,
    required this.categorySummary,
    required this.paymentMethod,
    required this.initialWeightText,
    required this.pricePerKg,
  });

  final String citizenName;
  final String categorySummary;
  final String paymentMethod;
  final String initialWeightText;
  final int pricePerKg;

  @override
  State<_PendingDepositVerifyCard> createState() =>
      _PendingDepositVerifyCardState();
}

class _PendingDepositVerifyCardState extends State<_PendingDepositVerifyCard> {
  late final TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(text: widget.initialWeightText);
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  int get _calculatedTotal {
    final double kg =
        double.tryParse(_weightController.text.replaceAll(',', '.')) ?? 0.0;
    return (kg * widget.pricePerKg).round().clamp(0, 100000000);
  }

  String _formatRupiah(int amount) {
    final String digits = amount.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int reverseIdx = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIdx > 1 && reverseIdx % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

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
                      widget.citizenName,
                      style: AppTypography.titleMd(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      widget.categorySummary,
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
          Container(
            padding: const EdgeInsets.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.lightSurfaceContainerLow,
              borderRadius: AppRadius.borderDefault,
              border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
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
                    widget.paymentMethod,
                    style: AppTypography.bodySm(
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  'Lihat Foto',
                  style: AppTypography.labelSm(color: AppColors.lightPrimary),
                ),
              ],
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
                      'Total (${_formatRupiah(widget.pricePerKg)}/kg)',
                      style: AppTypography.bodySm(
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      _formatRupiah(_calculatedTotal),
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
    required this.citizenName,
    required this.subtitle,
    required this.methodNote,
    required this.totalAmount,
    required this.statusLabel,
    required this.badgeBg,
    required this.badgeText,
    required this.amountColor,
  });

  final String citizenName;
  final String subtitle;
  final String methodNote;
  final String totalAmount;
  final String statusLabel;
  final Color badgeBg;
  final Color badgeText;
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
                      citizenName,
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
                    methodNote,
                    style: AppTypography.bodySm(
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Text(
                  totalAmount,
                  style: AppTypography.metricMd(color: amountColor).copyWith(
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
