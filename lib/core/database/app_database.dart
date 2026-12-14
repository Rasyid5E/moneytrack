import 'package:drift/drift.dart';
import 'web_connection.dart' if (dart.library.io) 'native_connection.dart';
import 'tables/accounts.dart';
import 'tables/categories.dart';
import 'tables/tags.dart';

import 'tables/app_profiles.dart';
import 'tables/workspaces.dart';
import 'tables/workspace_members.dart';

// Bagian yang akan di-generate oleh build_runner.
// File app_database.g.dart belum ada sampai kita jalankan build_runner.
part 'app_database.g.dart';

/// Database utama MoneyTrack.
///
/// Semua akses database HARUS lewat instance AppDatabase ini
/// (di-inject via Riverpod di Langkah 6).
@DriftDatabase(
  tables: [
    AppProfiles,
    Workspaces,
    WorkspaceMembers,
    Accounts,
    Categories,
    Tags,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  /// Konstruktor untuk testing dengan database in-memory.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  /// Strategi migrasi.
  /// Setiap kali tabel berubah di pertemuan berikutnya,
  /// bump `schemaVersion` dan tambahkan langkah di `onUpgrade`.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // Aktifkan foreign key di setiap koneksi
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onUpgrade: (m, from, to) async {
      await transaction(() async {
        if (from < 2) {
          await m.createTable(workspaceMembers);
          await customStatement(
            '''INSERT INTO workspace_members (workspace_id,profile_id,role,status,joined_at)
 SELECT id,owner_profile_id,'owner','active',created_at FROM workspaces''',
          );
        }
        if (from < 3) {
          await m.createTable(accounts);
          await m.createTable(categories);
          await m.createTable(tags);
        } else if (from == 3) {
          // createTable already includes sortOrder for earlier versions.
          await m.addColumn(categories, categories.sortOrder);
        }
      });
    },
    beforeOpen: (details) async {
      // Selalu pastikan foreign_key menyala (juga saat DB sudah ada)
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
