import 'package:flutter/widgets.dart';

import 'board_mock.dart';
import 'components/buttons.dart';
import 'frame.dart';
import 'session/mock_session.dart';
import 'session/open_boards.dart';
import 'theme/mock_icon.dart';
import 'theme/mock_theme.dart';

/// Przejście między tablicami jednej osoby. Kto należy do jednej tablicy, nie widzi tu nic.
class BoardSwitch extends StatelessWidget {
  const BoardSwitch(this.layout, {super.key});

  final FrameLayout layout;

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final boards = session.boards;
    final mine = boards?.boardsOf(session.person) ?? const [];
    if (boards == null || mine.length < 2) {
      return const SizedBox.shrink();
    }

    final buttons = [
      for (final board in mine)
        _BoardButton(
          board,
          layout: layout,
          isCurrent: identical(boards.sessionOf(board), session),
          hasNews: boards.hasNews(board, session.person),
        ),
    ];
    if (layout == FrameLayout.phone) {
      return Container(
        color: context.palette.card,
        padding: const EdgeInsets.all(6),
        child: Row(spacing: 6, children: [for (final button in buttons) Expanded(child: button)]),
      );
    }

    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.palette.line, width: 2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: buttons),
    );
  }
}

class _BoardButton extends StatelessWidget {
  const _BoardButton(this.board, {required this.layout, required this.isCurrent, required this.hasNews});

  final BoardMock board;
  final FrameLayout layout;
  final bool isCurrent;
  final bool hasNews;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final session = MockScope.of(context);
    final isNarrow = layout == FrameLayout.tablet;

    final mark = Stack(
      clipBehavior: Clip.none,
      children: [
        MockIcon(board.icon),
        if (hasNews)
          Positioned(
            right: -4,
            top: -3,
            child: Semantics(
              label: 'nowe',
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(color: palette.bad, shape: BoxShape.circle),
              ),
            ),
          ),
      ],
    );
    final name = Text(
      board.shortName,
      textAlign: isNarrow ? TextAlign.center : TextAlign.start,
      style: bodyFont(isNarrow ? 14 : 16, weight: FontWeight.w700, color: palette.ink, height: 1.2),
    );

    return Pressable(
      onPressed: isCurrent ? null : () => session.visit(BoardPlace(board.id)),
      isSelected: isCurrent,
      radius: 14,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(horizontal: isNarrow ? 4 : 12, vertical: 8),
        decoration: BoxDecoration(color: isCurrent ? palette.sun : null, borderRadius: BorderRadius.circular(14)),
        child: isNarrow
            ? Column(spacing: 4, children: [mark, name])
            : Row(
                spacing: 10,
                children: [
                  mark,
                  Expanded(child: name),
                ],
              ),
      ),
    );
  }
}
