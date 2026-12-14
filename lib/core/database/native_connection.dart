import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Membuka koneksi SQLite dari file di direktori privat aplikasi.
///
/// - `LazyDatabase` = koneksi dibuka saat pertama dibutuhkan (bukan saat konstruktor)
/// - `NativeDatabase.createInBackground` = query dijalankan di isolate terpisah
/// sehingga UI tidak freeze untuk query berat.
LazyDatabase openConnection() {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, 'moneytrack.sqlite'));
    return NativeDatabase.createInBackground(dbFile);
  });
}
