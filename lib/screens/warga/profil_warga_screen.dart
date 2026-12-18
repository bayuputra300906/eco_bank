import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/warga_bottom_nav.dart';

/// Halaman Profil Warga sesuai referensi `design_ref/profil_warga.html`.
class ProfilWargaScreen extends StatelessWidget {
  const ProfilWargaScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<WargaNavTab>? onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: showBottomNav
          ? WargaBottomNav(
              activeTab: WargaNavTab.profil,
              onTabSelected: onSelectTab,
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
                          _buildIdentityCard(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildPersonalInfoCard(),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildMenuSection(
                            title: 'Pengaturan Akun',
                            items: const <({IconData icon, String label})>[
                              (
                                icon: Icons.edit_outlined,
                                label: 'Ubah Data Profil',
                              ),
                              (
                                icon: Icons.account_balance_outlined,
                                label: 'Rekening Bank Tersimpan',
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildMenuSection(
                            title: 'Keamanan',
                            items: const <({IconData icon, String label})>[
                              (
                                icon: Icons.lock_outline,
                                label: 'Ubah Kata Sandi',
                              ),
                              (
                                icon: Icons.pin_outlined,
                                label: 'PIN Penarikan & Transfer',
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildLogoutButton(),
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
          Text(
            'Profil Saya',
            style: AppTypography.headlineLg(color: AppColors.lightOnSurface),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterSm,
              vertical: 2,
            ),
            decoration: const BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: AppRadius.borderFull,
            ),
            child: Text(
              'Warga Terverifikasi',
              style: AppTypography.labelSm(
                color: AppColors.onSuccessContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityCard() {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightPrimaryContainer,
              border: Border.all(
                color: AppColors.lightOutlineVariant,
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              'BS',
              style: AppTypography.headlineMd(
                color: AppColors.lightOnPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.gutterLg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Budi Santoso',
                  style: AppTypography.headlineMd(
                    color: AppColors.lightOnSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'budi.santoso@email.com',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  '0812-3456-7890',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Informasi Pribadi',
            style: AppTypography.titleMd(color: AppColors.lightOnSurface),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          _InfoRow(
            icon: Icons.mail_outline,
            label: 'Email',
            value: 'budi.santoso@email.com',
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
              ),
            ),
            child: _InfoRow(
              icon: Icons.call_outlined,
              label: 'Nomor Telepon',
              value: '0812-3456-7890',
              tabular: true,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
              ),
            ),
            child: _InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Alamat',
              value: 'Jl. Melati No. 14, RT 04/02, Kel. Sukamaju',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection({
    required String title,
    required List<({IconData icon, String label})> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: AppTypography.titleMd(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          decoration: BoxDecoration(
            color: AppColors.lightSurfaceContainerLowest,
            borderRadius: AppRadius.borderMd,
            border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
            boxShadow: AppShadows.sm,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: List<Widget>.generate(items.length, (int index) {
              final item = items[index];
              return Container(
                decoration: index > 0
                    ? const BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: AppColors.lightOutlineVariant,
                            width: 1,
                          ),
                        ),
                      )
                    : null,
                child: InkWell(
                  onTap: () {},
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.gutterMd),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              Icon(
                                item.icon,
                                size: 20,
                                color: AppColors.lightPrimary,
                              ),
                              const SizedBox(width: AppSpacing.gutterMd),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: AppTypography.bodyMd(
                                    color: AppColors.lightOnSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: AppColors.lightOnSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.lightErrorContainer,
            foregroundColor: AppColors.lightOnErrorContainer,
            elevation: 0,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterLg,
              vertical: AppSpacing.gutterMd,
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.borderDefault,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.logout,
                size: 20,
                color: AppColors.lightOnErrorContainer,
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Text(
                'Keluar dari Akun',
                style: AppTypography.labelLg(
                  color: AppColors.lightOnErrorContainer,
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
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: AppColors.lightPrimary),
        ),
        const SizedBox(width: AppSpacing.gutterMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: AppTypography.bodySm(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: AppTypography.bodyMd(
                  color: AppColors.lightOnSurface,
                ).copyWith(
                  fontFeatures: tabular
                      ? const <FontFeature>[FontFeature.tabularFigures()]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
