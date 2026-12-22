import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'admin/admin_main_shell.dart';
import 'warga_login_screen.dart';

/// Halaman masuk (login) khusus akun Admin/Pengelola EcoBank.
///
/// Mengikuti layout, warna, tipografi, border-radius, dan spacing dari
/// `DESIGN.md` serta referensi `design_ref/login_admin.html`.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: AppSpacing.mobileViewportWidth,
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: AppSpacing.pagePadding,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.gutterLg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                _buildBrandHeader(),
                                const SizedBox(height: AppSpacing.section),
                                _buildFormCard(),
                              ],
                            ),
                          ),
                          const Spacer(),
                          _buildFooter(),
                        ],
                      ),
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

  Widget _buildBrandHeader() {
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: AppSpacing.gutterSm,
                    runSpacing: AppSpacing.gutterXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        'EcoBank',
                        style: AppTypography.headlineMd(
                          color: AppColors.lightOnSurface,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterSm,
                          vertical: 2,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.lightPrimaryContainer,
                          borderRadius: AppRadius.borderFull,
                        ),
                        child: Text(
                          'Portal Pengelola',
                          style: AppTypography.labelSm(
                            color: AppColors.lightOnPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    'Administrasi Unit Bank Sampah',
                    style: AppTypography.bodySm(
                      color: AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                ],
              ),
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
                'Masuk Admin',
                style: AppTypography.headlineLg(
                  color: AppColors.lightOnSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                'Verifikasi setoran warga, atur harga sampah, dan kelola transaksi unit.',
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
          _buildEmailField(),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildPasswordField(),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Email Pengelola',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
          decoration: _inputDecoration(
            hintText: 'Masukkan email pengelola',
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Kata Sandi',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
          decoration: _inputDecoration(
            hintText: 'Masukkan kata sandi',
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
                  onPressed: _togglePasswordVisibility,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  splashRadius: 16,
                  tooltip: _obscurePassword
                      ? 'Tampilkan kata sandi'
                      : 'Sembunyikan kata sandi',
                  icon: Icon(
                    _obscurePassword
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

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const AdminMainShell(),
            ),
          );
        },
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
        child: Text(
          'Masuk',
          style: AppTypography.labelLg(color: AppColors.lightOnPrimary),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.gutterLg,
        bottom: AppSpacing.gutterSm,
      ),
      child: Column(
        children: <Widget>[
          Text(
            'Akses khusus petugas bank sampah terdaftar.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm(
              color: AppColors.lightOnSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          GestureDetector(
            onTap: () {
              final navigator = Navigator.of(context);
              if (navigator.canPop()) {
                navigator.pop();
              } else {
                navigator.pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const WargaLoginScreen(),
                  ),
                );
              }
            },
            child: Text(
              'Kembali ke Login Warga',
              style: AppTypography.labelSm(color: AppColors.lightPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
