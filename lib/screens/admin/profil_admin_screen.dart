import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../admin_login_screen.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

/// Halaman Profil Pengelola Admin EcoBank.
class ProfilAdminScreen extends StatelessWidget {
  const ProfilAdminScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<AdminNavTab>? onSelectTab;

  void _showKategoriHargaDialog(BuildContext context) {
    final namaCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Kategori & Harga Sampah'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kategori (cth: Plastik PET)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: hargaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga per kg (Rp)',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final nama = namaCtrl.text.trim();
                      final harga = int.tryParse(hargaCtrl.text.trim());
                      if (nama.isEmpty || harga == null || harga <= 0) return;

                      await FirebaseFirestore.instance
                          .collection('kategori_sampah')
                          .doc(nama.toLowerCase().replaceAll(' ', '_'))
                          .set(<String, dynamic>{
                        'nama': nama,
                        'hargaPerKg': harga,
                        'updatedAt': FieldValue.serverTimestamp(),
                      }, SetOptions(merge: true));

                      namaCtrl.clear();
                      hargaCtrl.clear();
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Simpan Kategori'),
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('kategori_sampah')
                        .snapshots(),
                    builder: (context, snapshot) {
                      final docs = snapshot.data?.docs ?? const [];
                      if (docs.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            'Belum ada kategori tersimpan.',
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data =
                              (doc.data() as Map<String, dynamic>?) ?? {};
                          final nama = (data['nama'] ?? doc.id).toString();
                          final harga =
                              (data['hargaPerKg'] as num?)?.toInt() ?? 0;
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(nama),
                            subtitle: Text(
                              '${AppFormatters.formatRupiah(harga)} / kg',
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: Colors.red,
                              ),
                              onPressed: () => doc.reference.delete(),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showLaporanDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Laporan & Statistik'),
          content: StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance.collection('setoran').snapshots(),
            builder: (context, setoranSnap) {
              final setoranDocs = setoranSnap.data?.docs ?? const [];
              double totalBerat = 0;
              int totalNilaiSetoran = 0;
              for (final doc in setoranDocs) {
                final data = (doc.data() as Map<String, dynamic>?) ?? {};
                totalBerat += (data['beratKg'] as num?)?.toDouble() ?? 0;
                totalNilaiSetoran += (data['totalNilai'] as num?)?.toInt() ?? 0;
              }

              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('penarikan')
                    .snapshots(),
                builder: (context, penarikanSnap) {
                  final penarikanDocs = penarikanSnap.data?.docs ?? const [];
                  int totalPenarikan = 0;
                  for (final doc in penarikanDocs) {
                    final data = (doc.data() as Map<String, dynamic>?) ?? {};
                    totalPenarikan +=
                        ((data['jumlah'] ?? data['nominal']) as num?)?.toInt() ??
                            0;
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _StatRow(
                        label: 'Jumlah Setoran',
                        value: '${setoranDocs.length} transaksi',
                      ),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: 'Total Berat Sampah',
                        value: '${AppFormatters.formatWeight(totalBerat)} kg',
                      ),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: 'Total Nilai Setoran',
                        value: AppFormatters.formatRupiah(totalNilaiSetoran),
                      ),
                      const Divider(height: 20),
                      _StatRow(
                        label: 'Jumlah Penarikan',
                        value: '${penarikanDocs.length} permintaan',
                      ),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: 'Total Dana Ditarik',
                        value: AppFormatters.formatRupiah(totalPenarikan),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showLokasiJamDialog(BuildContext context) async {
    final docRef = FirebaseFirestore.instance
        .collection('pengaturan')
        .doc('operasional');
    final snap = await docRef.get();
    final data = snap.data() ?? <String, dynamic>{};

    final namaUnitCtrl = TextEditingController(
      text: (data['namaUnit'] ?? 'Bank Sampah EcoBank').toString(),
    );
    final alamatCtrl = TextEditingController(
      text: (data['alamat'] ?? '').toString(),
    );
    final jamCtrl = TextEditingController(
      text: (data['jamOperasional'] ?? 'Senin - Sabtu, 08:00 - 15:00 WITA')
          .toString(),
    );

    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Lokasi & Jam Operasional'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: namaUnitCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Unit'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: alamatCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Alamat Lengkap'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: jamCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Jam Operasional',
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                await docRef.set(<String, dynamic>{
                  'namaUnit': namaUnitCtrl.text.trim(),
                  'alamat': alamatCtrl.text.trim(),
                  'jamOperasional': jamCtrl.text.trim(),
                  'updatedAt': FieldValue.serverTimestamp(),
                }, SetOptions(merge: true));
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Lokasi & jam operasional berhasil disimpan.'),
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _showUbahPasswordDialog(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final passCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Ubah Kata Sandi Pengelola'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Akun: ${user?.email ?? "-"}',
                style: AppTypography.bodySm(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Kata Sandi Baru (min. 6 karakter)',
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final newPass = passCtrl.text.trim();
                if (newPass.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kata sandi minimal 6 karakter.'),
                    ),
                  );
                  return;
                }
                try {
                  await user?.updatePassword(newPass);
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pop();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kata sandi berhasil diperbarui.'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Gagal mengubah sandi (coba logout & login ulang): $e',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const AuthService authService = AuthService();

    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: showBottomNav
          ? AdminBottomNav(
              activeTab: AdminNavTab.profil,
              onTabSelected: onSelectTab,
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<UserProfile?>(
          stream: authService.watchCurrentUserProfile(),
          builder: (
            BuildContext context,
            AsyncSnapshot<UserProfile?> snapshot,
          ) {
            final UserProfile? profile = snapshot.data;
            final String titleName =
                profile?.nama ??
                authService.currentUser?.displayName ??
                'Pengelola EcoBank';
            final String email =
                profile?.email ?? authService.currentUser?.email ?? '-';

            return SingleChildScrollView(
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
                              _buildIdentityCard(
                                titleName: titleName,
                                email: email,
                              ),
                              const SizedBox(height: AppSpacing.gutterXl),
                              _buildMenuSection(
                                title: 'Pengaturan Operasional',
                                items: <({
                                  IconData icon,
                                  String label,
                                  VoidCallback onTap,
                                })>[
                                  (
                                    icon: Icons.sell_outlined,
                                    label: 'Manajemen Kategori & Harga Sampah',
                                    onTap: () =>
                                        _showKategoriHargaDialog(context),
                                  ),
                                  (
                                    icon: Icons.assessment_outlined,
                                    label: 'Laporan Transaksi & Statistik',
                                    onTap: () => _showLaporanDialog(context),
                                  ),
                                  (
                                    icon: Icons.storefront_outlined,
                                    label: 'Lokasi & Jam Operasional Unit',
                                    onTap: () => _showLokasiJamDialog(context),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.gutterXl),
                              _buildMenuSection(
                                title: 'Keamanan',
                                items: <({
                                  IconData icon,
                                  String label,
                                  VoidCallback onTap,
                                })>[
                                  (
                                    icon: Icons.lock_outline,
                                    label: 'Ubah Kata Sandi Pengelola',
                                    onTap: () =>
                                        _showUbahPasswordDialog(context),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.gutterXl),
                              _buildLogoutButton(context, authService),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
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
          Text(
            'Profil Pengelola',
            style: AppTypography.headlineLg(color: AppColors.lightOnSurface),
          ),
          const AdminRoleBadge(label: 'Admin Unit'),
        ],
      ),
    );
  }

  Widget _buildIdentityCard({
    required String titleName,
    required String email,
  }) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.lightPrimary,
              borderRadius: AppRadius.borderMd,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.eco_outlined,
              size: 32,
              color: AppColors.lightOnPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterLg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  titleName,
                  style: AppTypography.headlineMd(
                    color: AppColors.lightOnSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  email,
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Role: Admin Pengelola',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection({
    required String title,
    required List<({IconData icon, String label, VoidCallback onTap})> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: AppTypography.titleMd(color: AppColors.lightOnSurface),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          decoration: BoxDecoration(
            color: AppColors.lightSurfaceContainerLowest,
            borderRadius: AppRadius.borderMd,
            border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
            boxShadow: AppShadows.sm,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: List<Widget>.generate(items.length, (int index) {
              final item = items[index];
              return Container(
                decoration: index > 0
                    ? const BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: AppColors.lightOutlineVariant,
                            width: 1,
                          ),
                        ),
                      )
                    : null,
                child: InkWell(
                  onTap: item.onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.gutterMd),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              Icon(
                                item.icon,
                                size: 20,
                                color: AppColors.lightPrimary,
                              ),
                              const SizedBox(width: AppSpacing.gutterMd),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: AppTypography.bodyMd(
                                    color: AppColors.lightOnSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: AppColors.lightOnSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthService authService) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () async {
            await authService.signOut();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(
                builder: (_) => const AdminLoginScreen(),
              ),
              (Route<dynamic> route) => false,
            );
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.lightErrorContainer,
            foregroundColor: AppColors.lightOnErrorContainer,
            elevation: 0,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterLg,
              vertical: AppSpacing.gutterMd,
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.borderDefault,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.logout,
                size: 20,
                color: AppColors.lightOnErrorContainer,
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Text(
                'Keluar dari Portal Admin',
                style: AppTypography.labelLg(
                  color: AppColors.lightOnErrorContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.bodySm(color: AppColors.lightOnSurfaceVariant),
        ),
        Text(
          value,
          style: AppTypography.labelLg(color: AppColors.lightOnSurface),
        ),
      ],
    );
  }
}