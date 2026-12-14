import 'package:uuid/uuid.dart';
import 'app_database.dart';

Future<String> runDatabaseSmokeTest(AppDatabase db) async {
  final buffer = StringBuffer();

  try {
    await db.transaction(() async {
      buffer.writeln('1. Database terbuka');

      // Insert profile
      final profileId = const Uuid().v4();
      await db
          .into(db.appProfiles)
          .insert(
            AppProfilesCompanion.insert(
              id: profileId,
              displayName: 'Test User',
              createdAt: DateTime.now(),
            ),
          );
      buffer.writeln('2. Insert profile  ($profileId)');

      // Insert workspace
      final wsId = const Uuid().v4();
      await db
          .into(db.workspaces)
          .insert(
            WorkspacesCompanion.insert(
              id: wsId,
              name: 'Personal',
              type: 'personal',
              ownerProfileId: profileId,
              createdAt: DateTime.now(),
            ),
          );
      buffer.writeln('3. Insert workspace ');

      // Query
      final profiles = await db.select(db.appProfiles).get();
      final workspaces = await db.select(db.workspaces).get();

      buffer.writeln(
        '4. Query  -- ${profiles.length} profile, '
        '${workspaces.length} workspace',
      );

      // Stream (reactive)
      final streamCount = await db.select(db.appProfiles).watch().first;
      buffer.writeln('5. Reactive stream  -- ${streamCount.length} rows');

      if (!profiles.any((p) => p.id == profileId) ||
          !workspaces.any(
            (w) =>
                w.id == wsId &&
                w.ownerProfileId == profileId &&
                w.currencyCode == 'IDR',
          ) ||
          !streamCount.any((p) => p.id == profileId)) {
        throw StateError('Data tidak sesuai');
      }

      // Cleanup supaya bisa test ulang
      await (db.delete(db.workspaces)..where((w) => w.id.equals(wsId))).go();
      await (db.delete(
        db.appProfiles,
      )..where((p) => p.id.equals(profileId))).go();
    });
    buffer.writeln('6. Cleanup selesai\n\nSEMUA TEST PASSED');
  } catch (e, st) {
    buffer.writeln('\n ERROR: $e');
    buffer.writeln(st.toString().split('\n').take(3).join('\n'));
  }

  return buffer.toString();
}
