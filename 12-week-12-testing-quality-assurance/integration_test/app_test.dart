import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week12_testing_qa/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tambah catatan dan cari catatan yang baru ditambahkan', (
    tester,
  ) async {
    const title = 'Catatan QA Integration';

    app.main();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      title,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    for (
      var cleanupCount = 0;
      cleanupCount < 10 &&
          find.byTooltip('Hapus catatan').evaluate().isNotEmpty;
      cleanupCount++
    ) {
      await tester.tap(find.byTooltip('Hapus catatan').first);
      await tester.pumpAndSettle();
    }

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      '',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), title);
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(ListView), matching: find.text(title)),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      title,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(ListView), matching: find.text(title)),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Hapus catatan'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(ListView), matching: find.text(title)),
      findsNothing,
    );
  });
}
