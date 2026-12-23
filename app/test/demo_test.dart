import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xboards_mocks_app/mocks_app.dart';
import 'package:xboards_mocks_app/sale_demo.dart';
import 'package:xboards_mocks_standard/checks.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

final _brokenText = RegExp(r'\bnull\b|\bNaN\b|Instance of|\$\{');

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.ancestor(of: find.text(label), matching: find.byType(Pressable)).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _startDemo(WidgetTester tester, Size window) async {
  tester.view
    ..physicalSize = window
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MocksApp());
  final isPhone = FrameLayout.of(window.width) == FrameLayout.phone;
  await _tap(tester, isPhone ? 'Demo' : 'Obejrzyj demo');
}

OpenBoards _boardsIn(WidgetTester tester) => MockScope.of(tester.element(find.byType(MocksMenu))).boards!;

String _textIn(WidgetTester tester) => tester
    .widgetList<RichText>(find.descendant(of: find.byType(MockScreens), matching: find.byType(RichText)))
    .map((one) => one.text.toPlainText())
    .join('\n');

void main() {
  setUpAll(loadMockFonts);

  for (final MapEntry(key: name, value: window) in checkedWindows.entries) {
    testWidgets('Demo prowadzi od pustej tablicy do podpisanego aktu: $name', (tester) async {
      await _startDemo(tester, window);

      for (final step in saleDemo.steps) {
        final boards = _boardsIn(tester);
        expect(tester.takeException(), isNull, reason: step.title);
        expect(find.text(step.title), findsWidgets);
        expect(boards.current.id, step.boardId, reason: step.title);
        expect(boards.session.person.id, step.personId, reason: step.title);
        expect(_textIn(tester), isNot(matches(_brokenText)), reason: step.title);

        final isLast = identical(step, saleDemo.steps.last);
        if (!isLast) {
          await _tap(tester, 'Dalej');
        }
      }
      expect(_textIn(tester), contains('W kancelarii'));

      await _tap(tester, 'Zakończ demo');
      expect(_boardsIn(tester).demoRun, isNull);
      expect(_boardsIn(tester).isAtDashboard, isTrue);
      expect(find.textContaining('na Ciebie'), findsWidgets);
    });
  }

  testWidgets('Na początku dema nie ma przykładów ani osób spoza opowieści', (tester) async {
    await _startDemo(tester, checkedWindows['telefon']!);

    expect(_textIn(tester), contains('Na dziś wszystko zrobione'));
    await _tap(tester, 'Sprzedaż');
    expect(_textIn(tester), isNot(contains('ul.')));

    final boards = _boardsIn(tester);
    final names = [for (final board in boards.boards) ...boards.peopleOn(board).map((one) => one.name())];
    expect(names, ['Julia', 'Strona agencji', 'Irena', 'Kuba', 'Julia']);
  });

  testWidgets('Krok wygląda tak samo po cofnięciu i po klikaniu w ekran', (tester) async {
    await _startDemo(tester, checkedWindows['telefon']!);
    for (var step = 0; step < 4; step += 1) {
      await _tap(tester, 'Dalej');
    }
    final before = _textIn(tester);

    await _tap(tester, 'Do poprawy');
    await _tap(tester, 'Dalej');
    await _tap(tester, 'Wstecz');
    expect(_textIn(tester), before);
  });

  testWidgets('Demo odtwarza się samo i daje się zatrzymać', (tester) async {
    await _startDemo(tester, checkedWindows['telefon']!);
    await _tap(tester, 'Odtwarzaj');
    await tester.pump(DemoPanel.stepTime);
    await tester.pumpAndSettle();
    expect(_boardsIn(tester).demoRun!.index, 1);

    await _tap(tester, 'Zatrzymaj');
    await tester.pump(DemoPanel.stepTime * 2);
    expect(_boardsIn(tester).demoRun!.index, 1);
  });
}
