import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Tab aktif pada navigasi bawah Admin EcoBank.
enum AdminNavTab {
  dashboard,
  setoran,
  pembayaran,
  warga,
  profil,
}

/// Bottom navigation bar Admin sesuai `dashboard_admin.html`,
/// `pembayaran_admin.html`, `manajemen_warga.html`, dan `profil_admin.html`.
class AdminBottomNav extends StatelessWidget {
  const AdminBottomNav({
    super.key,
    required this.activeTab,
    this.onTabSelected,
  });

  final AdminNavTab activeTab;
  final ValueChanged<AdminNavTab>? onTabSelected;

  static const List<
      ({
        AdminNavTab tab,
        String label,
        IconData activeIcon,
        IconData icon,
      })> _items = [
    (
      tab: AdminNavTab.dashboard,
      label: 'Dashboard',
      activeIcon: Icons.dashboard,
      icon: Icons.dashboard_outlined,
    ),
    (
      tab: AdminNavTab.setoran,
      label: 'Setoran',
      activeIcon: Icons.inventory_2,
      icon: Icons.inventory_2_outlined,
    ),
    (
      tab: AdminNavTab.pembayaran,
      label: 'Pembayaran',
      activeIcon: Icons.payments,
      icon: Icons.payments_outlined,
    ),
    (
      tab: AdminNavTab.warga,
      label: 'Warga',
      activeIcon: Icons.group,
      icon: Icons.group_outlined,
    ),
    (
      tab: AdminNavTab.profil,
      label: 'Profil',
      activeIcon: Icons.person,
      icon: Icons.person_outline,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        border: Border(
          top: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.mobileViewportWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXs,
                vertical: AppSpacing.gutterSm,
              ),
              child: Row(
                children: _items.map((item) {
                  final bool isActive = item.tab == activeTab;
                  final Color color = isActive
                      ? AppColors.lightPrimary
                      : AppColors.lightOnSurfaceVariant;

                  return Expanded(
                    child: InkWell(
                      onTap: () => onTabSelected?.call(item.tab),
                      borderRadius: AppRadius.borderDefault,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.gutterXs,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              isActive ? item.activeIcon : item.icon,
                              size: 22,
                              color: color,
                            ),
                            const SizedBox(height: AppSpacing.gutterXs),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSm(color: color),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
