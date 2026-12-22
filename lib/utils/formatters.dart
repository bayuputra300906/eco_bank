/// Utilitas pemformatan angka, rupiah, tanggal, dan inisial pengguna EcoBank.
abstract final class AppFormatters {
  /// Memformat nominal integer menjadi format Rupiah (`Rp 16.000`).
  static String formatRupiah(int amount) {
    final bool isNegative = amount < 0;
    final String digits = amount.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int reverseIdx = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIdx > 1 && reverseIdx % 3 == 1) {
        buffer.write('.');
      }
    }
    return isNegative ? '-Rp $buffer' : 'Rp $buffer';
  }

  /// Memformat berat kilogram dengan koma desimal Indonesia (`5,0`).
  static String formatWeight(double kg) {
    final String fixed = kg == kg.roundToDouble()
        ? kg.toStringAsFixed(1)
        : kg.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
    return fixed.replaceAll('.', ',');
  }

  /// Memformat tanggal ke format singkat Indonesia (`18 Des 2026`).
  static String formatDate(DateTime? date) {
    if (date == null) return 'Baru saja';
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final String day = date.day.toString().padLeft(2, '0');
    return '$day ${months[date.month - 1]} ${date.year}';
  }

  /// Menghasilkan maksimal 2 huruf inisial dari nama pengguna.
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'EB';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}
