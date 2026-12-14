import 'dart:io';
import 'package:moneytrack/app/router/app_router.dart';
import 'dart:ui' as ui;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneytrack/app/app.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/core/database/database_provider.dart';

import 'package:moneytrack/core/security/biometric_service.dart';

class TestBiometrics implements BiometricService {
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<bool> authenticate({required String reason}) async => true;
}

void main() {
  testWidgets('Profil, PIN, workspace, navigasi dan kunci aplikasi', (
    tester,
  ) async {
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
          'docs/pertemuan_2/$name.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    FlutterSecureStorage.setMockInitialValues({});
    await tester.runAsync(() => db.customSelect('SELECT 1').get());
    Future<void> start() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            key: UniqueKey(),
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              biometricServiceProvider.overrideWithValue(TestBiometrics()),
            ],
            child: const MoneyTrackApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(String label) async {
      if (label == 'Buat Workspace') {
        final button = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, label),
        );
        await tester.runAsync(button.onPressed! as Future<void> Function());
      } else {
        await tester.tap(find.text(label).last);
      }
      await tester.pumpAndSettle();
    }

    Future<void> enter(String value, [int index = 0]) async {
      await tester.enterText(find.byType(TextField).at(index), value);
      await tester.pump(const Duration(seconds: 2));
    }

    await start();
    await capture('Welcome');
    await tap('Mulai');
    await enter('Rani');
    await capture('ProfilBaru');
    await tap('Lanjut');
    await enter('135790');
    await enter('135790', 1);
    await capture('BuatPIN');
    await tap('Buat Profil');
    await enter('Pribadi Saya');
    await capture('Workspace');
    await tap('Buat Workspace');
    expect(
      find.byType(NavigationDestination),
      findsNWidgets(5),
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((e) => e.data)
          .join(' '),
    );
    await tap('Pribadi Saya');
    await tap('Tambah Workspace');
    await enter('Rumah');
    await tap('Keluarga');
    await tap('Buat Workspace');
    await tap('Rumah');
    await capture('Home');
    await tap('Pribadi Saya');
    for (final tab in ['Transaksi', 'Anggaran', 'Laporan', 'Home', 'Profil']) {
      await tap(tab);
      expect(find.widgetWithText(AppBar, tab), findsOneWidget);
    }
    await tap('Biometrik');
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    await capture('Profil');
    await tap('Biometrik');
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
    await tap('Kunci Aplikasi');
    await capture('BukaPIN');
    final router = ProviderScope.containerOf(
      tester.element(find.byType(MoneyTrackApp)),
      listen: false,
    ).read(routerProvider);
    for (final route in [
      Routes.home,
      Routes.profile,
      Routes.createWorkspace,
      Routes.accounts,
      Routes.accountNew,
      '/accounts/abc/edit',
      Routes.categories,
      Routes.categoryNew,
      '/categories/abc/edit',
      Routes.tags,
      '/db-test',
    ]) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(find.text('Buka'), findsOneWidget);
    }
    for (var n = 1; n <= 5; n++) {
      await enter('105790');
      await tap('Buka');
      if (n < 5) expect(find.textContaining('percobaan ke-$n'), findsOneWidget);
    }
    expect(find.textContaining('Tunggu 30 detik'), findsOneWidget);
    await tester.pump(const Duration(seconds: 28));
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    await tester.pump(const Duration(seconds: 3));
    await enter('135790');
    await tap('Buka');
    expect(find.byType(NavigationBar), findsOneWidget);
    await start();
    expect(find.text('Buka'), findsOneWidget);
    await enter('135790');
    await tap('Buka');
    await tap('Profil');
    await tap('Keluar & Lupakan Profil');
    await tap('Keluar');
    await tap('Masuk dengan profil tersimpan');
    await tap('Rani');
    expect(find.text('Buka'), findsOneWidget);
    final row = await db
        .customSelect('SELECT display_name,pin_hash,pin_salt FROM app_profiles')
        .getSingle();
    expect(row.read<String>('pin_hash'), matches(RegExp(r'^[0-9a-f]{64}$')));
    if (fonts.isNotEmpty) {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Roboto'),
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'SQLite  /  app_profiles',
                    style: TextStyle(fontSize: 24),
                  ),
                  const Divider(),
                  for (final field in row.data.entries) ...[
                    const SizedBox(height: 24),
                    Text(field.key, style: const TextStyle(color: Colors.blue)),
                    Text(
                      field.value.toString(),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await capture('Hash');
    }
  });
}
