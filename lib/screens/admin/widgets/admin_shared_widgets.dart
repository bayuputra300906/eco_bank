import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Badge peran kecil (`Pengelola` / `Admin Unit`) pada header halaman Admin.
class AdminRoleBadge extends StatelessWidget {
  const AdminRoleBadge({
    super.key,
    this.label = 'Pengelola',
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterSm,
        vertical: 2,
      ),
      decoration: const BoxDecoration(
        color: AppColors.lightPrimaryContainer,
        borderRadius: AppRadius.borderFull,
      ),
      child: Text(
        label,
        style: AppTypography.labelSm(color: AppColors.lightOnPrimaryContainer),
      ),
    );
  }
}

/// Tombol ikon notifikasi Admin dengan titik peringatan `#F4A340`.
class AdminNotificationButton extends StatelessWidget {
  const AdminNotificationButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.lightSurfaceContainerLowest,
            border: Border.all(
              color: AppColors.lightOutlineVariant,
              width: 1,
            ),
            boxShadow: AppShadows.sm,
          ),
          child: IconButton(
            onPressed: onPressed ?? () {},
            padding: EdgeInsets.zero,
            tooltip: 'Notifikasi admin',
            icon: const Icon(
              Icons.notifications_outlined,
              size: 20,
              color: AppColors.lightOnSurface,
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 10,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.warning,
            ),
          ),
        ),
      ],
    );
  }
}

/// Badge status pill untuk antrean/transaksi Admin (`Menunggu`, `Berhasil`, `Disetujui`, dll.).
class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterSm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.borderFull,
      ),
      child: Text(
        label,
        style: AppTypography.labelSm(color: textColor),
      ),
    );
  }
}
