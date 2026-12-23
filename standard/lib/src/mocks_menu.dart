import 'package:flutter/widgets.dart';

import 'board_mock.dart';
import 'components/buttons.dart';
import 'frame.dart';
import 'menu_parts.dart';
import 'session/mock_person.dart';
import 'session/mock_session.dart';
import 'session/open_boards.dart';
import 'theme/mock_icon.dart';
import 'theme/mock_theme.dart';
import 'theme/palette.dart';

/// Osoba razem z tablicą, na której się ją ogląda.
typedef _Seat = ({BoardMock board, MockPerson person});

/// Jedno ciemne menu nad wszystkimi tablicami: kto patrzy, na którą tablicę, i demo.
/// Należy do makiety, a nie do aplikacji.
class MocksMenu extends StatefulWidget {
  const MocksMenu({required this.layout, required this.onRestart, super.key});

  final FrameLayout layout;
  final VoidCallback onRestart;

  @override
  State<MocksMenu> createState() => _MocksMenuState();
}

class _MocksMenuState extends State<MocksMenu> {
  bool _isOpen = false;

  static const _identityWidth = 330.0;

  void _toggle() => setState(() => _isOpen = !_isOpen);

  void _lookAs(OpenBoards boards, _Seat seat) {
    boards.lookAs(seat.board, seat.person);
    setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final boards = session.boards!;
    final isPhone = widget.layout == FrameLayout.phone;

    final hasBoards = boards.boards.length > 1;
    final demoButton = boards.demo == null || boards.demoRun != null
        ? null
        : BarButton(isPhone ? 'Demo' : 'Obejrzyj demo', () => boards.showDemoStep(0), isMain: true);

    return Container(
      color: context.palette.bar,
      padding: EdgeInsets.fromLTRB(6, 5 + MediaQuery.paddingOf(context).top, 8, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPhone) ...[
            Row(
              children: [
                Expanded(child: _identity(session, boards)),
                ?demoButton,
              ],
            ),
            if (hasBoards)
              Row(children: [for (final tab in _tabs(session, boards, isNarrow: true)) Expanded(child: tab)]),
          ] else
            Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _identityWidth),
                  child: _identity(session, boards),
                ),
                const SizedBox(width: 16),
                Expanded(child: Wrap(children: [if (hasBoards) ..._tabs(session, boards, isNarrow: false)])),
                ?demoButton,
              ],
            ),
          if (_isOpen) _people(session, boards),
        ],
      ),
    );
  }

  /// Pulpit osoby, a po nim wszystkie tablice.
  List<Widget> _tabs(MockSession session, OpenBoards boards, {required bool isNarrow}) => [
    _MenuTab(
      label: 'Pulpit',
      icon: MockIcons.home,
      isCurrent: boards.isAtDashboard,
      isNarrow: isNarrow,
      onPressed: boards.openDashboard,
    ),
    for (final board in boards.boards)
      _MenuTab(
        label: board.shortName,
        icon: board.icon,
        isCurrent: !boards.isAtDashboard && board == boards.current,
        hasNews: board != boards.current && boards.hasNews(board, session.person),
        isNarrow: isNarrow,
        onPressed: () => boards.openBoard(board, from: session.person),
      ),
  ];

  Widget _identity(MockSession session, OpenBoards boards) {
    final newsCount = _groups(boards).expand((group) => group.seats).where((seat) => _hasNews(boards, seat)).length;

    return Semantics(
      expanded: _isOpen,
      child: Pressable(
        onPressed: _toggle,
        radius: 12,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Oglądasz jako:', style: bodyFont(14, color: Palette.barInk, height: 1.25)),
                    Text(
                      '${session.person.name()}, ${session.person.role}',
                      style: bodyFont(17, weight: FontWeight.w700, color: Palette.barInk, height: 1.2),
                    ),
                  ],
                ),
              ),
              if (newsCount > 0 && !_isOpen) _NewsMark('nowe: $newsCount'),
              const MockIcon(MockIcons.down, color: Palette.barInk),
            ],
          ),
        ),
      ),
    );
  }

  /// Najpierw osoby z kilku tablic, każda raz, a potem pozostałe osoby każdej tablicy.
  List<({String title, List<_Seat> seats})> _groups(OpenBoards boards) {
    final shared = <_Seat>[];
    final groups = <({String title, List<_Seat> seats})>[];

    for (final board in boards.boards) {
      final own = <_Seat>[];
      for (final person in boards.peopleOn(board)) {
        if (!boards.isOnManyBoards(person)) {
          own.add((board: board, person: person));
        } else if (!shared.any((seat) => seat.person.isSameAs(person))) {
          shared.add(_seatNearest(boards, person));
        }
      }
      if (own.isNotEmpty) {
        groups.add((title: board.shortName, seats: own));
      }
    }
    return [if (shared.isNotEmpty) (title: 'Na kilku tablicach', seats: shared), ...groups];
  }

  /// Osoba z kilku tablic zostaje na tej, która jest otwarta, o ile tam należy.
  _Seat _seatNearest(OpenBoards boards, MockPerson person) {
    final mine = boards.boardsOf(person);
    final board = mine.contains(boards.current) ? boards.current : mine.first;
    return (board: board, person: boards.sessionOf(board).personOf(person.account)!);
  }

  Widget _people(MockSession session, OpenBoards boards) {
    final groups = _groups(boards);
    final titleStyle = headFont(20, color: Palette.barInk);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            for (final (:title, :seats) in groups) ...[
              if (groups.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                  child: Text(title, style: titleStyle),
                ),
              Wrap(
                children: [
                  for (final seat in seats)
                    _PersonChip(
                      seat.person,
                      isCurrent: identical(seat.person, session.person),
                      hasNews: _hasNews(boards, seat),
                      onPressed: () => _lookAs(boards, seat),
                    ),
                ],
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 2),
              child: Text('Co wypróbować', style: titleStyle),
            ),
            for (final hint in session.person.hints)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                child: Text('• $hint', style: bodyFont(16, color: Palette.barInk)),
              ),
            Align(alignment: Alignment.centerLeft, child: BarButton('Zacznij od nowa', widget.onRestart)),
          ],
        ),
      ),
    );
  }

  bool _hasNews(OpenBoards boards, _Seat seat) => boards.isOnManyBoards(seat.person)
      ? boards.boardsOf(seat.person).any((board) => boards.hasNews(board, seat.person))
      : boards.sessionOf(seat.board).hasNews(seat.person);
}

