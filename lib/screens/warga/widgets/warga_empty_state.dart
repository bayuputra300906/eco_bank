import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Tampilan kosong (empty state) standar EcoBank ketika belum ada data transaksi/setoran.
class WargaEmptyState extends StatelessWidget {
  const WargaEmptyState({
    super.key,
    required this.message,
    this.subtitle,
    this.icon = Icons.recycling_outlined,
  });

  final String message;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(
          color: AppColors.lightOutlineVariant,
          width: 1,
        ),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightPrimaryContainer,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 22,
              color: AppColors.lightOnPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd(color: AppColors.lightOnSurface),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTypography.bodySm(
                color: AppColors.lightOnSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
