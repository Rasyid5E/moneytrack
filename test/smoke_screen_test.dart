import 'dart:io';
import 'dart:ui' as ui;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneytrack/app/app.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/core/database/database_provider.dart';

void main() {
  testWidgets('Buka layar database dan verifikasi hasil tes', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 840);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    const fonts = String.fromEnvironment('REPORT_FONTS');
    if (fonts.isNotEmpty) {
      await tester.runAsync(() async {
        for (final entry in {
          'Roboto': 'roboto-regular.ttf',
          'MaterialIcons': 'materialicons-regular.otf',
          'monospace': 'roboto-regular.ttf',
        }.entries) {
          final loader = FontLoader(entry.key);
          loader.addFont(
            File(
              '$fonts/${entry.value}',
            ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
          );
          await loader.load();
        }
      });
    }
    Future<void> capture(String name) async {
      if (fonts.isEmpty) return;
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          'docs/screenshots/$name.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const MoneyTrackApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await capture('Home');
    if (fonts.isNotEmpty) {
      for (final name in [
        'Transaksi',
        'Anggaran',
        'Laporan',
        'Profil',
        'Home',
      ]) {
        await tester.tap(find.widgetWithText(NavigationDestination, name));
        await tester.pumpAndSettle();
        await capture(name);
      }
    }
    await tester.tap(find.byTooltip('DB Smoke Test'));
    await tester.pumpAndSettle();
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Jalankan Test'),
    );
    await tester.runAsync(button.onPressed! as Future<void> Function());
    await tester.pumpAndSettle();
    expect(find.textContaining('SEMUA TEST PASSED'), findsOneWidget);
    await capture('Database');
  });
}
