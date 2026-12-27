import 'package:flutter/widgets.dart';

import 'components/buttons.dart';
import 'frame.dart';
import 'identity_button.dart';
import 'people_panel.dart';
import 'session/mock_session.dart';
import 'session/open_boards.dart';
import 'theme/mock_icon.dart';
import 'theme/mock_theme.dart';
import 'theme/palette.dart';

/// Jeden pasek nad wszystkimi tablicami: kto patrzy, na którą tablicę, i demo.
/// Należy do makiety, a nie do aplikacji.
class MocksMenu extends StatefulWidget {
  const MocksMenu({required this.layout, required this.onRestart, super.key});

  final FrameLayout layout;
  final VoidCallback onRestart;

  @override
  State<MocksMenu> createState() => _MocksMenuState();
}

class _MocksMenuState extends State<MocksMenu> {
  final _panel = OverlayPortalController();

  static const _identityWidth = 250.0;

  void _toggle(OpenBoards boards) {
    if (boards.demoRun?.isPlaying ?? false) {
      boards.pauseDemo();
    }
    setState(_panel.toggle);
  }

  void _close() => setState(_panel.hide);

  @override
  Widget build(BuildContext context) => OverlayPortal.overlayChildLayoutBuilder(
    controller: _panel,
    overlayChildBuilder: (context, info) {
      final menuBottom = MatrixUtils.transformPoint(info.childPaintTransform, Offset(0, info.childSize.height)).dy;

      return Padding(
        padding: EdgeInsets.only(top: menuBottom),
        child: PeoplePanel(layout: widget.layout, onClose: _close, onRestart: widget.onRestart),
      );
    },
    child: _bar(context),
  );

  static const _storyLabelWidth = 1300.0;

  Widget? _storyButton(BuildContext context, OpenBoards boards) {
    final story = boards.story;
    if (story == null || boards.boards.length == 1) {
      return null;
    }
    final hasLabel = MediaQuery.sizeOf(context).width >= _storyLabelWidth;

    return boards.current.isSeparate
        ? _StoryButton('Wróć do przykładów', MockIcons.back, boards.leaveStory, hasLabel: hasLabel)
        : _StoryButton(story.storyLabel!, MockIcons.plus, () => boards.openStory(story), hasLabel: hasLabel);
  }

  Widget _bar(BuildContext context) {
    final boards = MockScope.of(context).boards!;
    final isPhone = widget.layout == FrameLayout.phone;

    final identity = IdentityButton(isOpen: _panel.isShowing, onPressed: () => _toggle(boards));
    final places = boards.boards.length > 1 ? _PlaceSwitch(hasIcons: widget.layout == FrameLayout.desktop) : null;
    final demoButton = boards.demo == null || boards.demoRun != null
        ? null
        : _DemoButton(isPhone ? 'Demo' : 'Obejrzyj demo', () => boards.showDemoStep(0, isPlaying: true));

    final storyButton = boards.demoRun != null ? null : _storyButton(context, boards);

    return Container(
      decoration: BoxDecoration(
        color: context.palette.card,
        border: Border(bottom: BorderSide(color: context.palette.line)),
      ),
      padding: EdgeInsets.fromLTRB(10, 8 + MediaQuery.paddingOf(context).top, 10, 8),
      child: isPhone
          ? Column(
              spacing: 8,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(child: identity),
                    ?storyButton,
                    ?demoButton,
                  ],
                ),
                ?places,
              ],
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _identityWidth),
                      child: identity,
                    ),
                  ),
                ),
                if (places != null) SizedBox(width: widget.layout == FrameLayout.desktop ? 450 : 320, child: places),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: [
                      ?storyButton,
                      if (demoButton != null) Flexible(child: demoButton),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

/// Wejście do osobnej opowieści i powrót z niej. Na węższym oknie zostaje sam znak.
class _StoryButton extends StatelessWidget {
  const _StoryButton(this.label, this.icon, this.onPressed, {required this.hasLabel});

  final String label;
  final MockIcons icon;
  final VoidCallback onPressed;
  final bool hasLabel;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    radius: 25,
    child: Container(
      constraints: const BoxConstraints(minHeight: 50, minWidth: 50),
      padding: EdgeInsets.symmetric(horizontal: hasLabel ? 16 : 12, vertical: 8),
      decoration: BoxDecoration(color: context.palette.linen, borderRadius: BorderRadius.circular(25)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (hasLabel) ...[
            MockIcon(icon),
            Text(
              label,
              style: bodyFont(16, weight: FontWeight.w700, color: context.palette.ink, height: 1.2),
            ),
          ] else
            Semantics(label: label, child: MockIcon(icon)),
        ],
      ),
    ),
  );
}

