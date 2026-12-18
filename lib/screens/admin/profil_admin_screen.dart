import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

/// Halaman Profil Pengelola Admin sesuai referensi `design_ref/profil_admin.html`.
class ProfilAdminScreen extends StatelessWidget {
  const ProfilAdminScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<AdminNavTab>? onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: showBottomNav
          ? AdminBottomNav(
              activeTab: AdminNavTab.profil,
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
                          _buildMenuSection(
                            title: 'Pengaturan Operasional',
                            items: const <({IconData icon, String label})>[
                              (
                                icon: Icons.sell_outlined,
                                label: 'Manajemen Kategori & Harga Sampah',
                              ),
                              (
                                icon: Icons.assessment_outlined,
                                label: 'Laporan Transaksi & Statistik',
                              ),
                              (
                                icon: Icons.storefront_outlined,
                                label: 'Lokasi & Jam Operasional Unit',
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.gutterXl),
                          _buildMenuSection(
                            title: 'Keamanan',
                            items: const <({IconData icon, String label})>[
                              (
                                icon: Icons.lock_outline,
                                label: 'Ubah Kata Sandi Pengelola',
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
            'Profil Pengelola',
            style: AppTypography.headlineLg(color: AppColors.lightOnSurface),
          ),
          const AdminRoleBadge(label: 'Admin Unit'),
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
            decoration: const BoxDecoration(
              color: AppColors.lightPrimary,
              borderRadius: AppRadius.borderMd,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.eco_outlined,
              size: 32,
              color: AppColors.lightOnPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterLg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Unit Melati 04',
                  style: AppTypography.headlineMd(
                    color: AppColors.lightOnSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'pengelola@ecobank.id',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Petugas: Hendra Saputra',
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
                'Keluar dari Portal Admin',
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
