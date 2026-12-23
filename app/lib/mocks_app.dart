import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

import 'boards_route.dart';
import 'registry.dart';
import 'sale_demo.dart';

/// Wszystkie tablice w jednej aplikacji. Zaczyna się od pulpitu osoby, a każda tablica ma własny adres, na przykład `#/xnotariat`.
class MocksApp extends StatefulWidget {
  const MocksApp({super.key});

  @override
  State<MocksApp> createState() => _MocksAppState();
}

class _MocksAppState extends State<MocksApp> {
  final _openBoards = OpenBoards(boards, demo: saleDemo);

  /// Pośredniczka pracuje na obu tablicach, więc jej pulpit pokazuje najwięcej.
  static const _firstAccount = 'julia';

  @override
  void initState() {
    super.initState();
    for (final session in _openBoards.sessions) {
      if (session.personOf(_firstAccount) case final person?) {
        session.switchTo(person.id);
      }
    }
  }

  @override
  void dispose() {
    _openBoards.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => material.MaterialApp(
    title: 'Makiety tablic',
    debugShowCheckedModeBanner: false,
    builder: (context, child) {
      final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      final palette = isDark ? Palette.dark : Palette.light;

      return MockTheme(
        palette: palette,
        child: material.Material(color: palette.background, child: child),
      );
    },
    onGenerateInitialRoutes: (address) => [_routeTo(RouteSettings(name: address))],
    onGenerateRoute: _routeTo,
  );

  Route<void> _routeTo(RouteSettings settings) => PageRouteBuilder(
    settings: settings,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (_, _, _) => BoardsRoute(_openBoards, settings.name ?? '/'),
  );
}
