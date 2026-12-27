import 'package:flutter/widgets.dart';

import 'palette.dart';

/// Kolory i pismo dla wszystkiego poniżej. Jasny albo ciemny wygląd wybiera urządzenie.
class MockTheme extends InheritedWidget {
  const MockTheme({required this.palette, required super.child, super.key});

  final Palette palette;

  static Palette paletteOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<MockTheme>()!.palette;

  @override
  bool updateShouldNotify(MockTheme oldWidget) => palette != oldWidget.palette;
}

extension MockThemeContext on BuildContext {
  Palette get palette => MockTheme.paletteOf(this);
  MockType get type => MockType(palette);
}

const _package = 'xboards_mocks_standard';

/// Krój nagłówków. Aplikacja z własnym wyglądem ustawia swój raz, przed pierwszym ekranem.
abstract final class HeadFont {
  static String family = 'Gabarito';

  /// Pakiet, w którym leży krój. Brak znaczy, że w samej aplikacji.
  static String? package = _package;

  /// Jedna grubość dla wszystkich nagłówków. Brak znaczy, że każdy ma swoją.
  static FontWeight? weight;
}

TextStyle headFont(double size, {FontWeight weight = FontWeight.w700, Color? color, double height = 1.12}) => TextStyle(
  package: HeadFont.package,
  fontFamily: HeadFont.family,
  fontSize: size,
  fontWeight: HeadFont.weight ?? weight,
  fontVariations: [FontVariation.weight((HeadFont.weight ?? weight).value.toDouble())],
  height: height,
  color: color,
);

TextStyle bodyFont(double size, {FontWeight weight = FontWeight.w400, Color? color, double height = 1.42}) => TextStyle(
  package: _package,
  fontFamily: 'Figtree',
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation.weight(weight.value.toDouble())],
  fontFeatures: const [FontFeature.tabularFigures()],
  height: height,
  color: color,
);

/// Pismo ekranów: nagłówki krojem Gabarito, reszta krojem Figtree.
class MockType {
  const MockType(this.palette);

  final Palette palette;

  TextStyle get title => headFont(33, color: palette.ink, height: 1.1);
  TextStyle get section => headFont(21, color: palette.ink);
  TextStyle get cardTitle => headFont(22, color: palette.ink);
  TextStyle get bigNumber => headFont(40, color: palette.ink);
  TextStyle get lead => bodyFont(18, color: palette.muted, height: 1.35);
  TextStyle get body => bodyFont(17, color: palette.ink);
  TextStyle get strong => bodyFont(17, weight: FontWeight.w600, color: palette.ink, height: 1.3);
  TextStyle get value => bodyFont(17, weight: FontWeight.w700, color: palette.ink, height: 1.3);
  TextStyle get muted => bodyFont(17, color: palette.muted);
  TextStyle get small => bodyFont(15, color: palette.muted, height: 1.35);
  TextStyle get note => bodyFont(16, color: palette.ink, height: 1.4);
  TextStyle get tag => bodyFont(14, weight: FontWeight.w600, color: palette.ink, height: 1.3);
}
