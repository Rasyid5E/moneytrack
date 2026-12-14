import 'package:material_ui/material_ui.dart';

/// Tipe akun keuangan (5 jenis).
/// Blueprint §4.5: tunai, rekening bank, e-wallet, kartu, lainnya.
enum AccountType {
  cash('cash', 'Tunai', Icons.money_outlined),
  bank('bank', 'Bank', Icons.account_balance_outlined),
  ewallet('ewallet', 'E-Wallet', Icons.wallet_outlined),
  card('card', 'Kartu', Icons.credit_card_outlined),
  other('other', 'Lainnya', Icons.account_balance_wallet_outlined);

  final String code;
  final String label;
  final IconData icon;

  const AccountType(this.code, this.label, this.icon);

  static AccountType fromCode(String code) =>
      values.firstWhere((t) => t.code == code, orElse: () => AccountType.other);
}
