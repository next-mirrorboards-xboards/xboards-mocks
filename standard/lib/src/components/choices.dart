import 'package:flutter/widgets.dart';

import '../theme/mock_theme.dart';
import 'buttons.dart';

/// Jedna możliwość do zaznaczenia.
class Choice extends StatelessWidget {
  const Choice({
    required this.label,
    required this.isSelected,
    required this.onPressed,
    this.text,
    this.isCentered = false,
    super.key,
  });

  final String label;
  final String? text;
  final bool isSelected;
  final bool isCentered;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ink = isSelected ? palette.goInk : palette.ink;

    return Pressable(
      onPressed: onPressed,
      isSelected: isSelected,
      radius: 18,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        alignment: isCentered ? Alignment.center : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: isSelected ? palette.go : palette.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: isSelected ? palette.go : palette.edge.withValues(alpha: 0.48)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: isCentered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Text(
              label,
              textAlign: isCentered ? TextAlign.center : TextAlign.start,
              style: context.type.value.copyWith(color: ink),
            ),
            if (text case final text?)
              Text(
                text,
                style: bodyFont(14, weight: FontWeight.w500, color: ink, height: 1.35),
              ),
          ],
        ),
      ),
    );
  }
}

/// Możliwości jedna pod drugą, a gdy jest miejsce, w dwóch kolumnach.
class ChoiceGrid extends StatelessWidget {
  const ChoiceGrid(this.choices, {this.isPaired = false, super.key});

  final List<Widget> choices;

  /// Krótkie możliwości, na przykład dni, zawsze stoją po dwie.
  final bool isPaired;

  static const _gap = 10.0;
  static const _twoColumns = 560.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = isPaired || constraints.maxWidth >= _twoColumns ? 2 : 1;
      final rowCount = (choices.length / columns).ceil();

      return Column(
        spacing: _gap,
        children: [
          for (var row = 0; row < rowCount; row += 1)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  for (var column = 0; column < columns; column += 1)
                    Expanded(child: choices.elementAtOrNull(row * columns + column) ?? const SizedBox.shrink()),
                ],
              ),
            ),
        ],
      );
    },
  );
}
