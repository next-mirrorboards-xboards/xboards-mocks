import '../board_mock.dart';
import 'mock_person.dart';
import 'open_boards.dart';

/// Osoba razem z tablicą, na której się ją ogląda.
typedef PersonSeat = ({BoardMock board, MockPerson person});

/// Osoby ze wszystkich tablic, ułożone w zespoły.
extension PeopleTeams on OpenBoards {
  /// Każda osoba jest tu raz, nawet gdy należy do kilku tablic.
  List<({String name, List<PersonSeat> seats})> get teams {
    final seatsByTeam = <String, List<PersonSeat>>{};

    for (final board in boards) {
      for (final person in peopleOn(board)) {
        final seats = seatsByTeam.putIfAbsent(person.team.name, () => []);
        if (!seats.any((seat) => seat.person.isSameAs(person))) {
          seats.add(_seatNearest(board, person));
        }
      }
    }
    return [for (final MapEntry(:key, :value) in seatsByTeam.entries) (name: key, seats: value)];
  }

  /// Osoba z kilku tablic zostaje na tej, która jest otwarta, o ile tam należy.
  PersonSeat _seatNearest(BoardMock board, MockPerson person) {
    final onCurrent = sessionOf(current).personOf(person.account);
    final belongsToCurrent = onCurrent != null && peopleOn(current).contains(onCurrent);
    return belongsToCurrent ? (board: current, person: onCurrent) : (board: board, person: person);
  }

  bool hasNewsFor(PersonSeat seat) => isOnManyBoards(seat.person)
      ? boardsOf(seat.person).any((board) => hasNews(board, seat.person))
      : sessionOf(seat.board).hasNews(seat.person);
}
