import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/core/utils/rupiah_input_formatter.dart';
import 'package:moneytrack/features/accounts/data/account_repository.dart';
import 'package:moneytrack/features/categories/data/category_repository.dart';
import 'package:moneytrack/features/categories/data/tag_repository.dart';
import 'package:moneytrack/features/profile/data/profile_repository.dart';
import 'package:moneytrack/features/workspace/data/workspace_repository.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  for (final version in [2, 3]) {
    test(
      'Migrasi v$version ke v4 menjaga data dan urutan saat dibuka kembali',
      () async {
        final temp = await Directory.systemTemp.createTemp(
          'moneytrack-v$version-',
        );
        addTearDown(() => temp.delete(recursive: true));
        final file = File('${temp.path}/test.sqlite');
        final old = sqlite3.open(file.path);
        old.execute("""
 CREATE TABLE app_profiles(id TEXT PRIMARY KEY,display_name TEXT NOT NULL,pin_hash TEXT,pin_salt TEXT,created_at INTEGER NOT NULL);
 CREATE TABLE workspaces(id TEXT PRIMARY KEY,name TEXT NOT NULL,type TEXT NOT NULL,owner_profile_id TEXT NOT NULL,currency_code TEXT NOT NULL DEFAULT 'IDR',created_at INTEGER NOT NULL);
 CREATE TABLE workspace_members(workspace_id TEXT NOT NULL,profile_id TEXT NOT NULL,role TEXT NOT NULL,status TEXT NOT NULL DEFAULT 'active',joined_at INTEGER NOT NULL,PRIMARY KEY(workspace_id,profile_id));
 INSERT INTO app_profiles VALUES('p','Ayu','nilai-hash','salt',12);
 INSERT INTO workspaces VALUES('w','Rumah','family','p','IDR',12);
 INSERT INTO workspace_members VALUES('w','p','owner','active',12);
 PRAGMA user_version=$version;
 """);
        if (version == 3) {
          old.execute("""
 CREATE TABLE categories(id TEXT PRIMARY KEY, workspace_id TEXT NOT NULL, name TEXT NOT NULL, type TEXT NOT NULL,icon TEXT,color INTEGER,is_system INTEGER NOT NULL DEFAULT 0,created_at INTEGER NOT NULL);
 INSERT INTO categories VALUES ('legacy','w','Kopi','expense','local_cafe',NULL,0,12);
 CREATE TABLE accounts(id TEXT PRIMARY KEY, workspace_id TEXT NOT NULL,name TEXT NOT NULL,type TEXT NOT NULL,opening_balance INTEGER NOT NULL DEFAULT 0,is_active INTEGER NOT NULL DEFAULT 1,created_at INTEGER NOT NULL);
 CREATE TABLE tags(id TEXT PRIMARY KEY,workspace_id TEXT NOT NULL,name TEXT NOT NULL,color INTEGER,created_at INTEGER NOT NULL);
 INSERT INTO accounts VALUES('cash','w','Dompet','cash',12500,1,12);
 INSERT INTO tags VALUES('tag','w','Liburan',NULL,12);
 """);
        }
        old.close();
        final db = AppDatabase.forTesting(NativeDatabase(file));
        final repo = CategoryRepository(db);
        expect(
          (await db.select(db.appProfiles).getSingle()).pinHash,
          'nilai-hash',
        );
        expect(
          (await WorkspaceRepository(db).forProfile('p')).single.name,
          'Rumah',
        );
        if (version == 2) {
          expect(await db.select(db.categories).get(), isEmpty);
        }
        if (version == 3) {
          expect((await db.select(db.categories).getSingle()).sortOrder, 0);
          expect(
            (await db.select(db.accounts).getSingle()).openingBalance,
            12500,
          );
          expect((await db.select(db.tags).getSingle()).name, 'Liburan');
        }
        final groups = await Future.wait([
          repo.watchByWorkspace('w', type: 'expense').first,
          repo.watchByWorkspace('w', type: 'income').first,
        ]);
        expect(groups.first.where((c) => c.isSystem), hasLength(8));
        expect(groups.last, hasLength(5));
        final order = groups.first.reversed.map((c) => c.id).toList();
        await repo.reorder('w', 'expense', order);
        await db.close();
        final reopened = AppDatabase.forTesting(NativeDatabase(file));
        addTearDown(reopened.close);
        expect(
          (await reopened.customSelect('PRAGMA user_version').getSingle())
              .read<int>('user_version'),
          4,
        );
        final list = await CategoryRepository(
          reopened,
        ).forWorkspace('w', type: 'expense');
        expect(list.map((c) => c.id), order);
        expect(
          list.map((c) => c.sortOrder),
          List.generate(order.length, (i) => i),
        );
        expect(
          (await reopened.select(reopened.categories).get()).where(
            (c) => c.isSystem,
          ),
          hasLength(13),
        );
      },
    );
  }
  group('Data workspace', () {
    late AppDatabase db;
    late String id;
    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final p = await ProfileRepository(
        db,
      ).createProfile(displayName: 'Ayu', pin: '123456');
      id = (await WorkspaceRepository(db).createWorkspace(
        name: 'Kos',
        type: 'personal',
        ownerProfileId: p.id,
      )).id;
    });
    tearDown(() async => db.close());
    test(
      'Kategori bawaan terlindungi dan seed satu transaksi dengan workspace',
      () async {
        final categories = await db.select(db.categories).get();
        expect(categories, hasLength(13));
        final repo = CategoryRepository(db);
        final key = categories.first.id;
        await expectLater(
          repo.update(id: key, workspaceId: id, name: 'Ubah'),
          throwsA(isA<CategoryException>()),
        );
        await expectLater(
          repo.delete(key, workspaceId: id),
          throwsA(isA<CategoryException>()),
        );
        await expectLater(
          repo.reorder(id, 'income', [key]),
          throwsA(isA<CategoryException>()),
        );
        await db.customStatement(
          "CREATE TRIGGER reject_seed BEFORE INSERT ON categories BEGIN SELECT RAISE(ABORT,'test'); END",
        );
        final owner = (await db.select(db.appProfiles).getSingle()).id;
        await expectLater(
          WorkspaceRepository(db).createWorkspace(
            name: 'Batal',
            type: 'family',
            ownerProfileId: owner,
          ),
          throwsA(isA<SqliteException>()),
        );
        expect(
          (await db.select(db.workspaceMembers).getSingle()).workspaceId,
          id,
        );
        expect((await db.select(db.workspaces).getSingle()).id, id);
      },
    );
    test('Lima tipe akun, arsip dan pembatasan antar-workspace', () async {
      final repo = AccountRepository(db);
      for (final type in ['cash', 'bank', 'ewallet', 'card', 'other']) {
        await repo.create(
          workspaceId: id,
          name: type,
          type: type,
          openingBalance: type == 'bank' ? 5000000 : 0,
        );
      }
      final bank = (await repo.watchActive(id).first).firstWhere(
        (a) => a.type == 'bank',
      );
      expect(await repo.findById(bank.id, workspaceId: 'lain'), isNull);
      await repo.archive(bank.id, workspaceId: 'lain');
      expect(await repo.watchActive(id).first, hasLength(5));
      await repo.archive(bank.id, workspaceId: id);
      expect(await repo.watchActive(id).first, hasLength(4));
      expect(
        (await db.select(db.accounts).get())
            .singleWhere((a) => a.id == bank.id)
            .isActive,
        isFalse,
      );
      final tags = TagRepository(db);
      final tag = await tags.create(workspaceId: id, name: 'Kantor');
      await tags.delete(tag, workspaceId: 'lain');
      expect((await tags.watchByWorkspace(id).first).single.name, 'Kantor');
    });
  });
  test('Rupiah: ketik, hapus satu digit dan kosongkan', () {
    final f = RupiahInputFormatter();
    var value = TextEditingValue.empty;
    for (final digit in '12000'.split('')) {
      value = f.formatEditUpdate(
        value,
        TextEditingValue(text: value.text + digit),
      );
    }
    expect(value.text, 'Rp 12.000');
    value = f.formatEditUpdate(value, const TextEditingValue(text: 'Rp 12.00'));
    expect(value.text, 'Rp 1.200');
    expect(
      f.formatEditUpdate(value, const TextEditingValue(text: 'Rp ')).text,
      isEmpty,
    );
  });
}
