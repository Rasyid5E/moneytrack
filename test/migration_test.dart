import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/features/workspace/data/workspace_repository.dart';
import 'package:moneytrack/features/profile/data/profile_repository.dart';

void main() {
  test('Migrasi v1 menjaga profil, workspace dan pemilik', () async {
    final dir = await Directory.systemTemp.createTemp('moneytrack-migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/old.sqlite');
    final old = sqlite3.open(file.path);
    old.execute('''
 CREATE TABLE app_profiles(id TEXT PRIMARY KEY,display_name TEXT NOT NULL,pin_hash TEXT,pin_salt TEXT,created_at INTEGER NOT NULL);
 CREATE TABLE workspaces(id TEXT PRIMARY KEY,name TEXT NOT NULL,type TEXT NOT NULL,owner_profile_id TEXT NOT NULL,currency_code TEXT NOT NULL DEFAULT 'IDR',created_at INTEGER NOT NULL);
 INSERT INTO app_profiles VALUES ('p','Lama',null,null,100);
 INSERT INTO workspaces VALUES ('w','Rumah','family','p','IDR',100);
 PRAGMA user_version=1;
 ''');
    old.close();
    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.appProfiles).getSingle()).displayName, 'Lama');
    final repo = WorkspaceRepository(db);
    expect((await repo.forProfile('p')).single.name, 'Rumah');
    expect(await repo.roleOf('w', 'p'), 'owner');
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      2,
    );
  });
  test(
    'PIN dan keanggotaan terpisah, gagal menambah pemilik membatalkan workspace',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ProfileRepository(db);
      final ws = WorkspaceRepository(db);
      final a = await repo.createProfile(displayName: 'Ayu', pin: '000123');
      final b = await repo.createProfile(displayName: 'Budi', pin: '000123');
      expect(a.pinHash, isNot(b.pinHash));
      expect(await repo.verifyPin(a.id, '000123'), isTrue);
      await repo.changePin(profileId: a.id, oldPin: '000123', newPin: '123456');
      expect(await repo.verifyPin(a.id, '000123'), isFalse);
      expect(await repo.verifyPin(a.id, '123456'), isTrue);
      await ws.createWorkspace(
        name: 'Kos',
        type: 'personal',
        ownerProfileId: a.id,
      );
      expect(await ws.forProfile(b.id), isEmpty);
      await db.customStatement(
        "CREATE TRIGGER reject_member BEFORE INSERT ON workspace_members BEGIN SELECT RAISE(ABORT,'test'); END",
      );
      await expectLater(
        ws.createWorkspace(name: 'Batal', type: 'family', ownerProfileId: a.id),
        throwsA(isA<SqliteException>()),
      );
      expect((await db.select(db.workspaces).get()).single.name, 'Kos');
    },
  );
}