/// Bez `open` osoba nie ma tu wstępu.
typedef _Place = ({String label, MockIcons icon, bool hasNews, VoidCallback? open});

/// Jeden przełącznik: pulpit osoby, a po nim wszystkie tablice. Jasny wskaźnik przesuwa się pod wybrane miejsce.
class _PlaceSwitch extends StatelessWidget {
  const _PlaceSwitch({required this.hasIcons});

  /// Na wąskim oknie zostają same napisy.
  final bool hasIcons;

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final boards = session.boards!;
    final hasMotion = !MediaQuery.disableAnimationsOf(context);

    final places = <_Place>[
      (label: 'Pulpit', icon: MockIcons.home, hasNews: false, open: boards.openDashboard),
      for (final board in boards.switchBoards)
        (
          label: board.shortName,
          icon: board.icon,
          hasNews: board != boards.current && boards.hasNews(board, session.person),
          open: boards.canOpen(board, session.person) ? () => boards.openBoard(board, from: session.person) : null,
        ),
    ];
    final currentIndex = boards.isAtDashboard ? 0 : boards.switchBoards.indexOf(boards.current) + 1;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: context.palette.off, borderRadius: BorderRadius.circular(25)),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: Alignment(currentIndex / (places.length - 1) * 2 - 1, 0),
              duration: Duration(milliseconds: hasMotion ? 260 : 0),
              curve: Curves.easeOutCubic,
              child: FractionallySizedBox(
                widthFactor: 1 / places.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.palette.card,
                    borderRadius: BorderRadius.circular(21),
                    boxShadow: context.palette.lift,
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (index, place) in places.indexed)
                Expanded(
                  child: _PlaceTab(place, isCurrent: index == currentIndex, hasIcon: hasIcons),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlaceTab extends StatelessWidget {
  const _PlaceTab(this.place, {required this.isCurrent, required this.hasIcon});

  final _Place place;
  final bool isCurrent;
  final bool hasIcon;

  @override
  Widget build(BuildContext context) {
    final isLocked = place.open == null;
    final color = isCurrent ? context.palette.ink : context.palette.muted.withValues(alpha: isLocked ? 0.6 : 1);

    return Pressable(
      onPressed: isCurrent ? null : place.open,
      isSelected: isCurrent,
      radius: 21,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 7,
          children: [
            if (isLocked)
              Semantics(
                label: 'brak dostępu',
                child: MockIcon(MockIcons.lock, size: hasIcon ? 22 : 17, color: color),
              )
            else if (hasIcon)
              MockIcon(place.icon, color: color),
            Flexible(
              child: Text(
                place.label,
                textAlign: TextAlign.center,
                style: bodyFont(16, weight: FontWeight.w700, color: color, height: 1.2),
              ),
            ),
            if (place.hasNews)
              Semantics(
                label: 'nowe',
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(color: Palette.newsDot, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DemoButton extends StatelessWidget {
  const _DemoButton(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    radius: 25,
    child: Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.fromLTRB(14, 8, 18, 8),
      decoration: BoxDecoration(color: Palette.barMark, borderRadius: BorderRadius.circular(25)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          const MockIcon(MockIcons.play, color: Palette.paperInk),
          Flexible(
            child: Text(
              label,
              style: bodyFont(16, weight: FontWeight.w700, color: Palette.paperInk, height: 1.2),
            ),
          ),
        ],
      ),
    ),
  );
}