/// Przejście na pulpit albo na tablicę.
class _MenuTab extends StatelessWidget {
  const _MenuTab({
    required this.label,
    required this.icon,
    required this.isCurrent,
    required this.isNarrow,
    required this.onPressed,
    this.hasNews = false,
  });

  final String label;
  final MockIcons icon;
  final bool isCurrent;

  /// Na telefonie zakładki dzielą się szerokością, więc zostaje sam napis.
  final bool isNarrow;
  final bool hasNews;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = isCurrent ? Palette.paperInk : Palette.barInk;

    return Pressable(
      onPressed: isCurrent ? null : onPressed,
      isSelected: isCurrent,
      radius: 14,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 46),
            padding: EdgeInsets.symmetric(horizontal: isNarrow ? 6 : 14, vertical: 8),
            decoration: BoxDecoration(
              color: isCurrent ? Palette.barInk : null,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                if (!isNarrow) MockIcon(icon, color: color),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: bodyFont(16, weight: FontWeight.w700, color: color, height: 1.2),
                  ),
                ),
              ],
            ),
          ),
          if (hasNews)
            Positioned(
              top: 6,
              right: 6,
              child: Semantics(
                label: 'nowe',
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: Palette.barMark, shape: BoxShape.circle),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PersonChip extends StatelessWidget {
  const _PersonChip(this.person, {required this.isCurrent, required this.hasNews, required this.onPressed});

  final MockPerson person;
  final bool isCurrent;
  final bool hasNews;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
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
              style: bodyFont(
                17,
                weight: FontWeight.w700,
                color: isCurrent ? Palette.paperInk : Palette.barInk,
                height: 1.2,
              ),
            ),
          ),
          if (hasNews) const _NewsMark('nowe'),
        ],
      ),
    ),
  );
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
