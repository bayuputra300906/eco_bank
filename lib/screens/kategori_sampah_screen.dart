import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Halaman daftar Kategori Sampah & harga per kg secara real-time.
///
/// Membaca koleksi `kategori_sampah` dari Cloud Firestore.
/// Field yang didukung per dokumen:
/// - `nama` / `name` (String)
/// - `harga_per_kg` / `hargaPerKg` / `harga` (num)
/// - `deskripsi` / `description` (String, opsional)
/// - `satuan` (String, opsional, default `kg`)
/// - `ikon` / `icon` (String, opsional)
/// - `warna` / `color` (String hex / nama warna atau int ARGB, opsional)
/// - `tips` (String, opsional)
class KategoriSampahScreen extends StatefulWidget {
  const KategoriSampahScreen({super.key});

  @override
  State<KategoriSampahScreen> createState() => _KategoriSampahScreenState();
}

enum _SortOption { namaAsc, hargaDesc, hargaAsc }

class _KategoriSampahScreenState extends State<KategoriSampahScreen> {
  static const Color _primaryGreen = Color(0xFF1B5E20);
  static const Color _accentGreen = Color(0xFF2E7D32);
  static const Color _surfaceTint = Color(0xFFF3F8F4);

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _SortOption _sortOption = _SortOption.namaAsc;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatRupiah(num value) {
    final isNegative = value < 0;
    final digits = value.round().abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final positionFromRight = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromRight > 1 && positionFromRight % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp ${buffer.toString()}';
  }

  String _readString(
    Map<String, dynamic> data,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return fallback;
  }

