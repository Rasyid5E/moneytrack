import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

QueryExecutor openConnection() => LazyDatabase(() async {
  final sqlite = await WasmSqlite3.loadFromUrl(
    Uri.base.resolve('sqlite3.wasm'),
  );
  final fs = await IndexedDbFileSystem.open(dbName: 'moneytrack');
  sqlite.registerVirtualFileSystem(fs, makeDefault: true);
  return WasmDatabase(
    sqlite3: sqlite,
    path: '/moneytrack.sqlite',
    fileSystem: fs,
  );
});
