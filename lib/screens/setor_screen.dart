import 'package:flutter/material.dart';

/// Placeholder halaman Setor Sampah.
///
/// TODO(fitur-setor): Kembangkan formulir pencatatan setor sampah, jenis,
/// berat (kg), dan estimasi nilai saldo di branch `fitur-setor` yang terhubung
/// ke Cloud Firestore.
class SetorScreen extends StatelessWidget {
  const SetorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setor Sampah'),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(
                        Icons.recycling_rounded,
                        size: 38,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Halaman Setor Sampah',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Area ini siap dikembangkan pada branch fitur-setor '
                      'untuk fitur pengajuan dan pencatatan setoran sampah '
                      'yang tersimpan di Cloud Firestore.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Chip(
                      avatar: Icon(
                        Icons.account_tree_outlined,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      label: const Text('branch: fitur-setor'),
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
}
