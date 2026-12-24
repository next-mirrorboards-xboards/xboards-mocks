import 'mock_message.dart';
import 'mock_page.dart';

typedef Draft = Map<String, Object?>;

/// Ekran otwarty nad głównym, razem z tym, co osoba na nim wpisała.
class OpenedScreen {
  OpenedScreen(this.screen, this.draft);

  final MockScreen screen;
  final Draft draft;

  /// Osoba skończyła już to, co się na nim robi, na przykład wysłała formularz.
  bool isFinished = false;

  /// Komunikat mówi o tym, co właśnie się stało, więc po zamknięciu też się do niego nie wraca.
  bool get canReturn => !isFinished && screen is! MockMessage;
}

/// Miejsce na jednej tablicy: kto patrzy, na której zakładce i co ma otwarte.
class SessionPlace {
  const SessionPlace({required this.personId, required this.tabIndex, required this.rootDraft, required this.opened});

  final String personId;
  final int tabIndex;
  final Draft rootDraft;
  final List<OpenedScreen> opened;

  bool isSameAs(SessionPlace other) {
    final hasSameScreens =
        opened.length == other.opened.length && opened.indexed.every((one) => identical(one.$2, other.opened[one.$1]));
    return personId == other.personId && tabIndex == other.tabIndex && hasSameScreens;
  }
}
