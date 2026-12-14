import 'package:intl/intl.dart';

/// Utility untuk format Rupiah.
///
/// Blueprint §9: nominal disimpan sebagai INTEGER rupiah utuh.
/// Tidak ada desimal — Rp 1.000 = 1000, bukan 1000.00.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _full = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Format penuh: `Rp 1.000.000`.
  static String format(int amount) => _full.format(amount);

  /// Format compact untuk kartu kecil / mobile: `Rp 1,5 jt`.
  ///
  /// Berguna untuk dashboard / chart axis.
  static String compact(int amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000000) {
      final v = (abs / 1000000000).toStringAsFixed(1).replaceAll('.0', '');
      return '${sign}Rp $v M';
    }
    if (abs >= 1000000) {
      final v = (abs / 1000000).toStringAsFixed(1).replaceAll('.0', '');
      return '${sign}Rp $v jt';
    }
    if (abs >= 1000) {
      final v = (abs / 1000).toStringAsFixed(0);
      return '${sign}Rp $v rb';
    }
    return '$sign${format(abs)}';
  }

  /// Parse user input menjadi integer.
  ///
  /// Strip semua non-digit. Return null jika tidak ada digit.
  /// Contoh: `"Rp 1.000.000"` → `1000000`.
  static int? parse(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }
}
