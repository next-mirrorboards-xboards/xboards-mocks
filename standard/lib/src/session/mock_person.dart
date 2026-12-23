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
  });

  final String id;

  /// Funkcja, bo imię może zależeć od tego, co makieta właśnie pokazuje.
  final String Function() name;
  final String role;

  /// Główne ekrany. Pierwszy jest początkiem.
  final List<MockTab> tabs;

  /// Co warto wypróbować.
  final List<String> hints;

  /// Opis tego, co ta osoba widzi, a zmieniają inni. Gdy się zmieni, przy imieniu pojawia się „nowe”.
  final String Function() sees;
}

class MockTab {
  const MockTab(this.label, this.icon, this.screen);

  final String label;
  final MockIcons icon;
  final MockScreen screen;
}
