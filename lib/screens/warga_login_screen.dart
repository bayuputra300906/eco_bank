import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'admin_login_screen.dart';
import 'warga/warga_main_shell.dart';

/// Halaman masuk (login) khusus akun Warga EcoBank.
///
/// Mengikuti layout, warna, tipografi, border-radius, dan spacing dari
/// `DESIGN.md` serta referensi `login_warga.html`.
class WargaLoginScreen extends StatefulWidget {
  const WargaLoginScreen({super.key});

  @override
  State<WargaLoginScreen> createState() => _WargaLoginScreenState();
}

class _WargaLoginScreenState extends State<WargaLoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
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
                'Masuk ke Akun Warga',
                style: AppTypography.headlineLg(
                  color: AppColors.lightOnSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                'Pantau setoran sampah dan kelola saldo tabungan Anda.',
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
          _buildIdentifierField(),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildPasswordField(),
          const SizedBox(height: AppSpacing.gutterLg),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildIdentifierField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Email atau Nomor Telepon',
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        TextField(
          controller: _identifierController,
          keyboardType: TextInputType.text,
          style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
          decoration: _inputDecoration(
            hintText: 'contoh@email.com atau 0812xxxx',
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                'Kata Sandi',
                style: AppTypography.labelLg(color: AppColors.lightOnSurface),
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            GestureDetector(
              onTap: () {},
              child: Text(
                'Lupa kata sandi?',
                style: AppTypography.labelSm(color: AppColors.lightPrimary),
              ),
            ),
          ],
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
              builder: (_) => const WargaMainShell(),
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
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'Belum punya akun EcoBank? ',
                style: AppTypography.bodyMd(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'Daftar akun',
                  style: AppTypography.labelLg(color: AppColors.lightPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AdminLoginScreen(),
                ),
              );
            },
            child: Text(
              'Masuk sebagai Admin',
              style: AppTypography.labelSm(color: AppColors.lightPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
