import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xboards_mocks_app/mocks_app.dart';
import 'package:xboards_mocks_standard/checks.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

/// Aplikacja z rejestrem, w której patrzy się oczami jednej osoby.
class _OpenedApp {
  _OpenedApp(this.tester);

  final WidgetTester tester;

  static Future<_OpenedApp> open(WidgetTester tester, {required String boardId, required String personId}) async {
    tester.view
      ..physicalSize = checkedWindows['telefon']!
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MocksApp());

    final app = _OpenedApp(tester);
    final boards = app.session.boards!;
    final board = boards.boardWith(boardId);
    boards.enter(board, boards.sessionOf(board).personWith(personId), action: () {});
    await tester.pumpAndSettle();
    return app;
  }

  MockSession get session => MockScope.of(tester.element(find.byType(MocksMenu)));
  String get boardId => session.boards!.current.id;

  Future<void> openPeople() async {
    await tester.tap(find.byType(IdentityButton));
    await tester.pumpAndSettle();
  }

  Future<void> tap(String label) async {
    final target = find.ancestor(of: find.textContaining(label), matching: find.byType(Pressable)).first;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }
}

void main() {
  setUpAll(loadMockFonts);

  testWidgets('Julia zgłasza sprzedaż do kancelarii, a potem widzi jej etap w agencji', (tester) async {
    final app = await _OpenedApp.open(tester, boardId: 'xestates', personId: 'julia');

    await app.tap('Zgłoś sprzedaż do kancelarii');
    await app.tap('Zgłoś do kancelarii');
    expect(app.boardId, 'xnotariat');
    expect(app.session.person.account, 'julia');
    expect(app.session.textInDraft('buyer'), 'Alicja Maj');

    await app.tap('Wyślij do kancelarii');
    await app.tap('Agencja');
    expect(app.boardId, 'xestates');
    expect(find.textContaining('Kancelaria sprawdza zgłoszenie'), findsWidgets);
  });

  testWidgets('Ze sprawy w kancelarii wraca się do tego samego mieszkania w agencji', (tester) async {
    final app = await _OpenedApp.open(tester, boardId: 'xnotariat', personId: 'julia');

    await app.tap('ul. Dobra');
    await app.tap('Mieszkanie na sprzedaż');
    expect(app.boardId, 'xestates');
    expect(find.textContaining('ul. Dobra 5'), findsWidgets);
  });

  testWidgets('Wspólne menu: druga tablica i osoby z obu tablic', (tester) async {
    final app = await _OpenedApp.open(tester, boardId: 'xestates', personId: 'ania');

    await app.openPeople();
    await app.tap('Tomek');
    expect(app.boardId, 'xestates');
    expect(app.session.person.id, 'tomek');

    await app.openPeople();
    await app.tap('Irena');
    expect(app.boardId, 'xestates');
    await app.tap('Kancelaria');
    expect(app.session.person.id, 'irena');
  });

  testWidgets('Osoba nie wchodzi na tablicę, do której nie należy: ani z menu, ani przez adres', (tester) async {
    final app = await _OpenedApp.open(tester, boardId: 'xestates', personId: 'ania');

    await app.tap('Kancelaria');
    expect(app.boardId, 'xestates');
    expect(app.session.person.id, 'ania');

    tester.state<NavigatorState>(find.byType(Navigator)).pushReplacementNamed('/xnotariat').ignore();
    await tester.pumpAndSettle();
    expect(app.session.person.id, 'ania');
    expect(app.session.boards!.isAtDashboard, isTrue);

    await app.tap('Agencja');
    expect(app.boardId, 'xestates');
    expect(app.session.person.id, 'ania');
  });

  testWidgets('Wybór osoby: każda jest raz, a dotknięcie obok zamyka okienko', (tester) async {
    final app = await _OpenedApp.open(tester, boardId: 'xestates', personId: 'julia');
    final panel = find.byType(PeoplePanel);

    await app.openPeople();
    expect(find.descendant(of: panel, matching: find.text('Julia')), findsOneWidget);
    expect(find.descendant(of: panel, matching: find.text('Irena')), findsOneWidget);

    await app.tap('Co wypróbować');
    expect(find.descendant(of: panel, matching: find.text('Irena')), findsNothing);
    await app.tap('Wróć do osób');

    await tester.tapAt(tester.getBottomRight(find.byType(MocksApp)) - const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(app.session.person.id, 'julia');
  });

  testWidgets('„Od nowa” zaczyna obie tablice, a osoba zostaje', (tester) async {
    final app = await _OpenedApp.open(tester, boardId: 'xnotariat', personId: 'julia');
    await app.tap('ul. Dobra');
    await app.tap('Mieszkanie na sprzedaż');

    app.session.boards!.restart();
    await tester.pumpAndSettle();
    expect(app.boardId, 'xestates');
    expect(app.session.person.id, 'julia');
    expect(app.session.isAtStart, isTrue);
  });
}
