import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'form_setor_screen.dart';
import 'widgets/warga_bottom_nav.dart';

/// Halaman Kategori Sampah Warga sesuai referensi `design_ref/kategori_sampah.html`.
class KategoriSampahScreen extends StatelessWidget {
  const KategoriSampahScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<WargaNavTab>? onSelectTab;

  static const List<
      ({
        String name,
        String description,
        String price,
        IconData icon,
      })> _categories = [
    (
      name: 'Plastik',
      description: 'Botol PET, gelas plastik, kemasan bersih',
      price: 'Rp 3.500',
      icon: Icons.local_drink_outlined,
    ),
    (
      name: 'Kertas',
      description: 'Kertas HVS, buku bekas, koran kering',
      price: 'Rp 2.800',
      icon: Icons.description_outlined,
    ),
    (
      name: 'Kardus',
      description: 'Kardus kemasan, karton lipat kering',
      price: 'Rp 3.200',
      icon: Icons.inventory_2_outlined,
    ),
    (
      name: 'Logam',
      description: 'Kaleng aluminium, besi ringan, tembaga',
      price: 'Rp 14.500',
      icon: Icons.hardware_outlined,
    ),
    (
      name: 'Kaca',
      description: 'Botol kaca utuh, toples kaca bersih',
      price: 'Rp 1.200',
      icon: Icons.wine_bar_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: showBottomNav
          ? WargaBottomNav(
              activeTab: WargaNavTab.setor,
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
                          _buildInfoBanner(),
                          const SizedBox(height: AppSpacing.gutterLg),
                          _buildCategoryList(context),
                          const SizedBox(height: AppSpacing.gutterLg),
                          _buildPrimaryCta(context),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Kategori Sampah',
            style: AppTypography.headlineLg(color: AppColors.lightOnSurface),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            'Pilih jenis sampah terpilah yang ingin disetorkan hari ini.',
            style: AppTypography.bodyMd(color: AppColors.lightOnSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: const BoxDecoration(
        color: AppColors.lightPrimaryContainer,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.info_outline,
            size: 22,
            color: AppColors.lightOnPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Expanded(
            child: Text(
              'Harga di bawah adalah acuan per kilogram. Nilai akhir dihitung sesuai berat aktual penimbangan pengelola.',
              style: AppTypography.bodySm(
                color: AppColors.lightOnPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context) {
    return Column(
      children: List<Widget>.generate(_categories.length, (int index) {
        final item = _categories[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < _categories.length - 1 ? AppSpacing.gutterSm : 0,
          ),
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FormSetorScreen(initialCategoryName: item.name),
                ),
              );
            },
            borderRadius: AppRadius.borderMd,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.gutterLg),
              decoration: BoxDecoration(
                color: AppColors.lightSurfaceContainerLowest,
                borderRadius: AppRadius.borderMd,
                border: Border.all(
                  color: AppColors.lightOutlineVariant,
                  width: 1,
                ),
                boxShadow: AppShadows.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.lightPrimaryContainer,
                            borderRadius: AppRadius.borderMd,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            item.icon,
                            size: 24,
                            color: AppColors.lightOnPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                item.name,
                                style: AppTypography.titleMd(
                                  color: AppColors.lightOnSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
                              Text(
                                item.description,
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
                  const SizedBox(width: AppSpacing.gutterMd),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        item.price,
                        style: AppTypography.metricMd(
                          color: AppColors.lightPrimary,
                        ).copyWith(
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        'per kg',
                        style: AppTypography.bodySm(
                          color: AppColors.lightOnSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPrimaryCta(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: AppRadius.borderDefault,
            boxShadow: AppShadows.sm,
          ),
          child: FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FormSetorScreen(),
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.add_circle_outline,
                  size: 20,
                  color: AppColors.lightOnPrimary,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Text(
                  'Buat Pengajuan Setoran',
                  style: AppTypography.labelLg(
                    color: AppColors.lightOnPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
