import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:drift/native.dart';
import 'package:moneytrack/app/app.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/core/database/database_provider.dart';
import 'package:moneytrack/features/profile/presentation/auth_provider.dart';
import 'package:moneytrack/features/workspace/data/workspace_repository.dart';
import 'package:moneytrack/features/profile/data/profile_repository.dart';

void main() {
  testWidgets('Profil: akun, saldo, kategori, ikon, urutan dan tag', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final scope = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(db.close);
    addTearDown(scope.dispose);
    await tester.runAsync(() async {
      final profile = await ProfileRepository(
        db,
      ).createProfile(displayName: 'Rani', pin: '135790');
      final ws = await WorkspaceRepository(db).createWorkspace(
        name: 'Pribadi',
        type: 'personal',
        ownerProfileId: profile.id,
      );
      scope.read(sessionProvider.notifier).start(profile, ws);
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 860);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    const fonts = String.fromEnvironment('MODULE3_FONTS');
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
          'docs/pertemuan_3/$name.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> settle() async {
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 8),
      );
    }

    Future<void> hit(Finder item) async {
      await tester.ensureVisible(item);
      await settle();
      await tester.tap(item);
      await settle();
    }

    Future<void> tap(String label) => hit(find.text(label).last);
    Future<void> back() async {
      await tester.pageBack();
      await settle();
    }

    Future<void> enter(String text, [int index = 0]) async {
      await tester.enterText(find.byType(TextField).at(index), text);
      await settle();
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: UncontrolledProviderScope(
          container: scope,
          child: const MoneyTrackApp(),
        ),
      ),
    );
    await settle();
    await tap('Profil');
    await tap('Akun Keuangan');
    await tap('Akun Baru');
    await enter('Dompet');
    await tap('Buat Akun');
    await tap('Akun Baru');
    await enter('BCA');
    await hit(find.widgetWithText(ChoiceChip, 'Bank'));
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Bank'))
          .selected,
      isTrue,
    );
    for (final entry in {
      '1': 'Rp 1',
      '12': 'Rp 12',
      '120': 'Rp 120',
      '1200': 'Rp 1.200',
      '12000': 'Rp 12.000',
      '5000000': 'Rp 5.000.000',
    }.entries) {
      await enter(entry.key, 1);
      expect(
        tester.widget<TextField>(find.byType(TextField).last).controller!.text,
        entry.value,
      );
      if (entry.key != '120') await capture('Saldo-${entry.key}');
    }
    await tap('Buat Akun');
    expect(find.text('Rp 5.000.000'), findsNWidgets(2));
    await capture('Akun');
    await tap('BCA');
    await enter('BCA Utama');
    await tap('Simpan');
    await tap('BCA Utama');
    await hit(find.byTooltip('Arsipkan'));
    await tap('Arsipkan');
    expect(find.text('BCA Utama'), findsNothing);
    await back();
    await tap('Kategori');
    expect(find.text('Belanja'), findsOneWidget);
    await capture('Pengeluaran');
    await tap('Pemasukan');
    expect(find.text('Gaji'), findsOneWidget);
    await capture('Pemasukan');
    await tap('Pengeluaran');
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'Belanja')).onTap,
      isNull,
    );
    final handle = find.byIcon(Icons.drag_handle).first;
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 400));
    await drag.moveBy(const Offset(0, 24));
    await tester.pump(const Duration(milliseconds: 300));
    await drag.moveBy(const Offset(0, 100));
    await tester.pump(const Duration(milliseconds: 400));
    await drag.up();
    await settle();
    expect(
      tester.getTopLeft(find.text('Hiburan')).dy,
      lessThan(tester.getTopLeft(find.text('Belanja')).dy),
    );
    await tap('Kategori Baru');
    await enter('Kopi');
    await hit(find.byKey(const ValueKey(0xFF795548)));
    await tap('Ikon');
    await tester.enterText(find.byType(TextField).last, 'cafe');
    await settle();
    await capture('Ikon');
    await hit(find.byTooltip('local_cafe'));
    await capture('Kategori');
    await tap('Buat Kategori');
    await tap('Kopi');
    await enter('Kopi Susu');
    await tap('Simpan');
    await tap('Kopi Susu');
    await hit(find.byTooltip('Hapus kategori'));
    await tap('Hapus');
    expect(find.text('Kopi Susu'), findsNothing);
    await back();
    await tap('Tag');
    await hit(find.byType(FloatingActionButton));
    await enter('Kantor');
    await tap('Simpan');
    expect(find.text('Kantor'), findsOneWidget);
    await capture('Tag');
    await hit(find.byTooltip('Edit tag'));
    await enter('Kerja');
    await tap('Simpan');
    expect(find.text('Kerja'), findsOneWidget);
    await hit(find.byTooltip('Hapus tag'));
    await tap('Hapus');
    expect(find.text('Belum ada tag'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
