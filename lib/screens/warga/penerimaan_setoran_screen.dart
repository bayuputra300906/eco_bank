import 'package:flutter/material.dart';

import '../../services/deposit_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'widgets/setor_flow_scaffold.dart';

/// Metode penerimaan dana hasil setoran sampah Warga.
enum MetodePenerimaanSetoran {
  saldo,
  tunai,
}

/// Halaman Pilihan Penerimaan Setoran sesuai referensi `design_ref/penerimaan_setoran.html`.
class PenerimaanSetoranScreen extends StatefulWidget {
  const PenerimaanSetoranScreen({
    super.key,
    required this.categoryName,
    required this.pricePerKg,
    required this.estimatedWeightKg,
    required this.estimatedTotal,
    required this.selectedDate,
    this.notes = '',
  });

  final String categoryName;
  final int pricePerKg;
  final double estimatedWeightKg;
  final int estimatedTotal;
  final DateTime selectedDate;
  final String notes;

  @override
  State<PenerimaanSetoranScreen> createState() =>
      _PenerimaanSetoranScreenState();
}

class _PenerimaanSetoranScreenState extends State<PenerimaanSetoranScreen> {
  final DepositService _depositService = const DepositService();
  MetodePenerimaanSetoran _selectedMethod = MetodePenerimaanSetoran.saldo;
  bool _isSubmitting = false;

  Future<void> _submitDeposit() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
    });

    final String method =
        _selectedMethod == MetodePenerimaanSetoran.saldo ? 'saldo' : 'tunai';

    try {
      await _depositService.saveDeposit(
        jenisSampah: widget.categoryName,
        hargaPerKg: widget.pricePerKg,
        beratKg: widget.estimatedWeightKg,
        totalNilai: widget.estimatedTotal,
        tanggal: widget.selectedDate,
        metodePenerimaan: method,
        catatan: widget.notes,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              method == 'saldo'
                  ? 'Pengajuan setoran terkirim! Menunggu verifikasi admin sebelum saldo bertambah.'
                  : 'Pengajuan setoran tunai terkirim! Menunggu verifikasi admin.',
            ),
          ),
        );
      Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan setoran. Silakan coba lagi.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SetorFlowScaffold(
      title: 'Penerimaan Hasil Setoran',
      subtitle: 'Langkah 2 dari 2 • Pilih metode terima dana',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildSummaryCard(),
          const SizedBox(height: AppSpacing.gutterXl),
          _buildMethodSection(),
          const SizedBox(height: AppSpacing.gutterXl),
          _buildVerificationNote(),
        ],
      ),
      footerButton: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _isSubmitting ? null : _submitDeposit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.lightPrimary,
            foregroundColor: AppColors.lightOnPrimary,
            elevation: 0,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterXl,
              vertical: AppSpacing.gutterMd,
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.borderDefault,
            ),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.lightOnPrimary,
                  ),
                )
              : Text(
                  'Konfirmasi Pengajuan Setoran',
                  style: AppTypography.labelLg(color: AppColors.lightOnPrimary),
                ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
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
                    Icons.inventory_2_outlined,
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
                        'Setor ${widget.categoryName}',
                        style: AppTypography.titleMd(
                          color: AppColors.lightOnSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        '${AppFormatters.formatWeight(widget.estimatedWeightKg)} kg • ${AppFormatters.formatDate(widget.selectedDate)}',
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                'Total Nilai',
                style: AppTypography.bodySm(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                AppFormatters.formatRupiah(widget.estimatedTotal),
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
        ],
      ),
    );
  }

  Widget _buildMethodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Bagaimana Anda ingin menerima hasilnya?',
          style: AppTypography.titleMd(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        _MethodOptionCard(
          title: 'Simpan ke Saldo EcoBank',
          badgeLabel: 'Praktis',
          badgeBg: AppColors.lightPrimaryContainer,
          badgeTextColor: AppColors.lightOnPrimaryContainer,
          description:
              'Hasil setoran akan masuk ke saldo dompet digital EcoBank setelah diverifikasi dan disetujui oleh admin.',
          isSelected: _selectedMethod == MetodePenerimaanSetoran.saldo,
          onTap: () => setState(() {
            _selectedMethod = MetodePenerimaanSetoran.saldo;
          }),
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        _MethodOptionCard(
          title: 'Terima Pembayaran Tunai',
          badgeLabel: 'Langsung',
          badgeBg: AppColors.lightSurfaceContainerLow,
          badgeTextColor: AppColors.lightOnSurfaceVariant,
          description:
              'Uang tunai diberikan langsung oleh petugas pengelola di lokasi bank sampah. Tidak menambah saldo aplikasi.',
          isSelected: _selectedMethod == MetodePenerimaanSetoran.tunai,
          onTap: () => setState(() {
            _selectedMethod = MetodePenerimaanSetoran.tunai;
          }),
        ),
      ],
    );
  }

  Widget _buildVerificationNote() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: const BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.verified_user_outlined,
              size: 20,
              color: AppColors.onWarningContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Expanded(
            child: Text(
              'Pastikan data berat dan jenis sampah sudah sesuai sebelum mengonfirmasi setoran.',
              style: AppTypography.bodySm(color: AppColors.onWarningContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodOptionCard extends StatelessWidget {
  const _MethodOptionCard({
    required this.title,
    required this.badgeLabel,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String badgeLabel;
  final Color badgeBg;
  final Color badgeTextColor;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderLg,
      child: AnimatedContainer(
        duration: AppMotion.stateChangeDuration,
        curve: AppMotion.stateChangeCurve,
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        decoration: BoxDecoration(
          color: AppColors.lightSurfaceContainerLowest,
          borderRadius: AppRadius.borderLg,
          border: Border.all(
            color: isSelected
                ? AppColors.lightPrimary
                : AppColors.lightOutlineVariant,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: AppShadows.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.lightPrimary
                        : AppColors.lightOutline,
                    width: isSelected ? 5 : 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title,
                          style: AppTypography.titleMd(
                            color: AppColors.lightOnSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterSm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: AppRadius.borderFull,
                        ),
                        child: Text(
                          badgeLabel,
                          style: AppTypography.labelSm(color: badgeTextColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    description,
                    style: AppTypography.bodyMd(
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
