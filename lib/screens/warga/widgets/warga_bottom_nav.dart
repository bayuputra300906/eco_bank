import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Tab aktif pada navigasi bawah Warga EcoBank.
enum WargaNavTab {
  beranda,
  setor,
  dompet,
  riwayat,
  profil,
}

/// Bottom navigation bar Warga sesuai `dashboard_warga.html` & `kategori_sampah.html`.
class WargaBottomNav extends StatelessWidget {
  const WargaBottomNav({
    super.key,
    required this.activeTab,
    this.onTabSelected,
  });

  final WargaNavTab activeTab;
  final ValueChanged<WargaNavTab>? onTabSelected;

  static const List<({WargaNavTab tab, String label, IconData activeIcon, IconData icon})>
      _items = [
    (
      tab: WargaNavTab.beranda,
      label: 'Beranda',
      activeIcon: Icons.home,
      icon: Icons.home_outlined,
    ),
    (
      tab: WargaNavTab.setor,
      label: 'Setor',
      activeIcon: Icons.recycling,
      icon: Icons.recycling_outlined,
    ),
    (
      tab: WargaNavTab.dompet,
      label: 'Dompet',
      activeIcon: Icons.account_balance_wallet,
      icon: Icons.account_balance_wallet_outlined,
    ),
    (
      tab: WargaNavTab.riwayat,
      label: 'Riwayat',
      activeIcon: Icons.receipt_long,
      icon: Icons.receipt_long_outlined,
    ),
    (
      tab: WargaNavTab.profil,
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
              padding: const EdgeInsets.all(AppSpacing.gutterSm),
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
