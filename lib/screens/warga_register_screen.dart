import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'warga/warga_main_shell.dart';

/// Halaman pendaftaran akun Warga EcoBank dengan Firebase Authentication.
///
/// Mengikuti token warna, tipografi, border-radius, dan spacing dari `DESIGN.md`
/// serta kelengkapan field dari `PRD.md`.
class WargaRegisterScreen extends StatefulWidget {
  const WargaRegisterScreen({super.key});

  @override
  State<WargaRegisterScreen> createState() => _WargaRegisterScreenState();
}

class _WargaRegisterScreenState extends State<WargaRegisterScreen> {
  final AuthService _authService = const AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (_isLoading) return;

    final String password = _passwordController.text;
    final String confirmPassword = _confirmPasswordController.text;
    if (password != confirmPassword) {
      _showMessage('Konfirmasi kata sandi tidak cocok.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.registerCitizen(
        fullName: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        password: password,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const WargaMainShell()),
        (Route<dynamic> route) => false,
      );
    } on AuthFailure catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.mobileViewportWidth,
              ),
              child: Padding(
                padding: AppSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildHeader(),
                    const SizedBox(height: AppSpacing.section),
                    _buildFormCard(),
                    const SizedBox(height: AppSpacing.gutterLg),
                    _buildFooter(),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.lightPrimary,
                borderRadius: AppRadius.borderMd,
                boxShadow: AppShadows.sm,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.eco_outlined,
                size: 26,
                color: AppColors.lightOnPrimary,
              ),
            ),
            const SizedBox(width: AppSpacing.gutterMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'EcoBank',
                  style: AppTypography.headlineMd(
                    color: AppColors.lightOnSurface,
                  ),
                ),
                Text(
                  'Bank Sampah Digital',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Daftar Akun Warga',
                style: AppTypography.headlineLg(
                  color: AppColors.lightOnSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                'Buat akun untuk menyetor sampah dan mengelola saldo digital Anda.',
                style: AppTypography.bodyMd(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderLg,
        border: Border.all(
          color: AppColors.lightOutlineVariant,
          width: 1,
        ),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildTextField(
            label: 'Nama Lengkap',
            controller: _nameController,
            hintText: 'Masukkan nama lengkap',
            keyboardType: TextInputType.name,
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildTextField(
            label: 'Email',
            controller: _emailController,
            hintText: 'Masukkan alamat email',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildTextField(
            label: 'Nomor Telepon (Opsional)',
            controller: _phoneController,
            hintText: 'Masukkan nomor telepon',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildTextField(
            label: 'Alamat (Opsional)',
            controller: _addressController,
            hintText: 'Masukkan alamat lengkap',
            keyboardType: TextInputType.streetAddress,
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildPasswordField(
            label: 'Kata Sandi',
            controller: _passwordController,
            hintText: 'Minimal 6 karakter',
            obscure: _obscurePassword,
            onToggle: () => setState(() {
              _obscurePassword = !_obscurePassword;
            }),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildPasswordField(
            label: 'Konfirmasi Kata Sandi',
            controller: _confirmPasswordController,
            hintText: 'Ulangi kata sandi',
            obscure: _obscureConfirmPassword,
            onToggle: () => setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            }),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isLoading ? null : _submitRegistration,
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
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.lightOnPrimary,
                      ),
                    )
                  : Text(
                      'Daftar',
                      style: AppTypography.labelLg(
                        color: AppColors.lightOnPrimary,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required TextInputType keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
          decoration: _inputDecoration(hintText: hintText),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
          decoration: _inputDecoration(
            hintText: hintText,
            contentPadding: const EdgeInsets.fromLTRB(
              AppSpacing.gutterMd,
              AppSpacing.gutterMd,
              AppSpacing.gutterSm,
              AppSpacing.gutterMd,
            ),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.gutterSm),
              child: SizedBox(
                width: 32,
                height: 32,
                child: IconButton(
                  onPressed: onToggle,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  splashRadius: 16,
                  tooltip: obscure
                      ? 'Tampilkan kata sandi'
                      : 'Sembunyikan kata sandi',
                  icon: Icon(
                    obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    EdgeInsetsGeometry? contentPadding,
    Widget? suffixIcon,
  }) {
    const OutlineInputBorder baseBorder = OutlineInputBorder(
      borderRadius: AppRadius.borderDefault,
      borderSide: BorderSide(
        color: AppColors.lightOutlineVariant,
        width: 1,
      ),
    );
    const OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: AppRadius.borderDefault,
      borderSide: BorderSide(
        color: AppColors.lightPrimary,
        width: 1,
      ),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: AppTypography.bodyMd(
        color: AppColors.lightOnSurfaceVariant,
      ),
      filled: true,
      fillColor: AppColors.lightSurface,
      isDense: true,
      contentPadding: contentPadding ?? AppSpacing.inputPadding,
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: focusedBorder,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIcon != null
          ? const BoxConstraints(minWidth: 40, minHeight: 32)
          : null,
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterSm),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text(
            'Sudah punya akun EcoBank? ',
            style: AppTypography.bodyMd(
              color: AppColors.lightOnSurfaceVariant,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Text(
              'Masuk',
              style: AppTypography.labelLg(color: AppColors.lightPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
