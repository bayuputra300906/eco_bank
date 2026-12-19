import 'package:flutter/material.dart';

/// Placeholder halaman Beranda.
///
/// TODO(fitur-beranda): Kembangkan tampilan ringkasan saldo, statistik setor,
/// dan akses cepat di branch `fitur-beranda` menggunakan data real-time dari
/// Cloud Firestore (`users/{uid}`).
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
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
                        Icons.home_rounded,
                        size: 38,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Halaman Beranda',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Area ini siap dikembangkan pada branch fitur-beranda '
                      'untuk menampilkan ringkasan saldo dan aktivitas EcoBank '
                      'secara real-time dari Cloud Firestore.',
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
                      label: const Text('branch: fitur-beranda'),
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
