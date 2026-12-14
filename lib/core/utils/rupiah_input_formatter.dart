import 'package:flutter/services.dart';

import 'currency_formatter.dart';

/// TextInputFormatter yang otomatis format Rupiah saat user mengetik.
///
/// Input: `1` → tampil `Rp 1`
/// Input: `12` → `Rp 12`
/// Input: `12000` → `Rp 12.000`
/// Backspace dari `Rp 12.000` → `Rp 1.200`
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return const TextEditingValue();
    }

    final amount = CurrencyFormatter.parse(newValue.text);
    if (newValue.text.trim() == 'Rp') return TextEditingValue.empty;
    if (amount == null ||
        amount > 9007199254740991 ||
        newValue.text.contains('-')) {
      return oldValue;
    }

    final formatted = CurrencyFormatter.format(amount);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
