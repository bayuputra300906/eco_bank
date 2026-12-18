import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/setor_flow_scaffold.dart';

/// Halaman Formulir Setor Sampah Warga sesuai referensi `design_ref/form_setor.html`.
class FormSetorScreen extends StatefulWidget {
  const FormSetorScreen({super.key});

  @override
  State<FormSetorScreen> createState() => _FormSetorScreenState();
}

class _FormSetorScreenState extends State<FormSetorScreen> {
  static const List<({String label, int pricePerKg})> _categoryOptions = [
    (label: 'Kardus — Rp 3.200/kg', pricePerKg: 3200),
    (label: 'Plastik — Rp 3.500/kg', pricePerKg: 3500),
    (label: 'Kertas — Rp 2.800/kg', pricePerKg: 2800),
    (label: 'Logam — Rp 14.500/kg', pricePerKg: 14500),
    (label: 'Kaca — Rp 1.200/kg', pricePerKg: 1200),
  ];

  int _selectedPricePerKg = 3200;
  final TextEditingController _weightController = TextEditingController(
    text: '5.0',
  );
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int get _estimatedTotal {
    final normalized = _weightController.text.replaceAll(',', '.');
    final double kg = math.max(0.0, double.tryParse(normalized) ?? 0.0);
    return (_selectedPricePerKg * kg).round();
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
    return SetorFlowScaffold(
      title: 'Formulir Setor Sampah',
      subtitle: 'Langkah 1 dari 2 • Detail sampah',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildCategoryField(),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildWeightField(),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildPhotoUploadField(),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildNotesField(),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildEstimateCard(),
        ],
      ),
      footerButton: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () {},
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'Kirim Pengajuan',
                style: AppTypography.labelLg(color: AppColors.lightOnPrimary),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              const Icon(
                Icons.arrow_forward,
                size: 18,
                color: AppColors.lightOnPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Kategori Sampah',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        DropdownButtonFormField<int>(
          initialValue: _selectedPricePerKg,
          isExpanded: true,
          style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.lightOnSurfaceVariant,
          ),
          decoration: _fieldDecoration(),
          items: _categoryOptions
              .map(
                (option) => DropdownMenuItem<int>(
                  value: option.pricePerKg,
                  child: Text(option.label),
                ),
              )
              .toList(),
          onChanged: (int? value) {
            if (value == null) return;
            setState(() {
              _selectedPricePerKg = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildWeightField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Perkiraan Berat (kg)',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        TextField(
          controller: _weightController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          style: AppTypography.metricMd(color: AppColors.lightOnSurface)
              .copyWith(
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
          decoration: _fieldDecoration(
            contentPadding: const EdgeInsets.fromLTRB(
              AppSpacing.gutterMd,
              AppSpacing.gutterMd,
              AppSpacing.gutterLg,
              AppSpacing.gutterMd,
            ),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.gutterLg),
              child: Text(
                'kg',
                style: AppTypography.labelLg(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoUploadField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Foto Sampah',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        InkWell(
          onTap: () {},
          borderRadius: AppRadius.borderMd,
          child: CustomPaint(
            painter: const _DashedRoundedRectPainter(
              color: AppColors.lightOutline,
              radius: AppRadius.md,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.gutterXl),
              decoration: BoxDecoration(
                color: AppColors.lightSurfaceContainerLowest.withValues(
                  alpha: 0.96,
                ),
                borderRadius: AppRadius.borderMd,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.lightPrimaryContainer,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.add_a_photo_outlined,
                      size: 22,
                      color: AppColors.lightOnPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  Text(
                    'Unggah foto sampah',
                    textAlign: TextAlign.center,
                    style: AppTypography.labelLg(color: AppColors.lightPrimary),
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    'Ambil foto sampah yang sudah dipilah (JPG/PNG)',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySm(
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Catatan Tambahan (Opsional)',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        TextField(
          controller: _notesController,
          maxLines: 3,
          style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
          decoration: _fieldDecoration(
            hintText: 'Contoh: Kardus sudah dilipat rapi dan diikat tali rafia.',
          ),
        ),
      ],
    );
  }

  Widget _buildEstimateCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: const BoxDecoration(
        color: AppColors.lightPrimaryContainer,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Estimasi Nilai Sampah',
                  style: AppTypography.labelSm(
                    color: AppColors.lightOnPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Dihitung final saat ditimbang',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Text(
            _formatRupiah(_estimatedTotal),
            style: AppTypography.headlineMd(
              color: AppColors.lightOnPrimaryContainer,
            ).copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({
    String? hintText,
    EdgeInsetsGeometry? contentPadding,
    Widget? suffixIcon,
    BoxConstraints? suffixIconConstraints,
  }) {
    const OutlineInputBorder defaultBorder = OutlineInputBorder(
      borderRadius: AppRadius.borderDefault,
      borderSide: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
    );
    const OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: AppRadius.borderDefault,
      borderSide: BorderSide(color: AppColors.lightPrimary, width: 1),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: AppTypography.bodyMd(color: AppColors.lightOnSurfaceVariant),
      filled: true,
      fillColor: AppColors.lightSurfaceContainerLowest,
      isDense: true,
      contentPadding: contentPadding ?? AppSpacing.inputPadding,
      border: defaultBorder,
      enabledBorder: defaultBorder,
      focusedBorder: focusedBorder,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIconConstraints,
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 1.0;
    const double dashLength = 5.0;
    const double gapLength = 4.0;

    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final Path path = Path()..addRRect(rRect);

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double nextDistance = math.min(
          distance + dashLength,
          metric.length,
        );
        canvas.drawPath(metric.extractPath(distance, nextDistance), paint);
        distance = nextDistance + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
