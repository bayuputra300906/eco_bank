import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../warga_login_screen.dart';
import 'widgets/warga_bottom_nav.dart';

/// Halaman Profil Warga yang menampilkan data akun aktif dari Firebase & Firestore.
class ProfilWargaScreen extends StatelessWidget {
  const ProfilWargaScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<WargaNavTab>? onSelectTab;

  @override
  Widget build(BuildContext context) {
    const AuthService authService = AuthService();

    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: showBottomNav
          ? WargaBottomNav(
              activeTab: WargaNavTab.profil,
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
            final String displayName =
                profile?.nama ??
                authService.currentUser?.displayName ??
                'Warga EcoBank';
            final String email =
                profile?.email ?? authService.currentUser?.email ?? '-';
            final String phone =
                (profile?.telepon.isNotEmpty ?? false)
                ? profile!.telepon
                : 'Belum diisi';
            final String address =
                (profile?.alamat.isNotEmpty ?? false)
                ? profile!.alamat
                : 'Belum diisi';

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
                                name: displayName,
                                email: email,
                                phone: phone,
                              ),
                              const SizedBox(height: AppSpacing.gutterXl),
                              _buildPersonalInfoCard(
                                email: email,
                                phone: phone,
                                address: address,
                              ),
                              const SizedBox(height: AppSpacing.gutterXl),
                              _buildMenuSection(
                                title: 'Pengaturan Akun',
                                items:
                                    <
                                      ({
                                        IconData icon,
                                        String label,
                                        VoidCallback onTap,
                                      })
                                    >[
                                      (
                                        icon: Icons.edit_outlined,
                                        label: 'Ubah Data Profil',
                                        onTap: () => _showEditProfileDialog(
                                          context,
                                          displayName,
                                          phone == 'Belum diisi' ? '' : phone,
                                          address == 'Belum diisi'
                                              ? ''
                                              : address,
                                        ),
                                      ),
                                      (
                                        icon: Icons.account_balance_outlined,
                                        label: 'Rekening Bank Tersimpan',
                                        onTap: () =>
                                            _showBankAccountDialog(context),
                                      ),
                                    ],
                              ),
                              const SizedBox(height: AppSpacing.gutterXl),
                              _buildMenuSection(
                                title: 'Keamanan',
                                items:
                                    <
                                      ({
                                        IconData icon,
                                        String label,
                                        VoidCallback onTap,
                                      })
                                    >[
                                      (
                                        icon: Icons.lock_outline,
                                        label: 'Ubah Kata Sandi',
                                        onTap: () =>
                                            _showResetPasswordDialog(
                                              context,
                                              email,
                                            ),
                                      ),
                                      (
                                        icon: Icons.pin_outlined,
                                        label: 'PIN Penarikan & Transfer',
                                        onTap: () => _showPinDialog(context),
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
            'Profil Saya',
            style: AppTypography.headlineLg(color: AppColors.lightOnSurface),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterSm,
              vertical: 2,
            ),
            decoration: const BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: AppRadius.borderFull,
            ),
            child: Text(
              'Warga Terverifikasi',
              style: AppTypography.labelSm(
                color: AppColors.onSuccessContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityCard({
    required String name,
    required String email,
    required String phone,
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
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightPrimaryContainer,
              border: Border.all(
                color: AppColors.lightOutlineVariant,
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              AppFormatters.initials(name),
              style: AppTypography.headlineMd(
                color: AppColors.lightOnPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.gutterLg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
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
                  phone,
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

  Widget _buildPersonalInfoCard({
    required String email,
    required String phone,
    required String address,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Informasi Pribadi',
            style: AppTypography.titleMd(color: AppColors.lightOnSurface),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          _InfoRow(
            icon: Icons.mail_outline,
            label: 'Email',
            value: email,
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
              ),
            ),
            child: _InfoRow(
              icon: Icons.call_outlined,
              label: 'Nomor Telepon',
              value: phone,
              tabular: true,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
              ),
            ),
            child: _InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Alamat',
              value: address,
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
                child: Material(
                  color: Colors.transparent,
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
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  /// 1. Ubah Data Profil (Langsung simpan ke Cloud Firestore users/{uid})
  void _showEditProfileDialog(
    BuildContext context,
    String currentName,
    String currentPhone,
    String currentAddress,
  ) {
    final TextEditingController nameCtrl =
        TextEditingController(text: currentName);
    final TextEditingController phoneCtrl =
        TextEditingController(text: currentPhone);
    final TextEditingController addressCtrl =
        TextEditingController(text: currentAddress);

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        bool isSaving = false;
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setStateDialog) {
            return AlertDialog(
              title: const Text('Ubah Data Profil'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: nameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Nama Lengkap'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'Nomor Telepon'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: addressCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Alamat'),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final User? user = FirebaseAuth.instance.currentUser;
                          if (user == null) return;

                          setStateDialog(() => isSaving = true);
                          try {
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(user.uid)
                                .set(
                              <String, dynamic>{
                                'nama': nameCtrl.text.trim(),
                                'telepon': phoneCtrl.text.trim(),
                                'alamat': addressCtrl.text.trim(),
                              },
                              SetOptions(merge: true),
                            );

                            if (!context.mounted) return;
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profil berhasil diperbarui.'),
                              ),
                            );
                          } catch (e) {
                            setStateDialog(() => isSaving = false);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Gagal menyimpan profil: $e'),
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// 2. Rekening Bank / E-Wallet Tersimpan (Langsung simpan ke Firestore)
  void _showBankAccountDialog(BuildContext context) {
    final TextEditingController bankCtrl = TextEditingController();
    final TextEditingController numberCtrl = TextEditingController();
    final TextEditingController ownerCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Rekening Bank Tersimpan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: bankCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Bank / E-Wallet (cth: BRI, DANA)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: numberCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Rekening / HP',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ownerCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pemilik Rekening',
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
                final User? user = FirebaseAuth.instance.currentUser;
                if (user == null) return;
                if (bankCtrl.text.trim().isEmpty ||
                    numberCtrl.text.trim().isEmpty) {
                  return;
                }
                try {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .set(
                    <String, dynamic>{
                      'rekeningBank': <String, String>{
                        'bank': bankCtrl.text.trim(),
                        'nomor': numberCtrl.text.trim(),
                        'atasNama': ownerCtrl.text.trim(),
                      },
                    },
                    SetOptions(merge: true),
                  );
                  if (!context.mounted) return;
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Rekening bank berhasil disimpan.'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan rekening: $e')),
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

  /// 3. Ubah Kata Sandi (Kirim link reset via Firebase Auth)
  void _showResetPasswordDialog(BuildContext context, String email) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Ubah Kata Sandi'),
          content: Text(
            'Kirim tautan reset kata sandi ke email:\n$email ?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                if (email.isEmpty || email == '-') return;
                try {
                  await FirebaseAuth.instance
                      .sendPasswordResetEmail(email: email);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Tautan reset kata sandi dikirim ke $email',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal mengirim email reset: $e')),
                  );
                }
              },
              child: const Text('Kirim Tautan'),
            ),
          ],
        );
      },
    );
  }

  /// 4. PIN Penarikan & Transfer (Langsung simpan 6 digit ke Firestore)
  void _showPinDialog(BuildContext context) {
    final TextEditingController pinCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('PIN Penarikan & Transfer'),
          content: TextField(
            controller: pinCtrl,
            obscureText: true,
            maxLength: 6,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Masukkan 6 Digit PIN',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final String pin = pinCtrl.text.trim();
                if (pin.length != 6 || int.tryParse(pin) == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PIN harus berupa 6 digit angka.'),
                    ),
                  );
                  return;
                }
                final User? user = FirebaseAuth.instance.currentUser;
                if (user == null) return;
                try {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .set(
                    <String, dynamic>{'pin': pin},
                    SetOptions(merge: true),
                  );
                  if (!context.mounted) return;
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PIN berhasil disimpan.'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan PIN: $e')),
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
                builder: (_) => const WargaLoginScreen(),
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
                'Keluar dari Akun',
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: AppColors.lightPrimary),
        ),
        const SizedBox(width: AppSpacing.gutterMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: AppTypography.bodySm(
                  color: AppColors.lightOnSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: AppTypography.bodyMd(
                  color: AppColors.lightOnSurface,
                ).copyWith(
                  fontFeatures: tabular
                      ? const <FontFeature>[FontFeature.tabularFigures()]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}