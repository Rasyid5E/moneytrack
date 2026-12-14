import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneytrack/features/dashboard/presentation/db_smoke_test_screen.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/core/database/database_provider.dart';

void main() {
  testWidgets('DB Smoke Test', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: DbSmokeTestScreen()),
      ),
    );
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Jalankan Test'),
    );
    await tester.runAsync(button.onPressed! as Future<void> Function());
    await tester.pumpAndSettle();
    expect(find.textContaining('SEMUA TEST PASSED'), findsOneWidget);
  });
}
