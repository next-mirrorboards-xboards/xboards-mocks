import 'package:flutter_test/flutter_test.dart';
import 'package:xboards_mocks_app/mocks_app.dart';
import 'package:xboards_mocks_app/registry.dart';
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
    await tester.tap(find.text(boards.firstWhere((one) => one.id == boardId).name));
    await tester.pumpAndSettle();
    app.session.run(() => app.session.switchTo(personId));
    await tester.pumpAndSettle();
    return app;
  }

  MockSession get session => MockScope.of(tester.element(find.byType(MockScreens)));
  String get boardId => session.boards!.current.id;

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

  testWidgets('Przełącznik tablic ma tylko osoba, która jest na obu', (tester) async {
    final app = await _OpenedApp.open(tester, boardId: 'xestates', personId: 'ania');
    expect(find.text('Kancelaria'), findsNothing);

    app.session.run(() => app.session.switchTo('irena'));
    await tester.pumpAndSettle();
    expect(find.text('Kancelaria'), findsOneWidget);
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
