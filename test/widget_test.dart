import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/app/app.dart';

void main() {
  testWidgets('Lima tab dan navigasi kembali ke Home', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MoneyTrackApp()));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    for (final title in [
      'Home',
      'Transaksi',
      'Anggaran',
      'Laporan',
      'Profil',
      'Home',
    ]) {
      await tester.tap(find.widgetWithText(NavigationDestination, title));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
    }
  });
}
