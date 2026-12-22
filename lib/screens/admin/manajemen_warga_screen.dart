import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/deposit_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import 'widgets/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

/// Halaman Manajemen Warga Admin dengan daftar real-time dari Cloud Firestore.
class ManajemenWargaScreen extends StatefulWidget {
  const ManajemenWargaScreen({
    super.key,
    this.showBottomNav = true,
    this.onSelectTab,
  });

  final bool showBottomNav;
  final ValueChanged<AdminNavTab>? onSelectTab;

  @override
  State<ManajemenWargaScreen> createState() => _ManajemenWargaScreenState();
}

class _ManajemenWargaScreenState extends State<ManajemenWargaScreen> {
  final AuthService _authService = const AuthService();
  final DepositService _depositService = const DepositService();
  final TextEditingController _searchController = TextEditingController();
  String _activeStatus = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserProfile> _filterCitizens(List<UserProfile> citizens) {
    final String query = _searchController.text.trim().toLowerCase();
    return citizens.where((item) {
      final bool isActive = item.status.toLowerCase() != 'nonaktif';
      final bool matchStatus =
          _activeStatus == 'all' ||
          (_activeStatus == 'aktif' && isActive) ||
          (_activeStatus == 'nonaktif' && !isActive);
      final String searchKey =
          '${item.nama} ${item.email} ${item.telepon}'.toLowerCase();
      final bool matchQuery = query.isEmpty || searchKey.contains(query);
      return matchStatus && matchQuery;
    }).toList();
  }

