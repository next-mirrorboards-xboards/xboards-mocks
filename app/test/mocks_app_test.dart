import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xboards_mocks_app/mocks_app.dart';
import 'package:xboards_mocks_app/registry.dart';
import 'package:xboards_mocks_standard/checks.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

void main() {
  setUpAll(loadMockFonts);

  test('Każda tablica ma inny adres', () {
    final ids = boards.map((board) => board.id).toSet();
    expect(ids, hasLength(boards.length));
  });

  for (final MapEntry(key: name, value: window) in checkedWindows.entries) {
    testWidgets('Z rejestru wchodzi się do makiety i wraca: $name', (tester) async {
      tester.view
        ..physicalSize = window
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MocksApp());

      for (final board in boards) {
        final card = find.text(board.name);
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(find.byType(MockFrame), findsOneWidget);

        Navigator.of(tester.element(find.byType(MockFrame))).pop();
        await tester.pumpAndSettle();
        expect(find.text(board.name), findsOneWidget);
      }
    });
  }
}
