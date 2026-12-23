import 'package:flutter/widgets.dart';

import 'board_mock.dart';
import 'components/choices.dart';
import 'components/number_tile.dart';
import 'components/rows.dart';
import 'formats.dart';
import 'frame.dart';
import 'page_hero.dart';
import 'session/dashboard.dart';
import 'session/mock_page.dart';
import 'session/mock_person.dart';
import 'session/mock_session.dart';
import 'session/open_boards.dart';
import 'theme/mock_icon.dart';

typedef _BoardPart = ({BoardMock board, MockPerson person, Dashboard dashboard});

/// Pierwszy ekran każdej osoby: wszystko, co na nią czeka, zebrane z jej tablic.
class DashboardView extends StatelessWidget {
  const DashboardView({required this.layout, super.key});

  final FrameLayout layout;

  static const _narrowWidth = 680.0;
  static const _wideWidth = 1080.0;

  @override
  Widget build(BuildContext context) {
    final boards = MockScope.of(context).boards!;
    final parts = _partsOf(boards);
    final taskCount = parts.fold(0, (count, part) => count + part.dashboard.tasks.length);
    final first = parts.first;
    final isWide = layout == FrameLayout.desktop;
    final width = isWide ? _wideWidth : _narrowWidth;

    final tasks = _column([for (final part in parts) _tasks(boards, part, isAlone: parts.length == 1)]);
    final overview = _column([
      _numbers(boards, parts),
      for (final part in parts)
        if (part.person.tabs.length > 1) _shortcuts(boards, part, isAlone: parts.length == 1),
    ]);

    return SingleChildScrollView(
      key: ValueKey(first.person.id),
      primary: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHero(
            MockPage(
              title: taskCount == 0
                  ? first.dashboard.calmTitle
                  : '${plural(taskCount, 'rzecz czeka', 'rzeczy czekają', 'rzeczy czeka')} na Ciebie',
              lead: first.dashboard.day,
              drawing: first.dashboard.drawing,
              initial: first.person.name()[0],
              children: const [],
            ),
            width: width,
          ),
          ContentSheet(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
                  child: isWide && taskCount > 0
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 28,
                          children: [
                            Expanded(flex: 6, child: tasks),
                            Expanded(flex: 5, child: overview),
                          ],
                        )
                      : _column([if (taskCount > 0) tasks, overview]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Osoba z kontem widzi razem wszystkie swoje tablice, a pozostałe tylko swoją.
  List<_BoardPart> _partsOf(OpenBoards boards) {
    final current = boards.session.person;
    if (!boards.isOnManyBoards(current)) {
      return [(board: boards.current, person: current, dashboard: current.dashboard())];
    }

    return [
      for (final board in boards.boardsOf(current))
        if (boards.sessionOf(board).personOf(current.account) case final person?)
          (board: board, person: person, dashboard: person.dashboard()),
    ];
  }

  Widget _column(List<Widget> children) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 20, children: children);

  Widget _tasks(OpenBoards boards, _BoardPart part, {required bool isAlone}) {
    final tasks = part.dashboard.tasks;
    if (tasks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Section(isAlone ? 'Czeka na Ciebie' : part.board.name, [
      for (final task in tasks) task.openedWith(() => boards.enter(part.board, part.person, action: task.onPressed)),
    ]);
  }

  /// Liczby stoją po dwie, a ostatnia bez pary zajmuje całą szerokość.
  Widget _numbers(OpenBoards boards, List<_BoardPart> parts) {
    final tiles = [
      for (final part in parts)
        for (final number in part.dashboard.numbers)
          NumberTile(
            number.value,
            number.label,
            isAlarm: number.isAlarm,
            onPressed: () => boards.enter(part.board, part.person, action: number.onPressed),
          ),
    ];
    final hasSingle = tiles.length.isOdd;
    final paired = hasSingle ? tiles.sublist(0, tiles.length - 1) : tiles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [if (paired.isNotEmpty) ChoiceGrid(isPaired: true, paired), if (hasSingle) tiles.last],
    );
  }

  Widget _shortcuts(OpenBoards boards, _BoardPart part, {required bool isAlone}) {
    final session = boards.sessionOf(part.board);

    return Section(isAlone ? 'Na skróty' : '${part.board.shortName} na skróty', [
      RowsCard([
        for (final (index, tab) in part.person.tabs.indexed)
          LinkRow(
            title: tab.label,
            leading: MockIcon(tab.icon),
            onPressed: () => boards.enter(part.board, part.person, action: () => session.openTab(index)),
          ),
      ]),
    ]);
  }
}
