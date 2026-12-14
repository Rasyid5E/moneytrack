import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/seed.dart';

class CategoryException implements Exception {
  final String message;
  CategoryException(this.message);
  @override
  String toString() => message;
}

class CategoryRepository {
  final AppDatabase _db;
  CategoryRepository(this._db);

  SimpleSelectStatement<$CategoriesTable, Category> _query(
    String workspaceId,
    String? type,
  ) {
    final q = _db.select(_db.categories)
      ..where((t) => t.workspaceId.equals(workspaceId));
    if (type != null) {
      q.where((t) => t.type.equals(type));
    }
    q.orderBy([
      (t) => OrderingTerm.asc(t.sortOrder),
      (t) => OrderingTerm.asc(t.name),
      (t) => OrderingTerm.asc(t.id),
    ]);
    return q;
  }

  /// Stream kategori per workspace, dipisah per type.
  Stream<List<Category>> watchByWorkspace(
    String workspaceId, {
    String? type,
  }) async* {
    await ensureCategoriesSeeded(_db, workspaceId);
    yield* _query(workspaceId, type).watch();
  }

  Future<List<Category>> forWorkspace(
    String workspaceId, {
    String? type,
  }) async {
    // Lazy seed untuk workspace lama (dari P2)
    await ensureCategoriesSeeded(_db, workspaceId);

    return _query(workspaceId, type).get();
  }

  Future<Category?> findById(String id, String workspaceId) =>
      (_db.select(_db.categories)
            ..where((t) => t.id.equals(id) & t.workspaceId.equals(workspaceId)))
          .getSingleOrNull();

  Future<String> create({
    required String workspaceId,
    required String name,
    required String type,
    String? icon,
    int? color,
  }) async {
    if (name.trim().isEmpty) {
      throw CategoryException('Nama kategori tidak boleh kosong');
    }
    if (type != 'income' && type != 'expense') {
      throw CategoryException('Tipe kategori tidak valid');
    }
    await ensureCategoriesSeeded(_db, workspaceId);
    final id = const Uuid().v4();
    await _db
        .into(_db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            workspaceId: workspaceId,
            name: name.trim(),
            type: type,
            icon: Value(icon),
            color: Value(color),
            isSystem: const Value(false),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<void> update({
    required String id,
    required String workspaceId,
    required String name,
    String? icon,
    int? color,
  }) async {
    final existing =
        await (_db.select(_db.categories)..where(
              (t) => t.id.equals(id) & t.workspaceId.equals(workspaceId),
            ))
            .getSingleOrNull();
    if (name.trim().isEmpty) {
      throw CategoryException('Nama kategori tidak boleh kosong');
    }
    if (existing == null) throw CategoryException('Kategori tidak ditemukan');
    if (existing.isSystem) {
      throw CategoryException('Kategori sistem tidak bisa diubah');
    }
    await (_db.update(
      _db.categories,
    )..where((t) => t.id.equals(id) & t.workspaceId.equals(workspaceId))).write(
      CategoriesCompanion(
        name: Value(name.trim()),
        icon: Value(icon),
        color: Value(color),
      ),
    );
  }

  Future<void> reorder(String workspaceId, String type, List<String> ids) =>
      _db.transaction(() async {
        final table = _db.categories;
        final current =
            await (_db.select(table)..where(
                  (t) =>
                      t.workspaceId.equals(workspaceId) & t.type.equals(type),
                ))
                .get();
        final keys = ids.toSet();
        if (keys.length != ids.length ||
            current.length != ids.length ||
            current.any((item) => !keys.contains(item.id))) {
          throw CategoryException('Daftar berubah. Coba urutkan kembali.');
        }
        await _db.batch((batch) {
          for (var i = 0; i < ids.length; i++) {
            batch.update(
              table,
              CategoriesCompanion(sortOrder: Value(i)),
              where: (t) =>
                  t.id.equals(ids[i]) &
                  t.workspaceId.equals(workspaceId) &
                  t.type.equals(type),
            );
          }
        });
      });

  Future<void> delete(String id, {required String workspaceId}) async {
    final existing =
        await (_db.select(_db.categories)..where(
              (t) => t.id.equals(id) & t.workspaceId.equals(workspaceId),
            ))
            .getSingleOrNull();
    if (existing == null) return;
    if (existing.isSystem) {
      throw CategoryException('Kategori sistem tidak bisa dihapus');
    }
    await (_db.delete(
      _db.categories,
    )..where((t) => t.id.equals(id) & t.workspaceId.equals(workspaceId))).go();
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.read(appDatabaseProvider));
});
