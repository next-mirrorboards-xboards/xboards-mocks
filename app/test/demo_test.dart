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
  await _tapQuickly(tester, isPhone ? 'Demo' : 'Obejrzyj demo');
}

/// Naciska, nie czekając na koniec ruchu, bo trwające demo rusza się cały czas.
Future<void> _tapQuickly(WidgetTester tester, String label) async {
  await tester.tap(find.ancestor(of: find.text(label), matching: find.byType(Pressable)).first);
  await tester.pump();
  await tester.pump();
}

Future<void> _startPausedDemo(WidgetTester tester, Size window) async {
  await _startDemo(tester, window);
  await _tapQuickly(tester, 'Zatrzymaj');
  await tester.pumpAndSettle();
}

/// Przepuszcza czas małymi krokami, tak jak kolejne klatki obrazu.
Future<void> _playFor(WidgetTester tester, Duration time) async {
  const frame = Duration(milliseconds: 40);
  for (var passed = Duration.zero; passed < time; passed += frame) {
    await tester.pump(frame);
  }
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
      await _startPausedDemo(tester, window);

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
    await _startPausedDemo(tester, checkedWindows['telefon']!);

    expect(_textIn(tester), contains('Na dziś wszystko zrobione'));
    await _tap(tester, 'Sprzedaż');
    expect(_textIn(tester), isNot(contains('ul.')));

    final boards = _boardsIn(tester);
    final names = [for (final board in boards.boards) ...boards.peopleOn(board).map((one) => one.name())];
    expect(names, ['Julia', 'Strona agencji', 'Irena', 'Kuba', 'Julia']);
  });

  testWidgets('Krok wygląda tak samo po cofnięciu i po klikaniu w ekran', (tester) async {
    await _startPausedDemo(tester, checkedWindows['telefon']!);
    for (var step = 0; step < 4; step += 1) {
      await _tap(tester, 'Dalej');
    }
    final before = _textIn(tester);

    await _tap(tester, 'Do poprawy');
    await _tap(tester, 'Dalej');
    await _tap(tester, 'Wstecz');
    expect(_textIn(tester), before);
  });

  for (final name in ['telefon', 'komputer']) {
    testWidgets('Demo samo przechodzi wszystkie kroki, a palec znajduje każdy przycisk: $name', (tester) async {
      await _startDemo(tester, checkedWindows[name]!);

      for (final (index, step) in saleDemo.steps.indexed) {
        final boards = _boardsIn(tester);
        expect(boards.demoRun!.index, index, reason: step.title);
        expect(boards.session.person.id, step.personId, reason: step.title);

        final longest = DemoStage.timeOf(boards.demoRun!, boards.session) * 1.5;
        for (var passed = Duration.zero; passed < longest; passed += const Duration(milliseconds: 200)) {
          await _playFor(tester, const Duration(milliseconds: 200));
          expect(tester.takeException(), isNull, reason: step.title);
          if (_boardsIn(tester).demoRun!.index != index) {
            break;
          }
        }
      }
      expect(_boardsIn(tester).demoRun!.isLast, isTrue);
      expect(find.text('Puść od nowa'), findsOneWidget);
    });
  }

  testWidgets('Dotknięcie ekranu zatrzymuje demo, a przycisk puszcza je dalej', (tester) async {
    await _startDemo(tester, checkedWindows['telefon']!);
    await _playFor(tester, DemoStage.introTime);
    await tester.tapAt(tester.getCenter(find.byType(MockScreens)));
    await tester.pumpAndSettle();
    expect(_boardsIn(tester).demoRun!.isPlaying, isFalse);

    await _playFor(tester, const Duration(seconds: 12));
    expect(_boardsIn(tester).demoRun!.index, 0);

    await _tapQuickly(tester, 'Odtwarzaj');
    await _playFor(tester, const Duration(seconds: 12));
    expect(_boardsIn(tester).demoRun!.index, greaterThan(0));
  });
}
