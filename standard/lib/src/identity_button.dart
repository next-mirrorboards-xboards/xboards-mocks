import 'package:flutter/widgets.dart';

import 'components/buttons.dart';
import 'session/mock_person.dart';
import 'session/mock_session.dart';
import 'session/mock_team.dart';
import 'session/people_teams.dart';
import 'theme/mock_icon.dart';
import 'theme/mock_theme.dart';
import 'theme/palette.dart';

/// Kto teraz patrzy. Naciśnięcie otwiera i zamyka wybór osoby.
class IdentityButton extends StatelessWidget {
  const IdentityButton({required this.isOpen, required this.onPressed, super.key});

  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final person = session.person;
    final hasNews = session.boards!.teams.expand((team) => team.seats).any(session.boards!.hasNewsFor);

    return Semantics(
      expanded: isOpen,
      hint: 'Zmień osobę',
      child: Pressable(
        onPressed: onPressed,
        radius: 28,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
          decoration: BoxDecoration(
            color: isOpen ? context.palette.linen : context.palette.background,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            spacing: 10,
            children: [
              PersonAvatar(person, hasNews: hasNews && !isOpen),
              Expanded(
                child: PersonName(
                  person,
                  ink: context.palette.ink,
                  mutedInk: isOpen ? context.palette.ink : context.palette.muted,
                ),
              ),
              AnimatedRotation(
                turns: isOpen ? 0.5 : 0,
                duration: const Duration(milliseconds: 180),
                child: MockIcon(MockIcons.down, color: context.palette.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Imię, a pod nim rola.
class PersonName extends StatelessWidget {
  const PersonName(this.person, {required this.ink, required this.mutedInk, super.key});

  final MockPerson person;
  final Color ink;
  final Color mutedInk;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        person.name(),
        style: bodyFont(17, weight: FontWeight.w700, color: ink, height: 1.2),
      ),
      Text(person.role, style: bodyFont(14, color: mutedInk, height: 1.25)),
    ],
  );
}

/// Kółko z inicjałem w kolorze zespołu. Kropka znaczy, że ktoś inny coś tej osobie zmienił.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar(this.person, {this.hasNews = false, super.key});

  final MockPerson person;
  final bool hasNews;

  static const _size = 40.0;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _size,
    child: Stack(
      children: [
        Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: switch (person.team.tint) {
              TeamTint.yellow => Palette.teamYellow,
              TeamTint.blue => Palette.teamBlue,
              TeamTint.green => Palette.teamGreen,
            },
          ),
          child: ExcludeSemantics(
            child: Text(
              person.name()[0],
              textScaler: TextScaler.noScaling,
              style: headFont(20, color: Palette.paperInk, height: 1),
            ),
          ),
        ),
        if (hasNews)
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              label: 'nowe',
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Palette.newsDot,
                  border: Border.all(color: Palette.paper, width: 2),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
