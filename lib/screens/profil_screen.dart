import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Placeholder halaman Profil pengguna yang terhubung langsung ke Firebase Auth
/// dan Cloud Firestore (tanpa data dummy), siap diperluas oleh tim.
///
/// TODO(profil): Tambahkan fitur edit profil, ubah kata sandi, dan pengaturan
/// aplikasi sesuai kebutuhan kelompok.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Future<void> _confirmSignOut(
    BuildContext context,
    AuthService authService,
  ) async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Keluar dari Akun'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari aplikasi EcoBank?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !context.mounted) return;

    try {
      await authService.signOut();
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AuthService.mapAuthErrorMessage(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Gagal keluar dari akun. Silakan coba lagi.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final currentUser = authService.currentUser;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: SafeArea(
        child: currentUser == null
            ? const Center(
                child: Text('Tidak ada akun yang sedang masuk.'),
              )
            : StreamBuilder<UserModel?>(
                stream: authService.streamUser(currentUser.uid),
                builder: (context, snapshot) {
                  final userData = snapshot.data;
                  final displayName = (userData?.nama.isNotEmpty ?? false)
                      ? userData!.nama
                      : (currentUser.displayName ?? '');
                  final email = (userData?.email.isNotEmpty ?? false)
                      ? userData!.email
                      : (currentUser.email ?? '');

                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 38,
                                backgroundColor: colorScheme.primaryContainer,
                                child: Icon(
                                  Icons.person_rounded,
                                  size: 42,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  displayName.isEmpty)
                                const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              else
                                Text(
                                  displayName.isNotEmpty
                                      ? displayName
                                      : 'Pengguna EcoBank',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              const SizedBox(height: 4),
                              Text(
                                email,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              if (snapshot.hasError) ...[
                                const SizedBox(height: 12),
                                Text(
                                  'Gagal memuat data Firestore: ${snapshot.error}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.error,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              const SizedBox(height: 16),
                              Chip(
                                avatar: Icon(
                                  Icons.verified_user_outlined,
                                  size: 18,
                                  color: colorScheme.primary,
                                ),
                                label: const Text('Terhubung ke Firebase'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Icon(
                                Icons.construction_rounded,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Area profil ini siap dikembangkan lebih '
                                  'lanjut oleh anggota tim (edit profil, ubah '
                                  'kata sandi, dan pengaturan lainnya).',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorScheme.error,
                          side: BorderSide(color: colorScheme.error),
                        ),
                        onPressed: () => _confirmSignOut(context, authService),
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Keluar'),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
