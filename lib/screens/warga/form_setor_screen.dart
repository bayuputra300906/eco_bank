import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'penerimaan_setoran_screen.dart';
import 'widgets/setor_flow_scaffold.dart';

/// Halaman Formulir Setor Sampah Warga sesuai referensi `design_ref/form_setor.html`.
class FormSetorScreen extends StatefulWidget {
  const FormSetorScreen({
    super.key,
    this.initialCategoryName,
  });

  final String? initialCategoryName;

  @override
  State<FormSetorScreen> createState() => _FormSetorScreenState();
}

class _FormSetorScreenState extends State<FormSetorScreen> {
  static const List<({String name, String label, int pricePerKg})>
      _categoryOptions = [
    (name: 'Kardus', label: 'Kardus — Rp 3.200/kg', pricePerKg: 3200),
    (name: 'Plastik', label: 'Plastik — Rp 3.500/kg', pricePerKg: 3500),
    (name: 'Kertas', label: 'Kertas — Rp 2.800/kg', pricePerKg: 2800),
    (name: 'Logam', label: 'Logam — Rp 14.500/kg', pricePerKg: 14500),
    (name: 'Kaca', label: 'Kaca — Rp 1.200/kg', pricePerKg: 1200),
  ];

  final ImagePicker _imagePicker = ImagePicker();
  int? _selectedPricePerKg;
  DateTime? _selectedDate;
  Uint8List? _selectedPhotoBytes;
  String? _selectedPhotoName;

  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialCategoryName != null) {
      final matched = _categoryOptions.where(
        (opt) => opt.name == widget.initialCategoryName,
      );
      if (matched.isNotEmpty) {
        _selectedPricePerKg = matched.first.pricePerKg;
      }
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  ({String name, String label, int pricePerKg})? get _selectedCategory {
    if (_selectedPricePerKg == null) return null;
    return _categoryOptions.firstWhere(
      (opt) => opt.pricePerKg == _selectedPricePerKg,
    );
  }

  double get _estimatedWeightKg {
    final normalized = _weightController.text.replaceAll(',', '.');
    return math.max(0.0, double.tryParse(normalized) ?? 0.0);
  }

  int get _estimatedTotal {
    final int price = _selectedPricePerKg ?? 0;
    return (price * _estimatedWeightKg).round();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null) return;
    setState(() {
      _selectedDate = picked;
      _dateController.text = AppFormatters.formatDate(picked);
    });
  }

  Future<void> _pickPhoto() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (file == null) return;

      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() {
        _selectedPhotoBytes = bytes;
        _selectedPhotoName = file.name;
      });
    } catch (e) {
      if (!mounted) return;
      _showValidationError('Gagal memilih foto: $e');
    }
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _proceedToNextStep() {
    final selected = _selectedCategory;
    if (selected == null) {
      _showValidationError('Silakan pilih jenis sampah terlebih dahulu.');
      return;
    }
    final double kg = _estimatedWeightKg;
    if (kg <= 0) {
      _showValidationError('Masukkan perkiraan berat sampah lebih dari 0 kg.');
      return;
    }
    final DateTime? date = _selectedDate;
    if (date == null) {
      _showValidationError('Silakan pilih tanggal setoran.');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PenerimaanSetoranScreen(
          categoryName: selected.name,
          pricePerKg: selected.pricePerKg,
          estimatedWeightKg: kg,
          estimatedTotal: _estimatedTotal,
          selectedDate: date,
          notes: _notesController.text,
        ),
      ),
    );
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
          _buildDateField(),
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
          onPressed: _proceedToNextStep,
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
          hint: Text(
            'Pilih jenis sampah',
            style: AppTypography.bodyMd(
              color: AppColors.lightOnSurfaceVariant,
            ),
          ),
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
            hintText: '0.0',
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

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Tanggal Setoran',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        TextField(
          controller: _dateController,
          readOnly: true,
          onTap: _pickDate,
          style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
          decoration: _fieldDecoration(
            hintText: 'Pilih tanggal setoran',
            suffixIcon: const Padding(
              padding: EdgeInsets.only(right: AppSpacing.gutterMd),
              child: Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: AppColors.lightOnSurfaceVariant,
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
    final bool hasPhoto = _selectedPhotoBytes != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Foto Sampah',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Material(
          color: Colors.transparent,
          borderRadius: AppRadius.borderMd,
          child: InkWell(
            onTap: _pickPhoto,
            borderRadius: AppRadius.borderMd,
            child: CustomPaint(
              painter: const _DashedRoundedRectPainter(
                color: AppColors.lightOutline,
                radius: AppRadius.md,
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(
                  hasPhoto ? AppSpacing.gutterSm : AppSpacing.gutterXl,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightSurfaceContainerLowest.withValues(
                    alpha: 0.96,
                  ),
                  borderRadius: AppRadius.borderMd,
                ),
                child: hasPhoto
                    ? Column(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: AppRadius.borderDefault,
                            child: Image.memory(
                              _selectedPhotoBytes!,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  _selectedPhotoName ?? 'Foto terpilih',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySm(
                                    color: AppColors.lightOnSurfaceVariant,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _pickPhoto,
                                icon: const Icon(Icons.refresh, size: 16),
                                label: const Text('Ganti'),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Column(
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
                            style: AppTypography.labelLg(
                              color: AppColors.lightPrimary,
                            ),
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
            hintText: 'Tambahkan catatan kondisi sampah (opsional)',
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
                  'Dihitung dari berat × harga per kg',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Text(
            AppFormatters.formatRupiah(_estimatedTotal),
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