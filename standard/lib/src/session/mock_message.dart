import 'package:flutter/widgets.dart';

import '../components/buttons.dart';
import '../theme/drawing.dart';
import 'mock_page.dart';

/// Przycisk w komunikacie: napis i działanie.
typedef MessageAction = (String label, VoidCallback run);

/// Komunikat po działaniu: co się stało i co dalej.
class MockMessage extends MockScreen {
  const MockMessage({required this.title, required this.lines, required this.main, this.other, this.isCalm = false});

  final String title;
  final List<String> lines;
  final MessageAction main;
  final MessageAction? other;

  /// Wiadomość, która nie jest dobra: rysunek bez pieczęci.
  final bool isCalm;

  @override
  MockPage build() {
    final (mainLabel, runMain) = main;
    final other = this.other;

    return MockPage(
      title: title,
      drawing: messageScene(isGood: !isCalm),
      isMessage: true,
      children: [for (final line in lines) MessageLine(line)],
      footer: [
        MockButton(mainLabel, runMain),
        if (other != null) MockButton(other.$1, other.$2, kind: ButtonKind.plain),
      ],
    );
  }
}
