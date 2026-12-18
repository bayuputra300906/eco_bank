import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Model item transaksi / mutasi saldo Warga EcoBank.
@immutable
class WargaTransactionItem {
  const WargaTransactionItem({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.status,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.amountColor,
    required this.badgeBg,
    required this.badgeText,
    this.filterType = '',
  });

  final String title;
  final String subtitle;
  final String amount;
  final String status;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color amountColor;
  final Color badgeBg;
  final Color badgeText;
  final String filterType;
}

/// Kartu item transaksi / mutasi saldo sesuai `dashboard_warga.html`,
/// `dompet_digital.html`, dan `riwayat_warga.html`.
class WargaTransactionCard extends StatelessWidget {
  const WargaTransactionCard({
    super.key,
    required this.item,
    this.onTap,
  });

  final WargaTransactionItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: AppRadius.borderMd,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.gutterMd),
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
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.iconBg,
                      borderRadius: AppRadius.borderDefault,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      item.icon,
                      size: 20,
                      color: item.iconColor,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.title,
                          style: AppTypography.titleMd(
                            color: AppColors.lightOnSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          item.subtitle,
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
                  item.amount,
                  style: AppTypography.metricSm(
                    color: item.amountColor,
                  ).copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterSm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: item.badgeBg,
                    borderRadius: AppRadius.borderFull,
                  ),
                  child: Text(
                    item.status,
                    style: AppTypography.labelSm(color: item.badgeText),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
