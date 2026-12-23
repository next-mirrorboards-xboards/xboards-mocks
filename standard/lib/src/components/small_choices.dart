import 'package:flutter/widgets.dart';

import '../theme/mock_icon.dart';
import '../theme/mock_theme.dart';
import 'buttons.dart';

/// Jedna z krótkich możliwości: napis, czy jest wybrana, i co robi.
typedef ChipOption = (String label, bool isSelected, VoidCallback onPressed);

/// Krótkie możliwości obok siebie, na przykład okolice albo dni.
class Chips extends StatelessWidget {
  const Chips(this.options, {super.key});

  final List<ChipOption> options;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (label, isSelected, onPressed) in options)
        Pressable(
          onPressed: onPressed,
          isSelected: isSelected,
          radius: 16,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? context.palette.go : context.palette.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? context.palette.go : context.palette.edge.withValues(alpha: 0.48)),
            ),
            child: Text(
              label,
              style: context.type.strong.copyWith(color: isSelected ? context.palette.goInk : context.palette.ink),
            ),
          ),
        ),
    ],
  );
}

/// Liczba, którą zmienia się o jeden krok: mniej albo więcej.
class CountStepper extends StatelessWidget {
  const CountStepper(this.label, this.value, {required this.onLess, required this.onMore, super.key});

  final String label;
  final String value;
  final VoidCallback onLess;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
    decoration: BoxDecoration(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(20),
      boxShadow: context.palette.lift,
    ),
    child: Row(
      children: [
        Expanded(child: Text(label, style: context.type.strong)),
        _button(context, MockIcons.minus, '$label: mniej', onLess),
        Container(
          constraints: const BoxConstraints(minWidth: 64),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: headFont(24, color: context.palette.ink),
          ),
        ),
        _button(context, MockIcons.plus, '$label: więcej', onMore),
      ],
    ),
  );

  Widget _button(BuildContext context, MockIcons icon, String label, VoidCallback onPressed) => Semantics(
    label: label,
    child: Pressable(
      onPressed: onPressed,
      radius: 16,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: context.palette.linen, borderRadius: BorderRadius.circular(16)),
        child: MockIcon(icon),
      ),
    ),
  );
}

/// Kroki, między którymi można wracać. Dalej niż do osiągniętego kroku nie da się przejść.
class StepTabs extends StatelessWidget {
  const StepTabs(this.names, {required this.current, required this.reached, required this.onStep, super.key});

  final List<String> names;
  final int current;
  final int reached;
  final void Function(int step) onStep;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      for (final (index, name) in names.indexed)
        Expanded(
          child: Pressable(
            onPressed: index <= reached ? () => onStep(index) : null,
            isSelected: index == current,
            radius: 10,
            child: _face(context, name, isDone: index < current, isCurrent: index == current),
          ),
        ),
    ],
  );

  Widget _face(BuildContext context, String name, {required bool isDone, required bool isCurrent}) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 7,
        children: [
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: isDone ? palette.go : (isCurrent ? palette.current : palette.off),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Text(
            name,
            style: bodyFont(
              14,
              weight: isCurrent ? FontWeight.w700 : FontWeight.w500,
              color: isCurrent ? palette.ink : palette.muted,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

/// Włączone albo wyłączone, z wyjaśnieniem skutku.
class SwitchCard extends StatelessWidget {
  const SwitchCard({required this.title, required this.text, required this.isOn, required this.onPressed, super.key});

  final String title;
  final String text;
  final bool isOn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Semantics(
      toggled: isOn,
      child: Pressable(
        onPressed: onPressed,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(22),
            boxShadow: palette.lift,
          ),
          child: Row(
            spacing: 14,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.type.strong),
                    Text(text, style: context.type.small),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 60,
                height: 34,
                padding: const EdgeInsets.all(4),
                alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: isOn ? palette.go : palette.off,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: isOn ? palette.goInk : palette.card, shape: BoxShape.circle),
                  child: isOn ? MockIcon(MockIcons.yes, size: 17, stroke: 3, color: palette.go) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
