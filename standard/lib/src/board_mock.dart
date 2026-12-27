import 'session/mock_session.dart';
import 'theme/drawing.dart';
import 'theme/mock_icon.dart';

/// Makieta jednej tablicy. Pakiet tablicy udostępnia jedną taką stałą, a rejestr dopisuje ją do listy.
class BoardMock {
  const BoardMock({
    required this.id,
    required this.name,
    required this.shortName,
    required this.icon,
    required this.description,
    required this.cover,
    required this.start,
    required this.startEmpty,
    this.storyLabel,
  });

  /// Nazwa w adresie, na przykład `xnotariat`.
  final String id;
  final String name;

  /// Jedno słowo i znak na przełączniku, gdy ktoś należy do kilku tablic.
  final String shortName;
  final MockIcons icon;
  final String description;
  final Drawing cover;

  /// Zaczyna makietę od nowa, z przykładowymi danymi.
  final MockSession Function() start;

  /// Zaczyna bez żadnych przykładów. Tak rusza demo, w którym wszystko powstaje na oczach widza.
  final MockSession Function() startEmpty;

  /// Osobna opowieść z własnymi osobami. Nie ma jej na przełączniku innych tablic, a na jej przełączniku nie ma ich.
  /// Napis na przycisku w menu, który ją otwiera. Brak znaczy, że to zwykła tablica.
  final String? storyLabel;

  bool get isSeparate => storyLabel != null;
}
