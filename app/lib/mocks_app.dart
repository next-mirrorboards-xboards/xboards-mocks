import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

import 'browser_history.dart';
import 'go_in_history.dart' as browser;
import 'registry.dart';
import 'sale_demo.dart';

/// Wszystkie tablice w jednej aplikacji. Zaczyna się od pulpitu osoby, a każda tablica ma własny adres, na przykład `#/xnotariat`.
class MocksApp extends StatefulWidget {
  const MocksApp({this.goInHistory = browser.goInHistory, super.key});

  /// Testy podają tu udawaną przeglądarkę.
  final void Function(int steps) goInHistory;

  @override
  State<MocksApp> createState() => _MocksAppState();
}

class _MocksAppState extends State<MocksApp> {
  final _openBoards = OpenBoards(boards, demo: saleDemo);
  late final _history = BrowserHistory(_openBoards, goInHistory: widget.goInHistory);

  final _scrollPositions = PageStorageBucket();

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
    _history.start();
  }

  @override
  void dispose() {
    _history.dispose();
    _openBoards.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => material.MaterialApp(
    title: 'Makiety tablic',
    debugShowCheckedModeBanner: false,
    builder: (context, _) {
      final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      final palette = isDark ? Palette.dark : Palette.light;

      return MockTheme(
        palette: palette,
        child: material.Material(
          color: palette.background,
          child: PageStorage(
            bucket: _scrollPositions,
            child: Overlay.wrap(child: _frame()),
          ),
        ),
      );
    },
  );

  Widget _frame() => ListenableBuilder(
    listenable: _openBoards,
    builder: (_, _) => MockFrame(session: _openBoards.session, onRestart: _openBoards.restart),
  );
}
