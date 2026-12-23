import 'package:flutter/widgets.dart';

import 'mock_message.dart';
import 'mock_page.dart';
import 'mock_person.dart';

/// Przebieg makiety: kto patrzy, co ma otwarte i co wpisuje. Dane tablicy dodaje klasa pochodna.
abstract class MockSession extends ChangeNotifier {
  List<MockPerson> get people;

  late String _personId = people.first.id;
  late final Map<String, _PersonView> _views = {for (final person in people) person.id: _PersonView()};
  final Set<String> _news = {};
  final Map<String, bool Function()> _undo = {};

  MockPerson get person => personWith(_personId);
  _PersonView get _view => _views[_personId]!;

  MockPerson personWith(String id) => people.firstWhere((one) => one.id == id);
  bool hasNews(MockPerson person) => _news.contains(person.id);
  int get newsCount => _news.length;

  int get tabIndex => _view.tabIndex;
  MockScreen get rootScreen => person.tabs[tabIndex].screen;

  /// Ekran otwarty nad głównym. Brak znaczy, że widać tylko ekran główny.
  MockScreen? get openScreen => _view.opened.lastOrNull;
  int get depth => _view.opened.length;
  bool get isAtStart => depth == 0 && tabIndex == 0;

  /// To, co osoba wpisuje albo zaznacza na ekranie. Znika po przejściu dalej.
  Map<String, Object?> get draft => _view.draft;
  String get draftText => textInDraft('text');
  String textInDraft(String key) => (draft[key] as String? ?? '').trim();

  /// Wykonuje działanie osoby, zaznacza innym, że mają coś nowego, i odświeża ekran.
  void run(VoidCallback action) {
    final before = _sights();
    action();
    final after = _sights();

    for (final one in people) {
      if (one.id != _personId && before[one.id] != after[one.id]) {
        _news.add(one.id);
      }
    }
    notifyListeners();
  }

  /// Działanie z listy widocznej obok szczegółów: nowy wybór zastępuje to, co było otwarte.
  void runFromList(VoidCallback action) {
    _view.opened.clear();
    run(action);
  }

  Map<String, String> _sights() => {for (final one in people) one.id: one.sees()};

  void switchTo(String personId) {
    _personId = personId;
    _news.remove(personId);
  }

  void open(MockScreen screen) {
    draft.clear();
    if (openScreen is MockMessage) {
      _view.opened.removeLast();
    }
    _view.opened.add(screen);
  }

  void back() {
    draft.clear();
    if (_view.opened.isNotEmpty) {
      _view.opened.removeLast();
      return;
    }
    _view.tabIndex = 0;
  }

  void openTab(int index) {
    draft.clear();
    _view.opened.clear();
    _view.tabIndex = index;
  }

  void goHome() => openTab(0);

  /// Wraca do pierwszego ekranu innej osoby, na przykład gdy zmieniło się to, co ona ogląda.
  void resetView(String personId) {
    _views[personId] = _PersonView();
    _news.remove(personId);
  }

  /// Komunikat zastępuje otwarte ekrany, więc „Wróć” nie prowadzi do nieaktualnego widoku.
  void showMessage(MockMessage message) {
    draft.clear();
    _view.opened
      ..clear()
      ..add(message);
  }

  /// Zapamiętuje, jak cofnąć ostatnie działanie osoby. Funkcja zwraca `false`, gdy ktoś zdążył coś zmienić.
  void rememberUndo(bool Function() restore) => _undo[_personId] = restore;
  void forgetUndo() => _undo.remove(_personId);

  void undo() {
    final isUndone = _undo.remove(_personId)?.call() ?? false;
    if (isUndone) {
      goHome();
      return;
    }

    showMessage(
      MockMessage(
        title: 'Tego nie da się już cofnąć',
        isCalm: true,
        lines: const ['Ktoś zdążył coś zmienić w tej sprawie.'],
        main: ('Wróć na początek', goHome),
      ),
    );
  }
}

class _PersonView {
  int tabIndex = 0;
  final List<MockScreen> opened = [];
  final Map<String, Object?> draft = {};
}

/// Udostępnia przebieg makiety przyciskom i polom na ekranie.
class MockScope extends InheritedNotifier<MockSession> {
  const MockScope({required MockSession session, required super.child, super.key}) : super(notifier: session);

  static MockSession of(BuildContext context) => maybeOf(context)!;
  static MockSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MockScope>()?.notifier;
}

/// Oznacza listę, która stoi obok otwartej pozycji.
class ListPane extends InheritedWidget {
  const ListPane({required super.child, super.key});

  static bool contains(BuildContext context) => context.getInheritedWidgetOfExactType<ListPane>() != null;

  @override
  bool updateShouldNotify(ListPane oldWidget) => false;
}
