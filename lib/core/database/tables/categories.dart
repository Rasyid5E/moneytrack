import 'package:drift/drift.dart';

/// Kategori transaksi.
/// Blueprint §9: id, workspace_id, name, type, icon, color, is_system.
///
/// - type: 'income' | 'expense'
/// - icon: nama icon (dipetakan via `CategoryIcons.fromName`)
/// - color: ARGB int
/// - is_system: true → tidak bisa dihapus (Makan, Gaji, dll.)
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get type => text()();
  TextColumn get icon => text().nullable()();
  IntColumn get color => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
