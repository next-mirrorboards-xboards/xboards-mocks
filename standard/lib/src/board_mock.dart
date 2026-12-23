import 'session/mock_session.dart';
import 'theme/drawing.dart';

/// Makieta jednej tablicy. Pakiet tablicy udostępnia jedną taką stałą, a rejestr dopisuje ją do listy.
class BoardMock {
  const BoardMock({
    required this.id,
    required this.name,
    required this.description,
    required this.cover,
    required this.start,
  });

  /// Nazwa w adresie, na przykład `xnotariat`.
  final String id;
  final String name;
  final String description;
  final Drawing cover;

  /// Zaczyna makietę od nowa, z przykładowymi danymi.
  final MockSession Function() start;
}
