import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xboards_mocks_app/mocks_app.dart';
import 'package:xboards_mocks_standard/checks.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

import 'fake_browser.dart';

final _brokenText = RegExp(r'\bnull\b|\bNaN\b|Instance of|\$\{');

OpenBoards _boardsIn(WidgetTester tester) => MockScope.of(tester.element(find.byType(MocksMenu))).boards!;

Future<FakeBrowser> _openApp(WidgetTester tester) async {
  tester.view
    ..physicalSize = checkedWindows['telefon']!
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final browser = FakeBrowser(tester);
  await tester.pumpWidget(MocksApp(goInHistory: browser.go));
  await tester.pumpAndSettle();
  return browser;
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.ancestor(of: find.textContaining(label), matching: find.byType(Pressable)).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadMockFonts);

  testWidgets('„Wstecz” i „dalej” przechodzą po otwartych ekranach, a adres idzie za nimi', (tester) async {
    final browser = await _openApp(tester);
    await _tap(tester, 'Kancelaria');
    await _tap(tester, 'ul. Dobra');
    final boards = _boardsIn(tester);
    expect(boards.session.depth, 1);

    await browser.swipe(-1);
    expect(boards.session.depth, 0);
    expect(browser.address, '/xnotariat');

    await browser.swipe(-1);
    expect(boards.isAtDashboard, isTrue);
    expect(browser.address, '/');

    await browser.swipe(1);
    await browser.swipe(1);
    expect(boards.isAtDashboard, isFalse);
    expect(boards.session.depth, 1);
  });

  testWidgets('„Wróć” na ekranie cofa historię, zamiast ją wydłużać', (tester) async {
    final browser = await _openApp(tester);
    await _tap(tester, 'Kancelaria');
    await _tap(tester, 'ul. Dobra');
    final length = browser.entries.length;
    final index = browser.index;

    await _tap(tester, 'Wróć');
    expect(browser.index, index - 1);
    expect(browser.entries, hasLength(length));
    expect(_boardsIn(tester).session.depth, 0);
  });

  testWidgets('Po wysłaniu formularza „wstecz” nie otwiera go drugi raz', (tester) async {
    final browser = await _openApp(tester);
    final boards = _boardsIn(tester);
    final agency = boards.boardWith('xestates');
    boards.enter(agency, boards.sessionOf(agency).personWith('julia'), action: () {});
    await tester.pumpAndSettle();
    await _tap(tester, 'Zgłoś sprzedaż do kancelarii');
    await _tap(tester, 'Zgłoś do kancelarii');
    await _tap(tester, 'Wyślij do kancelarii');
    expect(boards.session.openScreen, isA<MockMessage>());

    while (browser.index > 0) {
      final before = browser.index;
      await browser.swipe(-1);
      expect(browser.index, lessThan(before));
      expect(boards.session.draft, isEmpty);
    }
    expect(boards.isAtDashboard, isTrue);
  });

  testWidgets('„Wstecz” zamyka okienko z osobami', (tester) async {
    final browser = await _openApp(tester);
    await _tap(tester, 'Kancelaria');
    await tester.tap(find.byType(IdentityButton));
    await tester.pumpAndSettle();
    expect(find.byType(PeoplePanel), findsOneWidget);

    await browser.swipe(-1);
    expect(find.byType(PeoplePanel), findsNothing);
  });

  testWidgets('Demo zajmuje jeden wpis, a „wstecz” je kończy', (tester) async {
    final browser = await _openApp(tester);
    await tester.tap(find.text('Demo'));
    await tester.pump();
    await tester.pump();
    await _tap(tester, 'Zatrzymaj');
    await _tap(tester, 'Dalej');
    await _tap(tester, 'Dalej');
    expect(browser.index, 1);

    await browser.swipe(-1);
    expect(_boardsIn(tester).demoRun, isNull);
    expect(_boardsIn(tester).isAtDashboard, isTrue);
  });

  testWidgets('Wpis sprzed odświeżenia strony otwiera tablicę z adresu', (tester) async {
    await _openApp(tester);
    await FakeBrowser.enterAddress(tester, '/xnotariat');
    expect(_boardsIn(tester).isAtDashboard, isFalse);
    expect(_boardsIn(tester).current.id, 'xnotariat');
  });

  testWidgets('Po powrocie lista stoi tam, gdzie była', (tester) async {
    final browser = await _openApp(tester);
    tester.view.physicalSize = const Size(390, 480);
    await _tap(tester, 'Kancelaria');
    ScrollPosition position() => tester
        .state<ScrollableState>(
          find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
        )
        .position;
    position().jumpTo(position().maxScrollExtent);
    await tester.pumpAndSettle();
    final offset = position().pixels;
    expect(offset, greaterThan(0));

    _boardsIn(tester).session.run(
      () => _boardsIn(tester).session.open(
        MockMessage(title: 'Próba', lines: const ['Próba'], main: ('Dobrze', _boardsIn(tester).session.goHome)),
      ),
    );
    await tester.pumpAndSettle();
    await browser.swipe(-1);
    expect(position().pixels, offset);
  });

  for (final seed in [1, 2, 3, 4]) {
    testWidgets('Losowe klikanie i gesty niczego nie psują: $seed', (tester) async {
      final browser = await _openApp(tester);
      final random = Random(seed);

      for (var step = 0; step < 400; step += 1) {
        // Dotknięcie zatrzymuje demo, a tu naciskamy przyciski bez dotykania ekranu.
        if (_boardsIn(tester).demoRun?.isPlaying ?? false) {
          _boardsIn(tester).pauseDemo();
          await tester.pump();
        }

        if (random.nextInt(4) == 0) {
          browser.go(random.nextInt(3) == 0 ? 1 : -1);
        } else {
          final buttons = tester
              .stateList<PressableState>(find.byType(Pressable))
              .where((one) => one.widget.onPressed != null)
              .toList();
          buttons[random.nextInt(buttons.length)].press();
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull, reason: 'krok $step');
        final text = tester.widgetList<RichText>(find.byType(RichText)).map((one) => one.text.toPlainText()).join('\n');
        expect(text, isNot(matches(_brokenText)), reason: 'krok $step');
        expect(browser.address, _boardsIn(tester).address, reason: 'krok $step');
      }
    });
  }
}
