import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

/// Kerangka halaman kontekstual dua-langkah untuk alur setor sampah Warga.
///
/// Menyediakan header atas (`Kembali` + judul + subjudul) dan footer aksi tetap
/// di bagian bawah sesuai `form_setor.html` dan `penerimaan_setoran.html`.
class SetorFlowScaffold extends StatelessWidget {
  const SetorFlowScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.footerButton,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final Widget footerButton;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.mobileViewportWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.gutterXl,
                    AppSpacing.pageMargin,
                    AppSpacing.gutterMd,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.lightSurfaceContainerLowest,
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.lightOutlineVariant,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.lightSurfaceContainerLow,
                        ),
                        child: IconButton(
                          onPressed:
                              onBack ?? () => Navigator.of(context).maybePop(),
                          padding: EdgeInsets.zero,
                          tooltip: 'Kembali',
                          icon: const Icon(
                            Icons.arrow_back,
                            size: 20,
                            color: AppColors.lightOnSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              title,
                              style: AppTypography.headlineMd(
                                color: AppColors.lightOnSurface,
                              ),
                            ),
                            Text(
                              subtitle,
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
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageMargin,
                      vertical: AppSpacing.gutterXl,
                    ),
                    child: body,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                    vertical: AppSpacing.gutterLg,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.lightSurfaceContainerLowest,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.lightOutlineVariant,
                        width: 1,
                      ),
                    ),
                  ),
                  child: footerButton,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
