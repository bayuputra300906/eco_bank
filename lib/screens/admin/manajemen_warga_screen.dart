import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

/// Halaman Manajemen Warga Admin sesuai referensi `design_ref/manajemen_warga.html`.
class ManajemenWargaScreen extends StatefulWidget {
  const ManajemenWargaScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<AdminNavTab>? onSelectTab;

  @override
  State<ManajemenWargaScreen> createState() => _ManajemenWargaScreenState();
}

class _ManajemenWargaScreenState extends State<ManajemenWargaScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _activeStatus = 'all';

  static const List<({String id, String label})> _filters = [
    (id: 'all', label: 'Semua (184)'),
    (id: 'aktif', label: 'Aktif'),
    (id: 'nonaktif', label: 'Nonaktif'),
  ];

  static const List<
      ({
        String initials,
        String name,
        String phoneAndRt,
        String searchKey,
        String status,
        bool isActive,
        String totalDeposit,
        String balance,
      })> _citizens = [
    (
      initials: 'BS',
      name: 'Budi Santoso',
      phoneAndRt: '0812-3456-7890 • RT 04/02',
      searchKey: 'budi santoso 081234567890',
      status: 'Aktif',
      isActive: true,
      totalDeposit: '42,5 kg',
      balance: 'Rp 245.500',
    ),
    (
      initials: 'SA',
      name: 'Siti Aminah',
      phoneAndRt: '0856-9876-5432 • RT 01/02',
      searchKey: 'siti aminah 085698765432',
      status: 'Aktif',
      isActive: true,
      totalDeposit: '31,8 kg',
      balance: 'Rp 144.500',
    ),
    (
      initials: 'AW',
      name: 'Agus Wijaya',
      phoneAndRt: '0813-4455-6677 • RT 03/02',
      searchKey: 'agus wijaya 081344556677',
      status: 'Aktif',
      isActive: true,
      totalDeposit: '19,2 kg',
      balance: 'Rp 75.000',
    ),
    (
      initials: 'RH',
      name: 'Rahmat Hidayat',
      phoneAndRt: '0878-1122-3344 • RT 05/02',
      searchKey: 'rahmat hidayat 087811223344',
      status: 'Nonaktif',
      isActive: false,
      totalDeposit: '4,0 kg',
      balance: 'Rp 0',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<
      ({
        String initials,
        String name,
        String phoneAndRt,
        String searchKey,
        String status,
        bool isActive,
        String totalDeposit,
        String balance,
      })> get _filteredCitizens {
    final String query = _searchController.text.trim().toLowerCase();
    return _citizens.where((item) {
      final bool matchStatus =
          _activeStatus == 'all' ||
          (_activeStatus == 'aktif' && item.isActive) ||
          (_activeStatus == 'nonaktif' && !item.isActive);
      final bool matchQuery = query.isEmpty || item.searchKey.contains(query);
      return matchStatus && matchQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final citizens = _filteredCitizens;

    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: widget.showBottomNav
          ? AdminBottomNav(
              activeTab: AdminNavTab.warga,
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
                          _buildSearchBar(),
                          const SizedBox(height: AppSpacing.gutterLg),
                          _buildStatusFilters(),
                          const SizedBox(height: AppSpacing.gutterLg),
                          Column(
                            children: List<Widget>.generate(citizens.length, (
                              int index,
                            ) {
                              final item = citizens[index];
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index < citizens.length - 1
                                      ? AppSpacing.gutterSm
                                      : 0,
                                ),
                                child: _CitizenCard(item: item),
                              );
                            }),
                          ),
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
                      'Manajemen Warga',
                      style: AppTypography.headlineLg(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                    const AdminRoleBadge(label: 'Pengelola'),
                  ],
                ),
                Text(
                  '184 warga terdaftar di Unit Melati 04',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightPrimary,
              boxShadow: AppShadows.sm,
            ),
            child: IconButton(
              onPressed: () {},
              padding: EdgeInsets.zero,
              tooltip: 'Tambah warga baru',
              icon: const Icon(
                Icons.person_add_outlined,
                size: 20,
                color: AppColors.lightOnPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    const OutlineInputBorder baseBorder = OutlineInputBorder(
      borderRadius: AppRadius.borderMd,
      borderSide: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
    );
    const OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: AppRadius.borderMd,
      borderSide: BorderSide(color: AppColors.lightPrimary, width: 1),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: AppRadius.borderMd,
        boxShadow: AppShadows.sm,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
        decoration: InputDecoration(
          hintText: 'Cari nama atau nomor telepon warga...',
          hintStyle: AppTypography.bodyMd(
            color: AppColors.lightOnSurfaceVariant,
          ),
          filled: true,
          fillColor: AppColors.lightSurfaceContainerLowest,
          isDense: true,
          contentPadding: const EdgeInsets.fromLTRB(
            0,
            AppSpacing.gutterMd,
            AppSpacing.gutterMd,
            AppSpacing.gutterMd,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 14, right: 10),
            child: Icon(
              Icons.search,
              size: 20,
              color: AppColors.lightOnSurfaceVariant,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 20,
          ),
          border: baseBorder,
          enabledBorder: baseBorder,
          focusedBorder: focusedBorder,
        ),
      ),
    );
  }

  Widget _buildStatusFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterXs),
      child: Row(
        children: List<Widget>.generate(_filters.length, (int index) {
          final filter = _filters[index];
          final bool isActive = _activeStatus == filter.id;
          return Padding(
            padding: EdgeInsets.only(
              right: index < _filters.length - 1 ? AppSpacing.gutterSm : 0,
            ),
            child: InkWell(
              onTap: () => setState(() {
                _activeStatus = filter.id;
              }),
              borderRadius: AppRadius.borderFull,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.lightPrimary
                      : AppColors.lightSurfaceContainerLowest,
                  borderRadius: AppRadius.borderFull,
                  border: isActive
                      ? null
                      : Border.all(
                          color: AppColors.lightOutlineVariant,
                          width: 1,
                        ),
                ),
                child: Text(
                  filter.label,
                  style: AppTypography.labelSm(
                    color: isActive
                        ? AppColors.lightOnPrimary
                        : AppColors.lightOnSurface,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _CitizenCard extends StatelessWidget {
  const _CitizenCard({required this.item});

  final ({
    String initials,
    String name,
    String phoneAndRt,
    String searchKey,
    String status,
    bool isActive,
    String totalDeposit,
    String balance,
  }) item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: AppRadius.borderMd,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.gutterMd),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: item.isActive
                              ? AppColors.lightPrimaryContainer
                              : AppColors.lightSurfaceContainerLow,
                          border: Border.all(
                            color: AppColors.lightOutlineVariant,
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          item.initials,
                          style: AppTypography.titleMd(
                            color: item.isActive
                                ? AppColors.lightOnPrimaryContainer
                                : AppColors.lightOnSurfaceVariant,
                          ),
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
                              item.phoneAndRt,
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
                AdminStatusBadge(
                  label: item.status,
                  backgroundColor: item.isActive
                      ? AppColors.successContainer
                      : AppColors.lightErrorContainer,
                  textColor: item.isActive
                      ? AppColors.onSuccessContainer
                      : AppColors.lightOnErrorContainer,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterSm),
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.lightOutlineVariant,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Total Setoran',
                          style: AppTypography.bodySm(
                            color: AppColors.lightOnSurfaceVariant,
                          ),
                        ),
                        Text(
                          item.totalDeposit,
                          style: AppTypography.metricSm(
                            color: AppColors.lightOnSurface,
                          ).copyWith(
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          'Saldo EcoBank',
                          style: AppTypography.bodySm(
                            color: AppColors.lightOnSurfaceVariant,
                          ),
                        ),
                        Text(
                          item.balance,
                          style: AppTypography.metricSm(
                            color: item.isActive
                                ? AppColors.lightPrimary
                                : AppColors.lightOnSurface,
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
            ),
          ],
        ),
      ),
    );
  }
}
