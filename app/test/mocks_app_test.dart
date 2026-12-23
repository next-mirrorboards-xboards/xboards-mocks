import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xboards_mocks_app/mocks_app.dart';
import 'package:xboards_mocks_app/registry.dart';
import 'package:xboards_mocks_standard/checks.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

final _brokenText = RegExp(r'\bnull\b|\bNaN\b|Instance of|\$\{');

OpenBoards _boardsIn(WidgetTester tester) => MockScope.of(tester.element(find.byType(MocksMenu))).boards!;

String _textIn(WidgetTester tester) => tester
    .widgetList<RichText>(find.descendant(of: find.byType(DashboardView), matching: find.byType(RichText)))
    .map((one) => one.text.toPlainText())
    .join('\n');

Future<void> _openApp(WidgetTester tester, Size window) async {
  tester.view
    ..physicalSize = window
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MocksApp());
  await tester.pumpAndSettle();
}

Future<void> _tapIn(WidgetTester tester, Type place, int index) async {
  final target = find
      .descendant(of: find.byType(place), matching: find.byWidgetPredicate((one) => one is Pressable))
      .at(index);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadMockFonts);

  test('Każda tablica ma inny adres', () {
    final ids = boards.map((board) => board.id).toSet();
    expect(ids, hasLength(boards.length));
  });

  testWidgets('Aplikacja zaczyna od pulpitu Julii z zadaniami i skrótami do obu tablic', (tester) async {
    await _openApp(tester, checkedWindows['komputer']!);

    final text = _textIn(tester);
    expect(_boardsIn(tester).session.person.account, 'julia');
    expect(text, contains('na Ciebie'));
    expect(text, contains('Kancelaria na skróty'));
  });

  for (final MapEntry(key: name, value: window) in checkedWindows.entries) {
    testWidgets('Każda osoba ma pulpit, a wszystko na nim prowadzi na jej tablicę: $name', (tester) async {
      await _openApp(tester, window);
      final opened = _boardsIn(tester);

      for (final board in opened.boards) {
        for (final person in opened.peopleOn(board).toList()) {
          opened
            ..lookAs(board, person)
            ..openDashboard();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: person.id);
          expect(_textIn(tester), isNot(matches(_brokenText)), reason: person.id);

          final count = find
              .descendant(of: find.byType(DashboardView), matching: find.byType(Pressable))
              .evaluate()
              .length;
          expect(count, greaterThan(1), reason: person.id);
          for (var index = 0; index < count; index += 1) {
            await _tapIn(tester, DashboardView, index);
            expect(tester.takeException(), isNull, reason: '${person.id}, $index');
            expect(opened.isAtDashboard, isFalse, reason: '${person.id}, $index');

            opened
              ..restart()
              ..lookAs(board, opened.sessionOf(board).personWith(person.id))
              ..openDashboard();
            await tester.pumpAndSettle();
          }
        }
      }
    });
  }
}
