import 'package:flutter/foundation.dart';

import '../board_mock.dart';
import 'demo.dart';
import 'mock_person.dart';
import 'mock_session.dart';
import 'session_place.dart';

/// Miejsce na tablicy, do którego prowadzi inna tablica. Tablice znają tylko swoje nazwy i oznaczenia,
/// a nie swój kod, więc każda działa także sama.
class BoardPlace {
  const BoardPlace(this.boardId, {this.path, this.details = const {}});

  final String boardId;

  /// Oznaczenie rzeczy na tamtej tablicy, na przykład sprawy. Brak znaczy: tam, gdzie osoba była ostatnio.
  final String? path;

  /// Dane, których tamta tablica jeszcze nie ma, na przykład treść nowego zgłoszenia.
  final Map<String, String> details;
}

/// To, co widać w całej makiecie: pulpit osoby albo miejsce na tablicy. Przeglądarka pamięta takie miejsca w historii.
class VisiblePlace {
  const VisiblePlace({
    required this.session,
    required this.boardId,
    required this.isAtDashboard,
    required this.isInDemo,
    required this.onBoard,
  });

  /// Przebieg, z którego pochodzi miejsce. Po „Od nowa” i po demie jest już inny.
  final MockSession session;
  final String boardId;
  final bool isAtDashboard;
  final bool isInDemo;
  final SessionPlace onBoard;

  bool isSameAs(VisiblePlace other) {
    if (isInDemo != other.isInDemo || isAtDashboard != other.isAtDashboard || boardId != other.boardId) {
      return false;
    }
    if (isAtDashboard) {
      return onBoard.personId == other.onBoard.personId;
    }
    return identical(session, other.session) && onBoard.isSameAs(other.onBoard);
  }
}

/// Wszystkie tablice, otwarte razem. Ich przebiegi trwają obok siebie, więc osoba przechodzi między
/// tablicami, nie tracąc miejsca, a zmianę na jednej tablicy widać na drugiej.
class OpenBoards extends ChangeNotifier {
  OpenBoards(this.boards, {this.demo});

  final List<BoardMock> boards;

  /// Demo, które można odegrać z menu.
  final Demo? demo;

  /// Brak znaczy, że demo teraz nie trwa.
  DemoRun? demoRun;
  bool _isPreparingDemo = false;

  /// Czy widać pulpit osoby, a nie jedną z tablic.
  bool isAtDashboard = false;

  late Map<String, MockSession> _sessions = _startAll();
  late String _currentId = boards.first.id;

  BoardMock get current => boardWith(_currentId);
  MockSession get session => _sessions[_currentId]!;
  Iterable<MockSession> get sessions => _sessions.values;

  /// Tablice na przełączniku. Osobna opowieść stoi na nim sama.
  List<BoardMock> get switchBoards =>
      current.isSeparate ? [current] : boards.where((board) => !board.isSeparate).toList();

  BoardMock boardWith(String id) => boards.firstWhere((board) => board.id == id);
  MockSession sessionOf(BoardMock board) => _sessions[board.id]!;

  Map<String, MockSession> _startAll({bool isEmpty = false}) => {
    for (final board in boards)
      board.id: (isEmpty ? board.startEmpty() : board.start())
        ..boards = this
        ..addListener(notifyListeners),
  };

  /// Osoby, których oczami można teraz oglądać tablicę.
  List<MockPerson> peopleOn(BoardMock board) => [
    for (final person in sessionOf(board).presentPeople)
      if (demoRun?.isInStory(board.id, person.id) ?? true) person,
  ];
  MockPerson? _personOn(BoardMock board, String? account) =>
      account == null ? null : peopleOn(board).where((one) => one.account == account).firstOrNull;

  /// Tablice, do których należy ta osoba.
  List<BoardMock> boardsOf(MockPerson person) => [
    for (final board in boards)
      if (_personOn(board, person.account) != null) board,
  ];

  bool hasNews(BoardMock board, MockPerson person) {
    final session = sessionOf(board);
    final samePerson = session.personOf(person.account);
    return samePerson != null && session.hasNews(samePerson);
  }

  /// Zdanie o tym, co dzieje się w tym miejscu. Brak znaczy, że tablicy albo rzeczy nie ma.
  String? describe(BoardPlace place) => _sessions[place.boardId]?.describePlace(place.path);

  /// Adres strony: pulpit jest na początku, a każda tablica pod swoją nazwą.
  String get address => isAtDashboard ? '/' : '/$_currentId';

  /// Wejście pod adres. Nieznany adres i tablica, do której osoba nie należy, prowadzą na pulpit.
  void showAddress(String address) {
    final person = session.person;
    final board = boards.where((one) => '/${one.id}' == address && canOpen(one, person)).firstOrNull;

    isAtDashboard = board == null;
    if (board != null && board != current) {
      sessionOf(board).switchTo(_personOn(board, person.account)!.id);
      _currentId = board.id;
    }
  }

  VisiblePlace get place => VisiblePlace(
    session: session,
    boardId: _currentId,
    isAtDashboard: isAtDashboard,
    isInDemo: demoRun != null,
    onBoard: session.place,
  );

  /// Ile razy osoba wróciła przez historię przeglądarki.
  int returnCount = 0;

