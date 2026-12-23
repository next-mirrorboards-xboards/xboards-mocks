/// Sprawdzenia, które przechodzi każda makieta. Tylko do testów.
library;

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

import 'xboards_mocks_standard.dart';

/// Okna, w których każdy ekran musi się zmieścić.
const checkedWindows = {
  'mały telefon': Size(320, 640),
  'telefon': Size(390, 844),
  'tablet': Size(820, 1180),
  'mały komputer': Size(1100, 760),
  'komputer': Size(1440, 900),
};

/// Słowa, które zdradzają błąd w tekście.
final _brokenText = RegExp(r'\bnull\b|\bNaN\b|Instance of|\$\{');

/// Bez prawdziwych liter testy mierzyłyby zastępczy krój, w którym każda litera jest kwadratem.
Future<void> loadMockFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final family in const ['Figtree', 'Gabarito']) {
    final loader = FontLoader('packages/xboards_mocks_standard/$family')
      ..addFont(rootBundle.load('packages/xboards_mocks_standard/fonts/$family.ttf'));
    await loader.load();
  }
}

/// Makieta otwarta w teście.
class OpenedMock<S extends MockSession> {
  OpenedMock._(this.tester, this.session);

  final WidgetTester tester;
  final S session;

  static Future<OpenedMock<S>> open<S extends MockSession>(
    WidgetTester tester,
    BoardMock board, {
    Size window = const Size(390, 844),
    double textScale = 1,
    bool isDark = false,
  }) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final session = OpenBoards([board]).session as S;
    final palette = isDark ? Palette.dark : Palette.light;
    await tester.pumpWidget(
      material.MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: MockTheme(
            palette: palette,
            child: material.Material(color: palette.background, child: child),
          ),
        ),
        home: MockFrame(session: session, onClose: () {}, onRestart: () {}),
      ),
    );
    return OpenedMock._(tester, session);
  }

  /// Cały tekst na ekranach, bez paska osób.
  String get text => tester
      .widgetList<RichText>(find.descendant(of: find.byType(MockScreens), matching: find.byType(RichText)))
      .map((one) => one.text.toPlainText())
      .join('\n');

  Future<void> run(VoidCallback action) async {
    session.run(action);
    await tester.pump();
  }

  Future<void> switchTo(String personId) => run(() => session.switchTo(personId));

  /// Naciska przycisk albo wiersz z tym napisem, tak jak palcem.
  Future<void> tap(String label) async {
    final target = find.ancestor(of: find.textContaining(label), matching: find.byType(Pressable));
    expect(target, findsWidgets, reason: 'nie ma przycisku „$label” na ekranie:\n$text');
    await tapOn(target.first);
  }

  Future<void> tapOn(Finder target) async {
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await tester.pump(const Duration(milliseconds: 200));
  }

  void expectText(String expected) => expect(text.replaceAll('\u00a0', ' '), contains(expected));

  /// Klika losowo i po każdym kliknięciu sprawdza, czy ekran się zmieścił, nie ma zepsutego tekstu
  /// i nie zdradza osobie tego, czego nie powinna widzieć.
  Future<Set<String>> clickAround({
    required int seed,
    required int clicks,
    required Map<String, RegExp> hiddenFrom,
    required void Function() checkRules,
  }) async {
    final random = Random(seed);
    final seenScreens = <String>{};
    final path = <String>[];

    for (var click = 0; click < clicks; click += 1) {
      final pressable = _choose(random);
      path.add(_labelOf(pressable));
      final lastSteps = path.skip(max(0, path.length - 6)).join(' > ');

      await tester.tapPressable(pressable);

      final screen = session.openScreen ?? session.rootScreen;
      seenScreens.add('${screen.runtimeType}');
      expect(tester.takeException(), isNull, reason: 'po: $lastSteps');

      final shown = text;
      final personId = session.person.id;
      expect(shown, isNot(matches(_brokenText)), reason: 'zepsuty tekst po: $lastSteps');
      if (hiddenFrom[personId] case final hidden?) {
        expect(shown, isNot(matches(hidden)), reason: '$personId widzi za dużo po: $lastSteps');
      }
      checkRules();
    }
    return seenScreens;
  }

  /// Przeważnie wybiera to, co prowadzi dalej: przyciski na dole, przykłady i zadania.
  Element _choose(Random random) {
    final all = find.byWidgetPredicate((widget) => widget is Pressable && widget.onPressed != null).evaluate().toList();
    final forward = all.where((one) {
      final button = one.findAncestorWidgetOfExactType<MockButton>();
      final isMain = button?.kind == ButtonKind.main;
      final isExample = one.findAncestorWidgetOfExactType<ExampleChoices>() != null;
      final isTask = one.findAncestorWidgetOfExactType<TaskCard>() != null;
      return isMain || isExample || isTask;
    }).toList();

    final chosen = forward.isNotEmpty && random.nextInt(4) > 0 ? forward : all;
    return chosen[random.nextInt(chosen.length)];
  }

  String _labelOf(Element pressable) {
    final texts = find.descendant(of: find.byElementPredicate((one) => one == pressable), matching: find.byType(Text));
    return texts.evaluate().map((one) => (one.widget as Text).data ?? '').firstOrNull ?? '?';
  }
}

extension on WidgetTester {
  /// Naciska bez przewijania, więc losowe klikanie jest szybkie.
  Future<void> tapPressable(Element element) async {
    final gesture =
        find
                .descendant(
                  of: find.byElementPredicate((one) => one == element),
                  matching: find.byType(GestureDetector),
                )
                .evaluate()
                .first
                .widget
            as GestureDetector;
    gesture.onTap!();
    await pump();
  }
}
