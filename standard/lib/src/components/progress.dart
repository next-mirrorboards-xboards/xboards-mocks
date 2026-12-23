import 'package:flutter/widgets.dart';

import '../theme/mock_icon.dart';
import '../theme/mock_theme.dart';

/// Etapy sprawy na jednym pasku.
class StageBar extends StatelessWidget {
  const StageBar({required this.names, required this.current, this.isFinished = false, super.key});

  final List<String> names;
  final int current;
  final bool isFinished;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: palette.card, borderRadius: BorderRadius.circular(22), boxShadow: palette.lift),
      child: Column(
        spacing: 14,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 10,
            children: [
              Expanded(
                child: Text(names[current], style: headFont(24, color: palette.ink)),
              ),
              Text('etap ${current + 1} z ${names.length}', style: context.type.small),
            ],
          ),
          Row(
            spacing: 5,
            children: [
              for (var index = 0; index < names.length; index += 1)
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: isFinished || index < current
                          ? palette.go
                          : (index == current ? palette.current : palette.off),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kroki, które idą po kolei. Trwający krok ma podpowiedź.
class StepList extends StatelessWidget {
  const StepList({required this.names, required this.current, this.help, super.key});

  final List<String> names;

  /// Numer kroku, który trwa. Równy liczbie kroków, gdy wszystkie są zrobione.
  final int current;
  final String? help;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
    decoration: BoxDecoration(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(22),
      boxShadow: context.palette.lift,
    ),
    child: Column(
      children: [
        for (final (index, name) in names.indexed)
          _Step(
            number: index + 1,
            name: name,
            help: index == current ? help : null,
            isDone: index < current,
            isCurrent: index == current,
            isLast: index == names.length - 1,
          ),
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.name,
    required this.help,
    required this.isDone,
    required this.isCurrent,
    required this.isLast,
  });

  final int number;
  final String name;
  final String? help;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;

  static const _size = 34.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final circle = Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone ? palette.go : (isCurrent ? palette.sun : palette.off),
        boxShadow: isCurrent ? [BoxShadow(color: palette.soft, spreadRadius: 5)] : null,
      ),
      child: isDone
          ? MockIcon(MockIcons.yes, size: 19, stroke: 3, color: palette.goInk)
          : Text('$number', style: headFont(17, color: isCurrent ? palette.ink : palette.muted)),
    );
    final title = isCurrent
        ? headFont(20, color: palette.ink, height: 1.2)
        : context.type.strong.copyWith(color: isDone ? palette.ink : palette.muted);

    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: _size / 2 - 1.5,
            top: _size,
            bottom: 0,
            child: Container(width: 3, color: isDone ? palette.go : palette.off),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              circle,
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(name, style: title),
                      if (help case final help?) Text(help, style: context.type.body),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