  num _readNum(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is num) return value;
      if (value is String) {
        final parsed = num.tryParse(value.replaceAll(',', '.'));
        if (parsed != null) return parsed;
      }
    }
    return 0;
  }

  IconData _resolveIcon(String iconName, String categoryName) {
    final key = '${iconName.toLowerCase()} ${categoryName.toLowerCase()}';
    if (key.contains('plastik') ||
        key.contains('plastic') ||
        key.contains('botol') ||
        key.contains('bottle')) {
      return Icons.local_drink_rounded;
    }
    if (key.contains('kertas') ||
        key.contains('paper') ||
        key.contains('kardus') ||
        key.contains('cardboard') ||
        key.contains('koran')) {
      return Icons.description_rounded;
    }
    if (key.contains('logam') ||
        key.contains('metal') ||
        key.contains('besi') ||
        key.contains('kaleng') ||
        key.contains('can') ||
        key.contains('aluminium')) {
      return Icons.hardware_rounded;
    }
    if (key.contains('kaca') || key.contains('glass') || key.contains('beling')) {
      return Icons.wine_bar_rounded;
    }
    if (key.contains('organik') ||
        key.contains('organic') ||
        key.contains('kompos') ||
        key.contains('daun')) {
      return Icons.eco_rounded;
    }
    if (key.contains('elektronik') ||
        key.contains('electronic') ||
        key.contains('ewaste') ||
        key.contains('baterai') ||
        key.contains('kabel')) {
      return Icons.devices_other_rounded;
    }
    if (key.contains('minyak') ||
        key.contains('jelantah') ||
        key.contains('oil')) {
      return Icons.water_drop_rounded;
    }
    if (key.contains('tekstil') ||
        key.contains('kain') ||
        key.contains('pakaian')) {
      return Icons.checkroom_rounded;
    }
    return Icons.recycling_rounded;
  }

  Color _resolveColor(dynamic rawColor, String categoryName) {
    if (rawColor is int) {
      return Color(rawColor);
    }
    if (rawColor is String && rawColor.trim().isNotEmpty) {
      final text = rawColor.trim().toLowerCase();
      final hexCandidate = text
          .replaceFirst('#', '')
          .replaceFirst('0x', '');
      if (RegExp(r'^[0-9a-f]{6}$').hasMatch(hexCandidate)) {
        return Color(int.parse('FF$hexCandidate', radix: 16));
      }
      if (RegExp(r'^[0-9a-f]{8}$').hasMatch(hexCandidate)) {
        return Color(int.parse(hexCandidate, radix: 16));
      }
      switch (text) {
        case 'green':
        case 'hijau':
          return const Color(0xFF2E7D32);
        case 'blue':
        case 'biru':
          return const Color(0xFF1565C0);
        case 'orange':
        case 'oranye':
          return const Color(0xFFEF6C00);
        case 'amber':
        case 'yellow':
        case 'kuning':
          return const Color(0xFFF9A825);
        case 'brown':
        case 'coklat':
        case 'cokelat':
          return const Color(0xFF6D4C41);
        case 'red':
        case 'merah':
          return const Color(0xFFC62828);
        case 'teal':
        case 'toska':
          return const Color(0xFF00796B);
        case 'purple':
        case 'ungu':
          return const Color(0xFF6A1B9A);
        case 'grey':
        case 'gray':
        case 'abu':
          return const Color(0xFF546E7A);
      }
    }

    final lower = categoryName.toLowerCase();
    if (lower.contains('plastik') || lower.contains('botol')) {
      return const Color(0xFF1565C0);
    }
    if (lower.contains('kertas') || lower.contains('kardus')) {
      return const Color(0xFF8D6E63);
    }
    if (lower.contains('logam') ||
        lower.contains('besi') ||
        lower.contains('kaleng')) {
      return const Color(0xFF546E7A);
    }
    if (lower.contains('kaca')) {
      return const Color(0xFF00838F);
    }
    if (lower.contains('organik')) {
      return const Color(0xFF2E7D32);
    }
    if (lower.contains('elektronik')) {
      return const Color(0xFF6A1B9A);
    }
    if (lower.contains('minyak') || lower.contains('jelantah')) {
      return const Color(0xFFEF6C00);
    }
    return _accentGreen;
  }

  void _resetSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  void _showDetailSheet(BuildContext context, _KategoriItem item) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(item.icon, color: item.color, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.nama,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatRupiah(item.hargaPerKg)} / ${item.satuan}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: item.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (item.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.deskripsi,
                    style: TextStyle(color: Colors.grey.shade800, height: 1.4),
                  ),
                ],
                if (item.tips.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          color: item.color,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.tips,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _accentGreen,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Tutup'),
                  ),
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
      backgroundColor: _surfaceTint,
      appBar: AppBar(
        backgroundColor: _primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Kategori Sampah',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          _buildSearchAndFilterHeader(),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('kategori_sampah')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return _buildEmptyState(
                    icon: Icons.cloud_off_rounded,
                    iconColor: Colors.redAccent,
                    title: 'Gagal Memuat Kategori',
                    subtitle:
                        'Tidak dapat terhubung ke Firestore. Periksa koneksi internet Anda.',
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return _buildEmptyState(
                    icon: Icons.recycling_outlined,
                    iconColor: _accentGreen,
                    title: 'Belum Ada Kategori Sampah',
                    subtitle:
                        'Daftar kategori dan harga per kg belum tersedia di database.',
                  );
                }

                final allItems = docs.map((doc) {
                  final data = doc.data();
                  final nama = _readString(
                    data,
                    ['nama', 'name', 'judul', 'kategori'],
                    fallback: doc.id,
                  );
                  final deskripsi = _readString(
                    data,
                    ['deskripsi', 'description', 'keterangan'],
                  );
                  final satuan = _readString(
                    data,
                    ['satuan', 'unit'],
                    fallback: 'kg',
                  );
                  final tips = _readString(data, ['tips', 'panduan']);
                  final harga = _readNum(
                    data,
                    ['harga_per_kg', 'hargaPerKg', 'harga', 'price'],
                  );
                  final rawIcon = _readString(data, ['ikon', 'icon']);
                  final rawColor = data['warna'] ?? data['color'];

                  return _KategoriItem(
                    id: doc.id,
                    nama: nama,
                    deskripsi: deskripsi,
                    satuan: satuan,
                    tips: tips,
                    hargaPerKg: harga,
                    icon: _resolveIcon(rawIcon, nama),
                    color: _resolveColor(rawColor, nama),
                  );
                }).toList();

                final query = _searchQuery.trim().toLowerCase();
                final filteredItems = allItems.where((item) {
                  if (query.isEmpty) return true;
                  return item.nama.toLowerCase().contains(query) ||
                      item.deskripsi.toLowerCase().contains(query);
                }).toList();

                filteredItems.sort((a, b) {
                  switch (_sortOption) {
                    case _SortOption.namaAsc:
                      return a.nama.toLowerCase().compareTo(
                            b.nama.toLowerCase(),
                          );
                    case _SortOption.hargaDesc:
                      return b.hargaPerKg.compareTo(a.hargaPerKg);
                    case _SortOption.hargaAsc:
                      return a.hargaPerKg.compareTo(b.hargaPerKg);
                  }
                });

                if (filteredItems.isEmpty) {
                  return _buildEmptyState(
                    icon: Icons.search_off_rounded,
                    iconColor: Colors.grey.shade600,
                    title: 'Kategori Tidak Ditemukan',
                    subtitle:
                        'Tidak ada kategori yang cocok dengan "$_searchQuery".',
                    actionLabel: 'Reset Pencarian',
                    onAction: _resetSearch,
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        query.isEmpty
                            ? 'Menampilkan ${filteredItems.length} kategori sampah'
                            : 'Menampilkan ${filteredItems.length} dari ${allItems.length} kategori',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: filteredItems.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          return _buildKategoriCard(context, item);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: _primaryGreen,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari kategori sampah (mis. Plastik, Kardus)...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: _resetSearch,
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSortChip(label: 'Nama A-Z', option: _SortOption.namaAsc),
                const SizedBox(width: 8),
                _buildSortChip(
                  label: 'Harga Tertinggi',
                  option: _SortOption.hargaDesc,
                ),
                const SizedBox(width: 8),
                _buildSortChip(
                  label: 'Harga Terendah',
                  option: _SortOption.hargaAsc,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip({
    required String label,
    required _SortOption option,
  }) {
    final isSelected = _sortOption == option;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _sortOption = option),
      selectedColor: Colors.white,
      backgroundColor: Colors.white.withValues(alpha: 0.16),
      labelStyle: TextStyle(
        color: isSelected ? _primaryGreen : Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 12.5,
      ),
      side: BorderSide.none,
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildKategoriCard(BuildContext context, _KategoriItem item) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetailSheet(context, item),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: item.color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, color: item.color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B3A23),
                      ),
                    ),
                    if (item.deskripsi.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        item.deskripsi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatRupiah(item.hargaPerKg),
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: item.color,
                    ),
                  ),
                  Text(
                    'per ${item.satuan}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: iconColor),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B3A23),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KategoriItem {
  const _KategoriItem({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.satuan,
    required this.tips,
    required this.hargaPerKg,
    required this.icon,
    required this.color,
  });

  final String id;
  final String nama;
  final String deskripsi;
  final String satuan;
  final String tips;
  final num hargaPerKg;
  final IconData icon;
  final Color color;
}