  /// Dialog untuk menambahkan warga baru sekaligus membuatkan akun login (email & password)
  /// tanpa mengganti sesi login Admin yang sedang aktif.
  void _showAddCitizenDialog() {
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController emailCtrl = TextEditingController();
    final TextEditingController passwordCtrl = TextEditingController();
    final TextEditingController phoneCtrl = TextEditingController();
    final TextEditingController addressCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        bool isSaving = false;
        bool obscurePassword = true;
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Warga Baru'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap *',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email *',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: passwordCtrl,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi * (min. 6 karakter)',
                        suffixIcon: IconButton(
                          onPressed: () => setDialogState(() {
                            obscurePassword = !obscurePassword;
                          }),
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Telepon *',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Alamat (opsional)',
                      ),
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
                          final String nama = nameCtrl.text.trim();
                          final String email = emailCtrl.text.trim();
                          final String password = passwordCtrl.text;
                          final String telepon = phoneCtrl.text.trim();
                          final String alamat = addressCtrl.text.trim();

                          if (nama.isEmpty ||
                              email.isEmpty ||
                              password.length < 6 ||
                              telepon.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Nama, email, kata sandi (min. 6 karakter), dan nomor telepon wajib diisi.',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() => isSaving = true);
                          FirebaseApp? secondaryApp;
                          try {
                            secondaryApp = await Firebase.initializeApp(
                              name: 'AdminCreateUser_${DateTime.now().millisecondsSinceEpoch}',
                              options: Firebase.app().options,
                            );
                            final FirebaseAuth secondaryAuth =
                                FirebaseAuth.instanceFor(app: secondaryApp);
                            final UserCredential credential = await secondaryAuth
                                .createUserWithEmailAndPassword(
                                  email: email,
                                  password: password,
                                );
                            final User? newUser = credential.user;
                            if (newUser != null) {
                              await newUser.updateDisplayName(nama);
                              await FirebaseFirestore.instance
                                  .collection(AuthService.usersCollection)
                                  .doc(newUser.uid)
                                  .set(<String, dynamic>{
                                    'uid': newUser.uid,
                                    'nama': nama,
                                    'email': email,
                                    'telepon': telepon,
                                    'alamat': alamat,
                                    'role': 'citizen',
                                    'status': 'Aktif',
                                    'saldo': 0,
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });
                            }
                            await secondaryAuth.signOut();
                            if (!mounted) return;
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Akun warga "$nama" berhasil dibuat dan siap login.',
                                ),
                              ),
                            );
                          } on FirebaseAuthException catch (e) {
                            setDialogState(() => isSaving = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.code == 'email-already-in-use'
                                      ? 'Email sudah terdaftar.'
                                      : 'Gagal membuat akun: ${e.message}',
                                ),
                              ),
                            );
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Gagal menambahkan warga: $e'),
                              ),
                            );
                          } finally {
                            await secondaryApp?.delete();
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

  /// Bottom sheet detail lengkap warga + tombol Ubah Status (Aktif/Nonaktif) & Hapus.
  void _showCitizenDetailSheet(UserProfile citizen, double totalKg) {
    final bool isActive = citizen.status.toLowerCase() != 'nonaktif';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.lightSurfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.gutterMd,
              AppSpacing.pageMargin,
              AppSpacing.gutterXl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.lightOutlineVariant,
                      borderRadius: AppRadius.borderFull,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive
                            ? AppColors.lightPrimaryContainer
                            : AppColors.lightSurfaceContainerLow,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppFormatters.initials(citizen.nama),
                        style: AppTypography.titleMd(
                          color: isActive
                              ? AppColors.lightOnPrimaryContainer
                              : AppColors.lightOnSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            citizen.nama,
                            style: AppTypography.headlineMd(
                              color: AppColors.lightOnSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            citizen.email.isNotEmpty
                                ? citizen.email
                                : 'Tidak ada email',
                            style: AppTypography.bodySm(
                              color: AppColors.lightOnSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AdminStatusBadge(
                      label: isActive ? 'Aktif' : 'Nonaktif',
                      backgroundColor: isActive
                          ? AppColors.successContainer
                          : AppColors.lightErrorContainer,
                      textColor: isActive
                          ? AppColors.onSuccessContainer
                          : AppColors.lightOnErrorContainer,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                _DetailRow(
                  label: 'Telepon',
                  value: citizen.telepon.isNotEmpty ? citizen.telepon : '-',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  label: 'Alamat',
                  value: citizen.alamat.isNotEmpty ? citizen.alamat : '-',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  label: 'Total Setoran',
                  value: '${AppFormatters.formatWeight(totalKg)} kg',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  label: 'Saldo EcoBank',
                  value: AppFormatters.formatRupiah(citizen.saldo),
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final String nextStatus =
                              isActive ? 'Nonaktif' : 'Aktif';
                          await FirebaseFirestore.instance
                              .collection(AuthService.usersCollection)
                              .doc(citizen.uid)
                              .update(<String, dynamic>{'status': nextStatus});
                          if (!mounted) return;
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Status ${citizen.nama} diubah menjadi $nextStatus.',
                              ),
                            ),
                          );
                        },
                        child: Text(isActive ? 'Nonaktifkan' : 'Aktifkan'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection(AuthService.usersCollection)
                              .doc(citizen.uid)
                              .delete();
                          if (!mounted) return;
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Data warga ${citizen.nama} dihapus.',
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.lightErrorContainer,
                          foregroundColor: AppColors.lightOnErrorContainer,
                        ),
                        child: const Text('Hapus'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      bottomNavigationBar: widget.showBottomNav
          ? AdminBottomNav(
              activeTab: AdminNavTab.warga,
              onTabSelected: widget.onSelectTab,
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<List<UserProfile>>(
          stream: _authService.watchCitizens(),
          builder: (
            BuildContext context,
            AsyncSnapshot<List<UserProfile>> citizensSnapshot,
          ) {
            final List<UserProfile> allCitizens =
                citizensSnapshot.data ?? const <UserProfile>[];
            final List<UserProfile> filteredCitizens =
                _filterCitizens(allCitizens);

            return StreamBuilder<List<DepositRecord>>(
              stream: _depositService.watchDeposits(),
              builder: (
                BuildContext context,
                AsyncSnapshot<List<DepositRecord>> depositsSnapshot,
              ) {
                final List<DepositRecord> deposits =
                    depositsSnapshot.data ?? const <DepositRecord>[];
                final Map<String, double> weightByUser = <String, double>{};
                for (final deposit in deposits) {
                  weightByUser.update(
                    deposit.userId,
                    (double current) => current + deposit.beratKg,
                    ifAbsent: () => deposit.beratKg,
                  );
                }

                return SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSpacing.mobileViewportWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.section,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _buildHeader(allCitizens.length),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.pageMargin,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _buildSearchBar(),
                                  const SizedBox(height: AppSpacing.gutterLg),
                                  _buildStatusFilters(allCitizens.length),
                                  const SizedBox(height: AppSpacing.gutterLg),
                                  if (filteredCitizens.isEmpty)
                                    _buildEmptyState()
                                  else
                                    Column(
                                      children: List<Widget>.generate(
                                        filteredCitizens.length,
                                        (int index) {
                                          final citizen =
                                              filteredCitizens[index];
                                          final double totalKg =
                                              weightByUser[citizen.uid] ?? 0.0;
                                          return Padding(
                                            padding: EdgeInsets.only(
                                              bottom: index <
                                                      filteredCitizens.length -
                                                          1
                                                  ? AppSpacing.gutterSm
                                                  : 0,
                                            ),
                                            child: _CitizenCard(
                                              citizen: citizen,
                                              totalKg: totalKg,
                                              onTap: () =>
                                                  _showCitizenDetailSheet(
                                                citizen,
                                                totalKg,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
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
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(int totalCitizens) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: AppSpacing.gutterXs,
                  runSpacing: AppSpacing.gutterXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      'Manajemen Warga',
                      style: AppTypography.headlineLg(
                        color: AppColors.lightOnSurface,
                      ),
                    ),
                    const AdminRoleBadge(label: 'Pengelola'),
                  ],
                ),
                Text(
                  '$totalCitizens warga terdaftar',
                  style: AppTypography.bodySm(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightPrimary,
              boxShadow: AppShadows.sm,
            ),
            child: IconButton(
              onPressed: _showAddCitizenDialog,
              padding: EdgeInsets.zero,
              tooltip: 'Tambah warga baru',
              icon: const Icon(
                Icons.person_add_outlined,
                size: 20,
                color: AppColors.lightOnPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    const OutlineInputBorder baseBorder = OutlineInputBorder(
      borderRadius: AppRadius.borderMd,
      borderSide: BorderSide(color: AppColors.lightOutlineVariant, width: 1),
    );
    const OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: AppRadius.borderMd,
      borderSide: BorderSide(color: AppColors.lightPrimary, width: 1),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: AppRadius.borderMd,
        boxShadow: AppShadows.sm,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: AppTypography.bodyMd(color: AppColors.lightOnSurface),
        decoration: InputDecoration(
          hintText: 'Cari nama, email, atau nomor telepon...',
          hintStyle: AppTypography.bodyMd(
            color: AppColors.lightOnSurfaceVariant,
          ),
          filled: true,
          fillColor: AppColors.lightSurfaceContainerLowest,
          isDense: true,
          contentPadding: const EdgeInsets.fromLTRB(
            0,
            AppSpacing.gutterMd,
            AppSpacing.gutterMd,
            AppSpacing.gutterMd,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 14, right: 10),
            child: Icon(
              Icons.search,
              size: 20,
              color: AppColors.lightOnSurfaceVariant,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 20,
          ),
          border: baseBorder,
          enabledBorder: baseBorder,
          focusedBorder: focusedBorder,
        ),
      ),
    );
  }

  Widget _buildStatusFilters(int totalCitizens) {
    final List<({String id, String label})> filters = [
      (id: 'all', label: 'Semua ($totalCitizens)'),
      (id: 'aktif', label: 'Aktif'),
      (id: 'nonaktif', label: 'Nonaktif'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterXs),
      child: Row(
        children: List<Widget>.generate(filters.length, (int index) {
          final filter = filters[index];
          final bool isActive = _activeStatus == filter.id;
          return Padding(
            padding: EdgeInsets.only(
              right: index < filters.length - 1 ? AppSpacing.gutterSm : 0,
            ),
            child: InkWell(
              onTap: () => setState(() {
                _activeStatus = filter.id;
              }),
              borderRadius: AppRadius.borderFull,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.lightPrimary
                      : AppColors.lightSurfaceContainerLowest,
                  borderRadius: AppRadius.borderFull,
                  border: isActive
                      ? null
                      : Border.all(
                          color: AppColors.lightOutlineVariant,
                          width: 1,
                        ),
                ),
                child: Text(
                  filter.label,
                  style: AppTypography.labelSm(
                    color: isActive
                        ? AppColors.lightOnPrimary
                        : AppColors.lightOnSurface,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.group_outlined,
            size: 28,
            color: AppColors.lightOnSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            'Belum ada warga terdaftar',
            textAlign: TextAlign.center,
            style: AppTypography.titleMd(color: AppColors.lightOnSurface),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            'Warga yang mendaftar akan muncul di daftar ini.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm(color: AppColors.lightOnSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _CitizenCard extends StatelessWidget {
  const _CitizenCard({
    required this.citizen,
    required this.totalKg,
    required this.onTap,
  });

  final UserProfile citizen;
  final double totalKg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isActive = citizen.status.toLowerCase() != 'nonaktif';
    final String subtitle = citizen.telepon.isNotEmpty
        ? citizen.telepon
        : citizen.email;

    return Material(
      color: AppColors.lightSurfaceContainerLowest,
      borderRadius: AppRadius.borderMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
            borderRadius: AppRadius.borderMd,
            border: Border.all(color: AppColors.lightOutlineVariant, width: 1),
            boxShadow: AppShadows.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isActive
                                ? AppColors.lightPrimaryContainer
                                : AppColors.lightSurfaceContainerLow,
                            border: Border.all(
                              color: AppColors.lightOutlineVariant,
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            AppFormatters.initials(citizen.nama),
                            style: AppTypography.titleMd(
                              color: isActive
                                  ? AppColors.lightOnPrimaryContainer
                                  : AppColors.lightOnSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                citizen.nama,
                                style: AppTypography.titleMd(
                                  color: AppColors.lightOnSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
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
                  const SizedBox(width: AppSpacing.gutterSm),
                  AdminStatusBadge(
                    label: isActive ? 'Aktif' : 'Nonaktif',
                    backgroundColor: isActive
                        ? AppColors.successContainer
                        : AppColors.lightErrorContainer,
                    textColor: isActive
                        ? AppColors.onSuccessContainer
                        : AppColors.lightOnErrorContainer,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppColors.lightOutlineVariant,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Total Setoran',
                            style: AppTypography.bodySm(
                              color: AppColors.lightOnSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${AppFormatters.formatWeight(totalKg)} kg',
                            style: AppTypography.metricSm(
                              color: AppColors.lightOnSurface,
                            ).copyWith(
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            'Saldo EcoBank',
                            style: AppTypography.bodySm(
                              color: AppColors.lightOnSurfaceVariant,
                            ),
                          ),
                          Text(
                            AppFormatters.formatRupiah(citizen.saldo),
                            style: AppTypography.metricSm(
                              color: isActive
                                  ? AppColors.lightPrimary
                                  : AppColors.lightOnSurface,
                            ).copyWith(
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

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
        const SizedBox(width: AppSpacing.gutterMd),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.titleMd(color: AppColors.lightOnSurface),
          ),
        ),
      ],
    );
  }
}