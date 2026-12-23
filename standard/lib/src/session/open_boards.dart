import 'package:flutter/foundation.dart';

import '../board_mock.dart';
import 'mock_person.dart';
import 'mock_session.dart';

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

/// Wszystkie tablice, otwarte razem. Ich przebiegi trwają obok siebie, więc osoba przechodzi między
/// tablicami, nie tracąc miejsca, a zmianę na jednej tablicy widać na drugiej.
class OpenBoards extends ChangeNotifier {
  OpenBoards(this.boards);

  final List<BoardMock> boards;

  late Map<String, MockSession> _sessions = _startAll();
  late String _currentId = boards.first.id;

  BoardMock get current => boardWith(_currentId);
  MockSession get session => _sessions[_currentId]!;
  Iterable<MockSession> get sessions => _sessions.values;

  BoardMock boardWith(String id) => boards.firstWhere((board) => board.id == id);
  MockSession sessionOf(BoardMock board) => _sessions[board.id]!;

  Map<String, MockSession> _startAll() => {for (final board in boards) board.id: board.start()..boards = this};

  /// Tablice, do których należy ta osoba.
  List<BoardMock> boardsOf(MockPerson person) => [
    for (final board in boards)
      if (sessionOf(board).personOf(person.account) != null) board,
  ];

  bool hasNews(BoardMock board, MockPerson person) {
    final session = sessionOf(board);
    final samePerson = session.personOf(person.account);
    return samePerson != null && session.hasNews(samePerson);
  }

  /// Zdanie o tym, co dzieje się w tym miejscu. Brak znaczy, że tablicy albo rzeczy nie ma.
  String? describe(BoardPlace place) => _sessions[place.boardId]?.describePlace(place.path);

  /// Wejście z rejestru: każdy ogląda tę osobę, którą oglądał ostatnio.
  void show(String boardId) => _currentId = boardId;

  /// Przejście tej samej osoby na inną tablicę.
  void visit(BoardPlace place, MockPerson person) {
    final session = _sessions[place.boardId]!;
    session.switchTo(session.personOf(person.account)!.id);
    if (place.path != null) {
      session.openPlace(place);
    }

    _currentId = place.boardId;
    notifyListeners();
  }

  /// Tablice wiążą wspólne sprawy, dlatego wszystkie zaczynają od nowa. Osoby zostają te same.
  void restart() {
    final personIds = {for (final MapEntry(:key, :value) in _sessions.entries) key: value.person.id};
    _sessions = _startAll();

    for (final MapEntry(:key, :value) in _sessions.entries) {
      value.switchTo(personIds[key]!);
    }
    notifyListeners();
  }
}
