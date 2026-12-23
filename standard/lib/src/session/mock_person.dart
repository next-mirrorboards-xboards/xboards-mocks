import '../theme/mock_icon.dart';
import 'mock_page.dart';

/// Osoba, której oczami ogląda się makietę. Wszystkie osoby pracują na tych samych danych.
class MockPerson {
  const MockPerson({
    required this.id,
    required this.name,
    required this.role,
    required this.tabs,
    required this.hints,
    required this.sees,
    this.account,
  });

  final String id;

  /// Konto osoby. To samo konto na innej tablicy znaczy tę samą osobę, więc może ona między nimi przechodzić.
  final String? account;

  /// Funkcja, bo imię może zależeć od tego, co makieta właśnie pokazuje.
  final String Function() name;
  final String role;

  /// Główne ekrany. Pierwszy jest początkiem.
  final List<MockTab> tabs;

  /// Co warto wypróbować.
  final List<String> hints;

  /// Opis tego, co ta osoba widzi, a zmieniają inni. Gdy się zmieni, przy imieniu pojawia się „nowe”.
  final String Function() sees;

  bool isSameAs(MockPerson other) => account != null && account == other.account;
}

class MockTab {
  const MockTab(this.label, this.icon, this.screen);

  final String label;
  final MockIcons icon;
  final MockScreen screen;
}
