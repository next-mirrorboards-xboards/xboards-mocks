import '../theme/mock_icon.dart';
import 'dashboard.dart';
import 'mock_page.dart';
import 'mock_team.dart';

/// Osoba, której oczami ogląda się makietę. Wszystkie osoby pracują na tych samych danych.
class MockPerson {
  const MockPerson({
    required this.id,
    required this.name,
    required this.role,
    required this.team,
    required this.tabs,
    required this.hints,
    required this.sees,
    required this.dashboard,
    this.account,
    this.isPresent = _always,
  });

  static bool _always() => true;

  final String id;

  /// Konto osoby. To samo konto na innej tablicy znaczy tę samą osobę, więc może ona między nimi przechodzić.
  final String? account;

  /// Funkcja, bo imię może zależeć od tego, co makieta właśnie pokazuje.
  final String Function() name;
  final String role;
  final MockTeam team;

  /// Główne ekrany. Pierwszy jest początkiem.
  final List<MockTab> tabs;

  /// Co warto wypróbować.
  final List<String> hints;

  /// Opis tego, co ta osoba widzi, a zmieniają inni. Gdy się zmieni, przy imieniu pojawia się „nowe”.
  final String Function() sees;

  /// Pierwszy ekran tej osoby, dobrany do jej pracy.
  final Dashboard Function() dashboard;

  /// Czy ta osoba już jest. Na pustej tablicy nie ma na przykład nikogo, kto sprzedaje mieszkanie.
  final bool Function() isPresent;

  bool isSameAs(MockPerson other) => account != null && account == other.account;
}

class MockTab {
  const MockTab(this.label, this.icon, this.screen);

  final String label;
  final MockIcons icon;
  final MockScreen screen;
}
