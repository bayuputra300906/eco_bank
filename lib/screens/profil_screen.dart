import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  // EcoBank Design Tokens (sesuai design_ref/profil_warga.html)
  static const Color _primary = Color(0xFF087F5B);
  static const Color _primaryContainer = Color(0xFFDDF5E9);
  static const Color _onPrimaryContainer = Color(0xFF087C59);
  static const Color _error = Color(0xFFE45757);
  static const Color _errorContainer = Color(0xFFFEE2E2);
  static const Color _onErrorContainer = Color(0xFF991B1B);
  static const Color _surface = Color(0xFFF8FAF9);
  static const Color _surfaceCard = Color(0xFFFFFFFF);
  static const Color _surfaceLow = Color(0xFFF1F5F3);
  static const Color _onSurface = Color(0xFF172B24);
  static const Color _onSurfaceVariant = Color(0xFF5C6B64);
  static const Color _outlineVariant = Color(0xFFD5E0DA);

  int _streamRetrySeed = 0;
  bool _isLoggingOut = false;

  String _getInitials(String nama) {
    final parts = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  String _formatRole(String roleRaw) {
    final value = roleRaw.trim().toLowerCase();
    if (value.isEmpty) return 'Warga';
    switch (value) {
      case 'admin':
      case 'petugas':
        return 'Admin EcoBank';
      case 'warga':
      case 'nasabah':
      case 'user':
        return 'Warga EcoBank';
      default:
        return roleRaw[0].toUpperCase() + roleRaw.substring(1);
    }
  }

  Future<void> _showEditNamaDialog({
    required User user,
    required bool docExists,
    required String currentNama,
    required String currentEmail,
  }) async {
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _EditNamaDialog(
        user: user,
        docExists: docExists,
        initialNama: currentNama == 'Belum diatur' ? '' : currentNama,
        currentEmail: currentEmail,
      ),
    );

    if (result == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result),
        backgroundColor: result.startsWith('Nama berhasil') ? _primary : _error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Future<void> _confirmAndLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.logout_rounded, color: _error),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Keluar dari Akun?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _onSurface,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Kamu perlu masuk kembali dengan email dan kata sandi untuk mengakses EcoBank.',
            style: TextStyle(
              fontSize: 14,
              color: _onSurfaceVariant,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(foregroundColor: _onSurfaceVariant),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: _error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isLoggingOut = true);
    try {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      // Kembali ke root route (AuthGate di main.dart otomatis menampilkan
      // LoginScreen saat authStateChanges() bernilai null, tanpa menghapus
      // AuthGate agar proses login ulang tetap berjalan normal).
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar: ${e.message ?? e.code}'),
          backgroundColor: _error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Terjadi kesalahan saat keluar dari akun.'),
          backgroundColor: _error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        child: currentUser == null
            ? _buildLoggedOutFallback()
            : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                key: ValueKey('user-${currentUser.uid}-$_streamRetrySeed'),
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(currentUser.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: _primary),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildErrorState(
                      errorMessage: snapshot.error.toString(),
                      onRetry: () => setState(() => _streamRetrySeed++),
                    );
                  }

                  final doc = snapshot.data;
                  final docExists = doc?.exists ?? false;
                  final data = doc?.data() ?? <String, dynamic>{};

                  final namaRaw =
                      (data['nama'] ??
                              data['name'] ??
                              currentUser.displayName ??
                              '')
                          .toString()
                          .trim();
                  final nama = namaRaw.isEmpty ? 'Belum diatur' : namaRaw;

                  final emailRaw =
                      (data['email'] ?? currentUser.email ?? '')
                          .toString()
                          .trim();
                  final email = emailRaw.isEmpty ? '-' : emailRaw;

                  final roleRaw = (data['role'] ?? '').toString().trim();
                  final roleLabel = _formatRole(roleRaw);

                  final noHp =
                      (data['noHp'] ?? data['telepon'] ?? data['phone'] ?? '')
                          .toString()
                          .trim();
                  final alamat = (data['alamat'] ?? '').toString().trim();

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Profil Saya',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: _onSurface,
                                letterSpacing: -0.25,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _primaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                roleLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Identity Block
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: _surfaceCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _outlineVariant),
                            boxShadow: [
                              BoxShadow(
                                color: _onSurface.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: _primaryContainer,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _primary.withValues(alpha: 0.25),
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _getInitials(namaRaw),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: _primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nama,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: _onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: _onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit Nama',
                                onPressed: () => _showEditNamaDialog(
                                  user: currentUser,
                                  docExists: docExists,
                                  currentNama: nama,
                                  currentEmail: email,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: _surfaceLow,
                                  foregroundColor: _primary,
                                ),
                                icon: const Icon(Icons.edit_outlined, size: 20),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Informasi Pribadi (hanya data nyata dari Firestore)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _surfaceCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _outlineVariant),
                            boxShadow: [
                              BoxShadow(
                                color: _onSurface.withValues(alpha: 0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Informasi Pribadi',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _onSurface,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _InfoRow(
                                icon: Icons.person_outline_rounded,
                                label: 'Nama Lengkap',
                                value: nama,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(
                                  height: 1,
                                  color: _outlineVariant,
                                ),
                              ),
                              _InfoRow(
                                icon: Icons.mail_outline_rounded,
                                label: 'Email',
                                value: email,
                              ),
                              if (noHp.isNotEmpty) ...[
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(
                                    height: 1,
                                    color: _outlineVariant,
                                  ),
                                ),
                                _InfoRow(
                                  icon: Icons.call_outlined,
                                  label: 'Nomor Telepon',
                                  value: noHp,
                                ),
                              ],
                              if (alamat.isNotEmpty) ...[
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(
                                    height: 1,
                                    color: _outlineVariant,
                                  ),
                                ),
                                _InfoRow(
                                  icon: Icons.location_on_outlined,
                                  label: 'Alamat',
                                  value: alamat,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Pengaturan Akun
                        const Text(
                          'Pengaturan Akun',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: _surfaceCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _outlineVariant),
                            boxShadow: [
                              BoxShadow(
                                color: _onSurface.withValues(alpha: 0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showEditNamaDialog(
                                user: currentUser,
                                docExists: docExists,
                                currentNama: nama,
                                currentEmail: email,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                      color: _primary,
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Edit Nama',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: _onSurface,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 22,
                                      color: _onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Tombol Logout
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoggingOut ? null : _confirmAndLogout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _errorContainer,
                              foregroundColor: _onErrorContainer,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: _isLoggingOut
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _onErrorContainer,
                                    ),
                                  )
                                : const Icon(Icons.logout_rounded, size: 20),
                            label: Text(
                              _isLoggingOut
                                  ? 'Keluar...'
                                  : 'Keluar dari Akun',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildLoggedOutFallback() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: _primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.person_off_outlined,
                size: 38,
                color: _primary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum Masuk Akun',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _onSurface,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Silakan login untuk melihat dan mengelola profil kamu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: _onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('Ke Halaman Login'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState({
    required String errorMessage,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _errorContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 34,
                color: _onErrorContainer,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Profil',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: _onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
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
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: const Color(0xFF087F5B)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF5C6B64),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF172B24),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EditNamaDialog extends StatefulWidget {
  const _EditNamaDialog({
    required this.user,
    required this.docExists,
    required this.initialNama,
    required this.currentEmail,
  });

  final User user;
  final bool docExists;
  final String initialNama;
  final String currentEmail;

  @override
  State<_EditNamaDialog> createState() => _EditNamaDialogState();
}

class _EditNamaDialogState extends State<_EditNamaDialog> {
  static const Color _primary = Color(0xFF087F5B);
  static const Color _error = Color(0xFFE45757);
  static const Color _surfaceCard = Color(0xFFFFFFFF);
  static const Color _surfaceLow = Color(0xFFF1F5F3);
  static const Color _onSurface = Color(0xFF172B24);
  static const Color _onSurfaceVariant = Color(0xFF5C6B64);
  static const Color _outlineVariant = Color(0xFFD5E0DA);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNama);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final newName = _controller.text.trim();

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid);

      if (widget.docExists) {
        await docRef.update({'nama': newName});
      } else {
        await docRef.set({
          'nama': newName,
          'email': widget.currentEmail == '-'
              ? (widget.user.email ?? '')
              : widget.currentEmail,
        }, SetOptions(merge: true));
      }

      // Sinkronkan displayName FirebaseAuth secara best-effort
      try {
        await widget.user.updateDisplayName(newName);
      } catch (_) {
        // Abaikan jika gagal memperbarui displayName Auth
      }

      if (!mounted) return;
      Navigator.of(context).pop('Nama berhasil diperbarui.');
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Gagal memperbarui nama: ${e.message ?? e.code}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Terjadi kesalahan saat menyimpan nama.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surfaceCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.edit_outlined, color: _primary),
          SizedBox(width: 8),
          Text(
            'Edit Nama',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _onSurface,
            ),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _controller,
              enabled: !_isSaving,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: 'Nama Lengkap',
                hintText: 'Masukkan nama lengkap kamu',
                filled: true,
                fillColor: _surfaceLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _primary, width: 1.5),
                ),
              ),
              validator: (value) {
                final trimmed = (value ?? '').trim();
                if (trimmed.isEmpty) {
                  return 'Nama tidak boleh kosong.';
                }
                if (trimmed.length < 2) {
                  return 'Nama minimal 2 karakter.';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                if (!_isSaving) _submit();
              },
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: const TextStyle(fontSize: 12, color: _error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: _onSurfaceVariant),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          style: FilledButton.styleFrom(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
