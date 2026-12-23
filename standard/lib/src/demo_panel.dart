import 'package:flutter/widgets.dart';

import 'frame.dart';
import 'menu_parts.dart';
import 'session/demo.dart';
import 'session/mock_session.dart';
import 'theme/mock_theme.dart';
import 'theme/palette.dart';

/// Pasek dema pod ekranem: czyimi oczami patrzymy, co się dzieje i sterowanie.
class DemoPanel extends StatelessWidget {
  const DemoPanel(this.run, {required this.layout, super.key});

  final DemoRun run;
  final FrameLayout layout;

  @override
  Widget build(BuildContext context) {
    final boards = MockScope.of(context).boards!;
    final isWide = layout == FrameLayout.desktop;
    final bottom = MediaQuery.paddingOf(context).bottom;

    void showStep(int index) => boards.showDemoStep(index, isPlaying: run.isPlaying);

    final buttons = Wrap(
      spacing: 6,
      runSpacing: 4,
      alignment: isWide ? WrapAlignment.end : WrapAlignment.start,
      children: [
        if (run.isLast) ...[
          BarButton('Zakończ demo', boards.endDemo, isMain: true),
          BarButton('Puść od nowa', () => boards.showDemoStep(0, isPlaying: true)),
        ] else ...[
          if (run.isPlaying)
            BarButton('Zatrzymaj', boards.pauseDemo, isMain: true)
          else
            BarButton('Odtwarzaj', boards.playDemo, isMain: true),
          BarButton('Wstecz', run.isFirst ? null : () => showStep(run.index - 1)),
          BarButton('Dalej', () => showStep(run.index + 1)),
          BarButton('Zakończ', boards.endDemo),
        ],
      ],
    );

    return Container(
      color: context.palette.bar,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.45),
      child: SingleChildScrollView(
        primary: false,
        padding: EdgeInsets.fromLTRB(16, 12, 16, 10 + bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            _Progress(run),
            if (isWide)
              Row(
                spacing: 24,
                children: [
                  Expanded(child: _story(context)),
                  buttons,
                ],
              )
            else ...[
              _story(context),
              buttons,
            ],
          ],
        ),
      ),
    );
  }

  Widget _story(BuildContext context) {
    final step = run.step;
    final boards = MockScope.of(context).boards!;
    final board = boards.boardWith(step.boardId);
    final person = boards.sessionOf(board).personWith(step.personId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 3,
      children: [
        Text(
          '${person.name()}, ${person.role} (${board.shortName})',
          style: bodyFont(15, weight: FontWeight.w600, color: Palette.barMark, height: 1.25),
        ),
        Semantics(
          liveRegion: true,
          child: Text(step.title, style: headFont(22, color: Palette.barInk)),
        ),
        Text(step.text, style: bodyFont(16, color: Palette.barInk, height: 1.35)),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.run);

  final DemoRun run;

  @override
  Widget build(BuildContext context) {
    final count = run.demo.steps.length;

    return Semantics(
      label: 'Krok ${run.index + 1} z $count',
      child: Row(
        spacing: 4,
        children: [
          for (var index = 0; index < count; index += 1)
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: Palette.barInk.withValues(alpha: index <= run.index ? 1 : 0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
