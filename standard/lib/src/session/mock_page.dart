import 'package:flutter/widgets.dart';

import '../theme/drawing.dart';

/// Ekran makiety. Opisuje treść, a układ na telefonie, tablecie i komputerze wybiera ramka.
abstract class MockScreen {
  const MockScreen();

  MockPage build();
}

/// Treść ekranu w chwili rysowania.
class MockPage {
  const MockPage({
    required this.title,
    this.lead,
    this.drawing,
    this.initial,
    this.children = const [],
    this.footer = const [],
    this.detailHint,
    this.isMessage = false,
  });

  final String title;
  final String? lead;

  /// Rysunek w żółtym nagłówku. Mają go tylko ekrany początkowe i komunikaty.
  final Drawing? drawing;

  /// Pierwsza litera imienia, w kółku obok tytułu.
  final String? initial;
  final List<Widget> children;

  /// Przyciski, zawsze widoczne na dole.
  final List<Widget> footer;

  /// Na komputerze lista stoi obok otwartej pozycji. Ten tekst zajmuje jej miejsce, zanim ktoś coś otworzy.
  /// Bez niego ekran główny jest sam, na środku.
  final String? detailHint;

  /// Komunikat po działaniu: cały ekran w kolorze słońca.
  final bool isMessage;
}
