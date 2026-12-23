import 'package:flutter/widgets.dart';

import 'components/buttons.dart';
import 'theme/mock_theme.dart';
import 'theme/palette.dart';

/// Przycisk na ciemnym tle menu i dema: jasny, gdy jest najważniejszy, a poza tym sam napis.
class BarButton extends StatelessWidget {
  const BarButton(this.label, this.onPressed, {this.isMain = false, super.key});

  final String label;
  final VoidCallback? onPressed;
  final bool isMain;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.45 : 1,
    child: Pressable(
      onPressed: onPressed,
      radius: 14,
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: isMain ? Palette.barMark : null, borderRadius: BorderRadius.circular(14)),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: bodyFont(16, weight: FontWeight.w700, color: isMain ? Palette.paperInk : Palette.barInk, height: 1.3),
        ),
      ),
    ),
  );
}
