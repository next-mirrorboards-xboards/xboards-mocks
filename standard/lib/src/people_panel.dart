import 'package:flutter/widgets.dart';

import 'components/buttons.dart';
import 'frame.dart';
import 'identity_button.dart';
import 'session/mock_session.dart';
import 'session/people_teams.dart';
import 'theme/mock_icon.dart';
import 'theme/mock_theme.dart';

/// Okienko pod menu z wyborem osoby. Leży nad stroną, więc niczego nie przesuwa.
class PeoplePanel extends StatefulWidget {
  const PeoplePanel({required this.layout, required this.onClose, required this.onRestart, super.key});

  final FrameLayout layout;
  final VoidCallback onClose;
  final VoidCallback onRestart;

  @override
  State<PeoplePanel> createState() => _PeoplePanelState();
}

class _PeoplePanelState extends State<PeoplePanel> {
  bool _isShowingHints = false;

  static const _width = 900.0;

  void _showHints(bool isShowing) => setState(() => _isShowingHints = isShowing);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasMotion = !MediaQuery.disableAnimationsOf(context);

    final card = Container(
      margin: const EdgeInsets.all(8),
      constraints: const BoxConstraints(maxWidth: _width),
      decoration: BoxDecoration(color: palette.card, borderRadius: BorderRadius.circular(28), boxShadow: palette.lift),
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _isShowingHints ? _hints(context) : _people(context),
        ),
      ),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onClose,
            child: ColoredBox(color: palette.bar.withValues(alpha: 0.45)),
          ),
        ),
        TweenAnimationBuilder(
          tween: Tween(begin: hasMotion ? 0.0 : 1.0, end: 1.0),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          builder: (_, progress, child) => Opacity(
            opacity: progress,
            child: Transform.translate(offset: Offset(0, -14 * (1 - progress)), child: child),
          ),
          child: card,
        ),
      ],
    );
  }

  List<Widget> _people(BuildContext context) {
    final boards = MockScope.of(context).boards!;
    final isPhone = widget.layout == FrameLayout.phone;

    final teams = [
      for (final team in boards.teams) _Team(team.name, team.seats, isWide: isPhone, onChosen: widget.onClose),
    ];

    return [
      const _PanelTitle('Czyimi oczami patrzysz?'),
      if (isPhone)
        ...teams
      else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [for (final team in teams) Expanded(child: team)],
        ),
      _Footer([
        ('Co wypróbować', () => _showHints(true)),
        (
          'Zacznij od nowa',
          () {
            widget.onClose();
            widget.onRestart();
          },
        ),
      ]),
    ];
  }

  List<Widget> _hints(BuildContext context) {
    final person = MockScope.of(context).person;

    return [
      _PanelTitle('Co wypróbować: ${person.name()}'),
      for (final hint in person.hints)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              MockIcon(MockIcons.next, color: context.palette.go),
              Expanded(
                child: Text(hint, style: bodyFont(17, color: context.palette.ink)),
              ),
            ],
          ),
        ),
      _Footer([('Wróć do osób', () => _showHints(false))]),
    ];
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
    child: Text(text, style: headFont(25, color: context.palette.ink)),
  );
}

/// Jeden zespół: nazwa i jego osoby.
class _Team extends StatelessWidget {
  const _Team(this.name, this.seats, {required this.isWide, required this.onChosen});

  final String name;
  final List<PersonSeat> seats;

  /// Zespół zajmuje całą szerokość okienka, więc osoby mieszczą się w dwóch kolumnach.
  final bool isWide;
  final VoidCallback onChosen;

  /// Węższa osoba łamałaby swoją rolę w środku słowa.
  static const _narrowestPerson = 150.0;

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final boards = session.boards!;

    final people = [
      for (final seat in seats)
        _PersonRow(
          seat,
          isCurrent: identical(seat.person, session.person),
          hasNews: boards.hasNewsFor(seat),
          onPressed: () {
            onChosen();
            boards.lookAs(seat.board, seat.person);
          },
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
          child: Text(name, style: headFont(18, color: context.palette.muted)),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrowest = MediaQuery.textScalerOf(context).scale(_narrowestPerson);
            final columnCount = isWide && constraints.maxWidth >= narrowest * 2 ? 2 : 1;

            return Wrap(
              children: [
                for (final person in people) SizedBox(width: constraints.maxWidth / columnCount, child: person),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow(this.seat, {required this.isCurrent, required this.hasNews, required this.onPressed});

  final PersonSeat seat;
  final bool isCurrent;
  final bool hasNews;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    isSelected: isCurrent,
    radius: 18,
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isCurrent ? context.palette.linen : null,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        spacing: 10,
        children: [
          PersonAvatar(seat.person, hasNews: hasNews),
          Expanded(
            child: PersonName(
              seat.person,
              ink: context.palette.ink,
              mutedInk: isCurrent ? context.palette.ink : context.palette.muted,
            ),
          ),
        ],
      ),
    ),
  );
}

/// To, co nie jest wyborem osoby, stoi osobno na dole.
class _Footer extends StatelessWidget {
  const _Footer(this.actions);

  final List<(String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.only(top: 6),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.palette.line)),
    ),
    child: Wrap(
      children: [
        for (final (label, onPressed) in actions)
          Pressable(
            onPressed: onPressed,
            radius: 14,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
              child: Text(
                label,
                style: bodyFont(16, weight: FontWeight.w700, color: context.palette.go, height: 1.2),
              ),
            ),
          ),
      ],
    ),
  );
}
