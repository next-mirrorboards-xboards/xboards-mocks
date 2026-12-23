import 'package:flutter/widgets.dart';

import '../theme/mock_icon.dart';
import '../theme/mock_theme.dart';
import 'buttons.dart';

/// Duża liczba, która prowadzi do swojej listy.
class NumberTile extends StatelessWidget {
  const NumberTile(this.number, this.text, {required this.onPressed, this.isAlarm = false, super.key});

  final String number;
  final String text;
  final bool isAlarm;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ink = isAlarm ? palette.bad : palette.ink;

    return Pressable(
      onPressed: onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: 104),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isAlarm ? palette.badSoft : palette.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: palette.lift,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(number, softWrap: false, style: headFont(42, color: ink, height: 1)),
                  ),
                ),
                if (isAlarm) MockIcon(MockIcons.alert, color: ink),
              ],
            ),
            Text(text, style: context.type.strong.copyWith(color: ink)),
          ],
        ),
      ),
    );
  }
}
