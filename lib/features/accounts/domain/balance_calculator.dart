import '../../transactions/domain/transaction_entry.dart';

/// Kalkulator saldo akun.
///
/// Blueprint §10 aturan keuangan:
/// - Semua nominal dalam integer rupiah (tidak ada floating point)
/// - Transfer mengurangi sumber dan menambah tujuan
/// - Refund menambah saldo (karena mengurangi expense)
/// - Transaksi yang di-soft-delete tidak dihitung
class BalanceCalculator {
  BalanceCalculator._();

  /// Hitung saldo terkini sebuah akun.
  ///
  /// [openingBalance] = saldo awal dari tabel accounts.
  /// [entries] = semua transaksi yang melibatkan akun ini
  ///             (boleh include transaksi akun lain — akan difilter).
  static int compute({
    required String accountId,
    required int openingBalance,
    required List<TransactionEntry> entries,
  }) {
    var balance = openingBalance;

    for (final e in entries) {
      if (e.isDeleted) continue;

      switch (e.type) {
        case 'income':
        case 'refund':
        case 'adjustment':
          // Uang masuk ke akun ini
          if (e.accountId == accountId) balance += e.amount;
          break;

        case 'expense':
          // Uang keluar dari akun ini
          if (e.accountId == accountId) balance -= e.amount;
          break;

        case 'transfer':
          // Transfer: 1 transaksi, 2 efek
          if (e.accountId == accountId) {
            balance -= e.amount; // keluar dari sumber
          }
          if (e.destinationAccountId == accountId) {
            balance += e.amount; // masuk ke tujuan
          }
          break;
      }
    }

    return balance;
  }

  /// Hitung total saldo dari semua akun aktif.
  ///
  /// Total ini = jumlah kekayaan user di semua akun.
  /// Transfer tidak mengubah total (in-out cancel).
  static int computeTotal({
    required Map<String, int> openingBalances, // accountId → openingBalance
    required List<TransactionEntry> entries,
  }) {
    var total = 0;
    for (final opening in openingBalances.values) {
      total += opening;
    }
    for (final e in entries) {
      if (e.isDeleted) continue;
      final included = openingBalances.containsKey(e.accountId);
      switch (e.type) {
        case 'income':
        case 'refund':
        case 'adjustment':
          if (included) total += e.amount;
        case 'expense':
          if (included) total -= e.amount;
        case 'transfer':
          if (included) total -= e.amount;
          if (openingBalances.containsKey(e.destinationAccountId)) {
            total += e.amount;
          }
      }
    }
    return total;
  }
}
