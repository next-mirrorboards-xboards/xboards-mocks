import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'mock_message.dart';
import 'mock_page.dart';
import 'mock_person.dart';
import 'open_boards.dart';
import 'session_place.dart';
import 'x_path.dart';

/// Przebieg makiety: kto patrzy, co ma otwarte i co wpisuje. Dane tablicy dodaje klasa pochodna.
abstract class MockSession extends ChangeNotifier {
  List<MockPerson> get people;

  /// Wszystkie otwarte tablice. Brak, gdy makietę uruchamia test bez rejestru.
  OpenBoards? boards;

  late String _personId = people.first.id;
  late final Map<String, _PersonView> _views = {for (final person in people) person.id: _PersonView()};
  final Set<String> _news = {};
  final Map<String, bool Function()> _undo = {};

  MockPerson get person => personWith(_personId);
  _PersonView get _view => _views[_personId]!;

  MockPerson personWith(String id) => people.firstWhere((one) => one.id == id);
  Iterable<MockPerson> get presentPeople => people.where((one) => one.isPresent());
  MockPerson? personOf(String? account) =>
      account == null ? null : people.where((one) => one.account == account).firstOrNull;
  bool hasNews(MockPerson person) => _news.contains(person.id);
  int get newsCount => _news.length;

  int get tabIndex => _view.tabIndex;
  MockScreen get rootScreen => person.tabs[tabIndex].screen;

  /// Ekran otwarty nad głównym. Brak znaczy, że widać tylko ekran główny.
  MockScreen? get openScreen => _view.opened.lastOrNull?.screen;
  int get depth => _view.opened.length;
  bool get isAtStart => depth == 0 && tabIndex == 0;

  /// To, co osoba wpisuje albo zaznacza na ekranie. Każdy ekran ma swoje, więc po „Wróć” nic nie ginie.
  Draft get draft => _view.opened.lastOrNull?.draft ?? _view.rootDraft;
  String get draftText => textInDraft('text');
  String textInDraft(String key) => (draft[key] as String? ?? '').trim();

  /// Wykonuje działanie osoby, zaznacza innym, że mają coś nowego, i odświeża ekran.
  void run(VoidCallback action) {
    final actor = person;
    final sessions = boards?.sessions.toList() ?? [this];
    final before = [for (final one in sessions) one._sights()];
    final openedBefore = [..._view.opened];
    final rootDraftBefore = _view.rootDraft;

    action();

    final after = [for (final one in sessions) one._sights()];
    for (final (index, session) in sessions.indexed) {
      final isHere = identical(session, this);
      session._markNews(before[index], after[index], (one) => isHere ? one.id == actor.id : one.isSameAs(actor));
    }

    final hasChangedData = sessions.indexed.any((one) => !mapEquals(before[one.$1], after[one.$1]));
    if (hasChangedData) {
      final view = _views[actor.id]!;
      _finishClosed(openedBefore, view);

      // Zakładka też może być formularzem. Po wysłaniu wraca się do pustego.
      if (!identical(view.rootDraft, rootDraftBefore)) {
        rootDraftBefore.clear();
      }
    }
    notifyListeners();
  }

  /// Formularz zamknięty razem ze zmianą danych jest już załatwiony, więc gest „wstecz” go nie otworzy.
  void _finishClosed(List<OpenedScreen> openedBefore, _PersonView view) {
    for (final opened in openedBefore) {
      if (!view.opened.contains(opened)) {
        opened.isFinished = true;
      }
    }
  }

  void _markNews(Map<String, String> before, Map<String, String> after, bool Function(MockPerson) isActor) {
    for (final one in people) {
      final isWatching = one.id == _personId;
      if (!isActor(one) && !isWatching && before[one.id] != after[one.id]) {
        _news.add(one.id);
      }
    }
  }

  /// Działanie z listy widocznej obok szczegółów: nowy wybór zastępuje to, co było otwarte.
  void runFromList(VoidCallback action) {
    _view.opened.clear();
    run(action);
  }

  Map<String, String> _sights() => {
    for (final one in people)
      if (one.isPresent()) one.id: one.sees(),
  };

  void switchTo(String personId) {
    _personId = personId;
    _news.remove(personId);
  }

  /// Otwiera ekran, na którym nic nie jest jeszcze wpisane.
  void open(MockScreen screen) => _push(screen, {});

  /// Otwiera następny krok tego samego formularza: wcześniejsze odpowiedzi zostają.
  void openNext(MockScreen screen) => _push(screen, draft);

  void _push(MockScreen screen, Draft draft) {
    if (openScreen is MockMessage) {
      _view.opened.removeLast();
    }
    _view.opened.add(OpenedScreen(screen, draft));
  }

  void back() {
    if (_view.opened.isNotEmpty) {
      _view.opened.removeLast();
      return;
    }
    _view.tabIndex = 0;
  }

  void openTab(int index) {
    _view
      ..opened.clear()
      ..rootDraft = {}
      ..tabIndex = index;
  }

  void goHome() => openTab(0);

  /// To, co osoba ma teraz przed sobą.
  SessionPlace get place =>
      SessionPlace(personId: _personId, tabIndex: tabIndex, rootDraft: _view.rootDraft, opened: [..._view.opened]);

  /// Wraca do miejsca z historii przeglądarki. Od pierwszego załatwionego ekranu nie ma już do czego wracać.
  void restorePlace(SessionPlace place) {
    switchTo(place.personId);
    _view
      ..tabIndex = place.tabIndex
      ..rootDraft = place.rootDraft
      ..opened.clear()
      ..opened.addAll(place.opened.takeWhile((one) => one.canReturn));
  }

  /// Wraca do pierwszego ekranu innej osoby, na przykład gdy zmieniło się to, co ona ogląda.
  void resetView(String personId) {
    final view = _PersonView();
    _finishClosed(_views[personId]!.opened, view);
    _views[personId] = view;
    _news.remove(personId);
  }

  /// Komunikat zastępuje otwarte ekrany, więc „Wróć” nie prowadzi do nieaktualnego widoku.
  void showMessage(MockMessage message) {
    openTab(tabIndex);
    open(message);
  }

  /// Otwiera miejsce, do którego prowadzi inna tablica.
  void openPlace(BoardPlace place) {}

  /// Zdanie o tym miejscu dla innej tablicy. Brak znaczy, że takiej rzeczy tu nie ma.
  String? describePlace(String? path) => null;

  /// Polecenia `x` stojące za tym ekranem. Bez ekranu chodzi o pulpit osoby.
  XPath? xPathOf(MockScreen? screen) => null;

  /// Przechodzi na inną tablicę jako ta sama osoba.
  void visit(BoardPlace place) => boards!.visit(place, person);

  /// Czy ktoś właśnie na coś czeka. Wtedy ramka co chwilę woła [passTime].
  bool get isTimeMoving => false;
  void passTime() {}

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
  final List<OpenedScreen> opened = [];
  Draft rootDraft = {};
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