  /// Wraca do miejsca z historii przeglądarki. W trakcie dema kończy demo, bo demo samo wybiera miejsca.
  void restorePlace(VisiblePlace place) {
    returnCount += 1;
    if (demoRun != null) {
      endDemo();
      return;
    }

    final session = _sessions[place.boardId]!;
    final isFromThisRun = identical(session, place.session);
    if (isFromThisRun) {
      session.restorePlace(place.onBoard);
    } else {
      session.switchTo(place.onBoard.personId);
    }

    isAtDashboard = place.isAtDashboard || !isFromThisRun;
    _currentId = place.boardId;
    notifyListeners();
  }

  void openDashboard() {
    isAtDashboard = true;
    notifyListeners();
  }

  /// Przechodzi z pulpitu na tablicę i od razu robi to, co wybrała osoba.
  void enter(BoardMock board, MockPerson person, {required VoidCallback action}) {
    final session = sessionOf(board)
      ..switchTo(person.id)
      ..goHome();
    isAtDashboard = false;
    _currentId = board.id;

    session.run(action);
    notifyListeners();
  }

  /// Przejście tej samej osoby na inną tablicę.
  void visit(BoardPlace place, MockPerson person) {
    final session = _sessions[place.boardId]!;
    session.switchTo(session.personOf(person.account)!.id);
    if (place.path != null) {
      session.openPlace(place);
    }

    isAtDashboard = false;
    _currentId = place.boardId;
    notifyListeners();
  }

  /// Osoba wchodzi tylko na tablice, do których należy. Na otwartej tablicy już jest.
  bool canOpen(BoardMock board, MockPerson person) => board == current || _personOn(board, person.account) != null;

  /// Ta sama osoba przechodzi na inną ze swoich tablic albo wraca na otwartą z pulpitu.
  void openBoard(BoardMock board, {required MockPerson from}) {
    assert(canOpen(board, from), '${from.id} nie należy do tablicy ${board.id}');
    isAtDashboard = false;
    lookAs(board, board == current ? from : _personOn(board, from.account)!);
  }

  /// Ogląda makietę oczami wybranej osoby: jej pulpit, gdy jest otwarty, albo jej tablicę.
  void lookAs(BoardMock board, MockPerson person) {
    sessionOf(board).switchTo(person.id);
    _currentId = board.id;
    notifyListeners();
  }

  BoardMock? get story => boards.where((board) => board.isSeparate).firstOrNull;

  /// Otwiera osobną opowieść od razu na ekranie jej pierwszej osoby.
  void openStory(BoardMock board) {
    isAtDashboard = false;
    lookAs(board, peopleOn(board).first);
  }

  /// Wraca z osobnej opowieści na pulpit osoby, której oczami patrzyło się na zwykłe tablice.
  void leaveStory() {
    final board = boards.firstWhere((one) => !one.isSeparate);
    isAtDashboard = true;
    lookAs(board, sessionOf(board).person);
  }

  bool isOnManyBoards(MockPerson person) => boardsOf(person).length > 1;

  /// Pokazuje krok dema. Wszystko dzieje się od pustych tablic, więc krok wygląda zawsze tak samo,
  /// nawet gdy ktoś po drodze klikał w ekrany albo się cofnął.
  void showDemoStep(int index, {required bool isPlaying}) {
    final steps = demo!.steps;
    _sessions = _startAll(isEmpty: true);

    _isPreparingDemo = true;
    for (final step in steps.take(index)) {
      final session = _enter(step);
      if (step.finish case final finish?) {
        session.run(() => finish(session));
      }
    }
    _enter(steps[index]);
    isAtDashboard = false;
    _isPreparingDemo = false;

    demoRun = DemoRun(demo!, index: index, isPlaying: isPlaying);
    notifyListeners();
  }

  MockSession _enter(DemoStep step) {
    final session = _sessions[step.boardId]!..switchTo(step.personId);
    _currentId = step.boardId;
    step.show(session);
    return session;
  }

  /// Zatrzymuje demo na tym, co właśnie widać.
  void pauseDemo() {
    demoRun!.isPlaying = false;
    notifyListeners();
  }

  /// Rusza dalej od początku kroku, bo ktoś mógł w międzyczasie coś kliknąć.
  void playDemo() => showDemoStep(demoRun!.index, isPlaying: true);

  /// Kończy demo i wraca na pulpit, do zwykłej makiety z przykładami.
  void endDemo() {
    isAtDashboard = true;
    restart();
  }

  /// W trakcie przygotowania kroku tablice zmieniają się kilka razy, a pokazać trzeba tylko ostatnią.
  @override
  void notifyListeners() {
    if (!_isPreparingDemo) {
      super.notifyListeners();
    }
  }

  /// Tablice wiążą wspólne sprawy, dlatego wszystkie zaczynają od nowa. Osoby zostają te same.
  void restart() {
    final personIds = {for (final MapEntry(:key, :value) in _sessions.entries) key: value.person.id};
    demoRun = null;
    _sessions = _startAll();

    for (final MapEntry(:key, :value) in _sessions.entries) {
      value.switchTo(personIds[key]!);
    }
    notifyListeners();
  }
}
