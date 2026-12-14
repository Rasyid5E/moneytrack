import 'package:drift/drift.dart';

/// Akun keuangan (tempat uang disimpan).
/// Blueprint §9: id, workspace_id, name, type, opening_balance, is_active.
///
/// - type: 'cash' | 'bank' | 'ewallet' | 'card' | 'other'
/// - opening_balance: saldo awal, dalam rupiah utuh (int)
/// - is_active: soft-delete flag — akun tidak dihapus jika ada transaksi,
///   cukup dinonaktifkan
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get type => text()();
  IntColumn get openingBalance => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
