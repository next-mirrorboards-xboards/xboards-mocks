import 'package:flutter/widgets.dart';

import 'components/buttons.dart';
import 'frame.dart';
import 'session/mock_person.dart';
import 'session/mock_session.dart';
import 'theme/mock_icon.dart';
import 'theme/mock_theme.dart';
import 'theme/palette.dart';

/// Ciemny pasek na górze: kto patrzy, kto ma coś nowego i co warto wypróbować.
/// Należy do makiety, a nie do aplikacji.
class PersonBar extends StatefulWidget {
  const PersonBar({required this.layout, required this.onClose, required this.onRestart, super.key});

  final FrameLayout layout;
  final VoidCallback onClose;
  final VoidCallback onRestart;

  @override
  State<PersonBar> createState() => _PersonBarState();
}

class _PersonBarState extends State<PersonBar> {
  bool _isOpen = false;

  void _toggle() => setState(() => _isOpen = !_isOpen);

  void _switchTo(MockPerson person) {
    MockScope.of(context).switchTo(person.id);
    setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final isWide = widget.layout == FrameLayout.desktop;

    return Container(
      color: context.palette.bar,
      padding: EdgeInsets.fromLTRB(6, 4 + MediaQuery.paddingOf(context).top, 6, 4),
      child: DefaultTextStyle(
        style: bodyFont(17, weight: FontWeight.w700, color: Palette.barInk, height: 1.2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Semantics(
                  label: 'Wszystkie makiety',
                  child: Pressable(
                    onPressed: widget.onClose,
                    radius: 12,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: MockIcon(MockIcons.back, color: Palette.barInk),
                    ),
                  ),
                ),
                if (isWide) ...[
                  Expanded(
                    child: Wrap(
                      children: [
                        for (final person in session.people) _PersonChip(person, onPressed: () => _switchTo(person)),
                      ],
                    ),
                  ),
                  _BarButton(_isOpen ? 'Zamknij' : 'Co wypróbować', _toggle),
                ] else
                  Expanded(child: _current(session)),
              ],
            ),
            if (_isOpen) _menu(session, isWide: isWide),
          ],
        ),
      ),
    );
  }

  Widget _current(MockSession session) => Semantics(
    expanded: _isOpen,
    child: Pressable(
      onPressed: _toggle,
      radius: 12,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Oglądasz jako:', style: bodyFont(14, color: Palette.barInk, height: 1.25)),
                  Text('${session.person.name()}, ${session.person.role}'),
                ],
              ),
            ),
            if (session.newsCount > 0 && !_isOpen) _NewsMark('nowe: ${session.newsCount}'),
            const MockIcon(MockIcons.down, color: Palette.barInk),
          ],
        ),
      ),
    ),
  );

  Widget _menu(MockSession session, {required bool isWide}) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
    child: SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          if (!isWide)
            for (final person in session.people) _PersonChip(person, onPressed: () => _switchTo(person)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
            child: Text('Co wypróbować', style: headFont(20, color: Palette.barInk)),
          ),
          for (final hint in session.person.hints)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              child: Text('• $hint', style: bodyFont(16, color: Palette.barInk)),
            ),
          Align(alignment: Alignment.centerLeft, child: _BarButton('Zacznij od nowa', widget.onRestart)),
        ],
      ),
    ),
  );
}

class _PersonChip extends StatelessWidget {
  const _PersonChip(this.person, {required this.onPressed});

  final MockPerson person;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final isCurrent = person.id == session.person.id;
    final ink = isCurrent ? Palette.paperInk : Palette.barInk;

    return Pressable(
      onPressed: onPressed,
      isSelected: isCurrent,
      radius: 12,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(color: isCurrent ? Palette.barInk : null, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: person.name(),
                  children: [
                    TextSpan(
                      text: '  ${person.role}',
                      style: bodyFont(15, weight: FontWeight.w500),
                    ),
                  ],
                ),
                style: TextStyle(color: ink),
              ),
            ),
            if (session.hasNews(person)) const _NewsMark('nowe'),
          ],
        ),
      ),
    );
  }
}

/// Ta osoba ma u siebie zmianę, którą zrobił ktoś inny.
class _NewsMark extends StatelessWidget {
  const _NewsMark(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(color: Palette.barMark, borderRadius: BorderRadius.circular(9)),
    child: Text(
      text,
      style: bodyFont(14, weight: FontWeight.w700, color: Palette.paperInk, height: 1.3),
    ),
  );
}

class _BarButton extends StatelessWidget {
  const _BarButton(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    radius: 12,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Text(
        label,
        style: const TextStyle(decoration: TextDecoration.underline, decorationColor: Palette.barInk),
      ),
    ),
  );
}
