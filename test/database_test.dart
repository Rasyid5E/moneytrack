import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/core/database/smoke_test.dart';

void main() {
  test('Smoke test bisa diulang tanpa menghapus data lama', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.appProfiles)
        .insert(
          AppProfilesCompanion.insert(
            id: 'old',
            displayName: 'Pengguna',
            createdAt: DateTime.now(),
          ),
        );
    for (var i = 0; i < 2; i++) {
      expect(await runDatabaseSmokeTest(db), contains('SEMUA TEST PASSED'));
      expect((await db.select(db.appProfiles).getSingle()).id, 'old');
      expect(await db.select(db.workspaces).get(), isEmpty);
    }
  });
}
