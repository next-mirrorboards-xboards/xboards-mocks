import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/mock_icon.dart';
import '../theme/mock_theme.dart';
import '../theme/palette.dart';
import 'dashed_box.dart';

/// Stan dokumentu widoczny na małej kartce.
enum SheetState {
  missing('<path d="M22 27v14M15 34h14"/>'),
  wrong('<path d="M22 25v12M22 43v.1"/>'),
  ok('<path d="M13 34l7 7 12-14"/>');

  const SheetState(this.mark);

  final String mark;
}

/// Mała kartka: pełna, gdy dokument jest, a z przerywaną krawędzią, gdy go brakuje.
class SheetMark extends StatelessWidget {
  const SheetMark(this.state, {this.width = 34, super.key});

  final SheetState state;
  final double width;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    String hex(Color color) => '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';

    final ink = hex(state == SheetState.wrong ? palette.bad : palette.ink);
    final fill = switch (state) {
      SheetState.missing => 'none',
      SheetState.wrong => hex(palette.badSoft),
      SheetState.ok => hex(palette.linen),
    };
    final dashes = state == SheetState.missing ? 'stroke-dasharray="5 5"' : '';

    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 44 56" fill="none" stroke="$ink" stroke-width="2.5" '
      'stroke-linecap="round" stroke-linejoin="round"><path d="M4 3h25l11 11v39H4z" fill="$fill" $dashes/>'
      '<path d="M29 3v11h11"/><g stroke-width="4.5">${state.mark}</g></svg>',
      width: width,
      excludeFromSemantics: true,
    );
  }
}

/// Dokument z przykładowymi danymi.
class PaperSheet extends StatelessWidget {
  const PaperSheet({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Palette.paper,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(6),
        topRight: Radius.circular(30),
        bottomLeft: Radius.circular(6),
        bottomRight: Radius.circular(6),
      ),
      boxShadow: context.palette.lift,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          decoration: BoxDecoration(color: Palette.barMark, borderRadius: BorderRadius.circular(8)),
          child: Text(
            'Przykład',
            style: bodyFont(15, weight: FontWeight.w700, color: Palette.paperInk),
          ),
        ),
        Text(title, style: headFont(21, color: Palette.paperInk)),
        ...children,
      ],
    ),
  );
}

/// Dana odczytana z dokumentu. `expected` jest wtedy, gdy powinno być co innego.
typedef Reading = ({String label, String value, String? expected});

class PaperReadings extends StatelessWidget {
  const PaperReadings(this.readings, {super.key});

  final List<Reading> readings;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      for (final reading in readings)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: reading.expected == null ? null : Palette.paperBad,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                reading.label,
                style: bodyFont(17, color: reading.expected == null ? Palette.paperMuted : Palette.paperBadInk),
              ),
              Text(
                reading.value,
                style: bodyFont(
                  17,
                  weight: FontWeight.w700,
                  color: reading.expected == null ? Palette.paperInk : Palette.paperBadInk,
                ),
              ),
            ],
          ),
        ),
      const SizedBox(height: 6),
      Row(
        spacing: 8,
        children: [
          const MockIcon(MockIcons.yes, size: 18, color: Palette.paperMuted),
          Expanded(
            child: Text('Dane odczytał system', style: bodyFont(15, color: Palette.paperMuted)),
          ),
        ],
      ),
    ],
  );
}

/// Punkt aktu. Nowe punkty, dopisane po rozmowie, mają kolorowe tło.
typedef DeedPoint = ({String title, String text, bool isNew});

class DeedPoints extends StatelessWidget {
  const DeedPoints(this.points, {super.key});

  final List<DeedPoint> points;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      for (final (index, point) in points.indexed)
        Container(
          padding: point.isNew ? const EdgeInsets.all(10) : EdgeInsets.zero,
          decoration: BoxDecoration(
            color: point.isNew ? Palette.paperNew : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 42,
                child: Text(
                  '§ ${index + 1}',
                  style: bodyFont(17, weight: FontWeight.w700, color: Palette.paperGo),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      point.title,
                      style: bodyFont(17, weight: FontWeight.w700, color: Palette.paperInk),
                    ),
                    Text(point.text, style: bodyFont(17, color: Palette.paperInk)),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// Miejsce, w którym dokumentu jeszcze nie ma.
class MissingPaper extends StatelessWidget {
  const MissingPaper(this.state, {super.key});

  final SheetState state;

  @override
  Widget build(BuildContext context) => DashedBox(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        spacing: 14,
        children: [
          SheetMark(state, width: 74),
          Text('To miejsce czeka na dokument.', textAlign: TextAlign.center, style: context.type.body),
        ],
      ),
    ),
  );
}
