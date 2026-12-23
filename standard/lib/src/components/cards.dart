import 'package:flutter/widgets.dart';

import '../theme/drawing.dart';
import '../theme/mock_icon.dart';
import '../theme/mock_theme.dart';
import 'buttons.dart';
import 'dashed_box.dart';
import 'rows.dart';

enum TaskTone { normal, next, urgent }

/// Rzecz, która na kogoś czeka.
class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.title,
    required this.onPressed,
    this.place,
    this.text,
    this.tag,
    this.tone = TaskTone.normal,
    super.key,
  });

  final String title;
  final String? place;
  final String? text;
  final String? tag;
  final TaskTone tone;
  final VoidCallback onPressed;

  /// Ta sama karta, która najpierw przechodzi na swoją tablicę.
  TaskCard openedWith(VoidCallback open) =>
      TaskCard(title: title, place: place, text: text, tag: tag, tone: tone, onPressed: open);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isUrgent = tone == TaskTone.urgent;

    return Pressable(
      onPressed: onPressed,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUrgent ? palette.badSoft : palette.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: palette.lift,
          gradient: tone == TaskTone.next
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: const [0.4, 1],
                  colors: [palette.soft, Color.lerp(palette.soft, palette.sun, 0.32)!],
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: context.type.cardTitle.copyWith(color: isUrgent ? palette.bad : palette.ink),
                  ),
                ),
                if (tag case final tag?) Tag(tag),
              ],
            ),
            if (place case final place?)
              Text(
                place,
                style: bodyFont(16, weight: FontWeight.w600, color: palette.ink),
              ),
            if (text case final text?) Text(text, style: context.type.small),
          ],
        ),
      ),
    );
  }
}

/// Krótka informacja na kolorowym tle. Czerwone tło znaczy, że trzeba uważać.
class Note extends StatelessWidget {
  const Note(this.text, {this.isWarning = false, super.key});

  final String text;
  final bool isWarning;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    decoration: BoxDecoration(
      color: isWarning ? context.palette.badSoft : context.palette.info,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(text, style: context.type.note),
  );
}

/// Zwykłe zdanie na ekranie.
class Paragraph extends StatelessWidget {
  const Paragraph(this.text, {this.isMuted = false, super.key});

  final String text;
  final bool isMuted;

  @override
  Widget build(BuildContext context) => Text(text, style: isMuted ? context.type.muted : context.type.body);
}

/// Duża liczba z podpisem.
class BigNumber extends StatelessWidget {
  const BigNumber(this.number, this.text, {super.key});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.end,
    spacing: 10,
    children: [
      Text(number, style: context.type.bigNumber),
      Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(text, style: context.type.body),
      ),
    ],
  );
}

/// Najważniejsza rzecz na ekranie: podpis, duże słowa i zdanie pod nimi. Może mieć nad sobą rysunek.
class KeyCard extends StatelessWidget {
  const KeyCard({required this.label, required this.value, this.text, this.drawing, super.key});

  final String label;
  final String value;
  final String? text;
  final Drawing? drawing;

  @override
  Widget build(BuildContext context) {
    final isCentered = drawing != null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: context.palette.lift,
      ),
      child: Column(
        crossAxisAlignment: isCentered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (drawing case final drawing?) DrawingView(drawing, height: 96, fit: BoxFit.contain),
          Text(label, style: context.type.body),
          Text(
            value,
            textAlign: isCentered ? TextAlign.center : TextAlign.start,
            style: headFont(value.length > 14 ? 27 : 40, color: context.palette.ink),
          ),
          if (text case final text?)
            Text(text, textAlign: isCentered ? TextAlign.center : TextAlign.start, style: context.type.muted),
        ],
      ),
    );
  }
}

/// Przykłady tego, co zrobią inni. To część makiety, więc wygląda inaczej niż aplikacja.
class ExampleChoices extends StatelessWidget {
  const ExampleChoices(this.examples, {super.key});

  final List<(String label, VoidCallback run)> examples;

  @override
  Widget build(BuildContext context) => DashedBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text('Co dalej? Wybierz przykład', style: headFont(18, color: context.palette.ink)),
        for (final (label, run) in examples)
          Pressable(
            onPressed: run,
            radius: 18,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: context.palette.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.palette.edge.withValues(alpha: 0.48)),
              ),
              child: Text(label, style: context.type.value),
            ),
          ),
      ],
    ),
  );
}

/// Czyjeś słowa.
class Remark extends StatelessWidget {
  const Remark({required this.author, required this.text, this.isOwn = false, super.key});

  final String author;
  final String text;

  /// Słowa osoby, która patrzy, stoją z prawej.
  final bool isOwn;

  @override
  Widget build(BuildContext context) => Align(
    alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isOwn ? context.palette.linen : context.palette.soft,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomRight: Radius.circular(isOwn ? 5 : 18),
          bottomLeft: Radius.circular(isOwn ? 18 : 5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(author, style: context.type.tag),
          Text(text, style: context.type.body),
        ],
      ),
    ),
  );
}

/// Numer, pod który można zadzwonić.
class PhoneCard extends StatelessWidget {
  const PhoneCard({required this.name, required this.number, super.key});

  final String name;
  final String number;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(color: context.palette.linen, borderRadius: BorderRadius.circular(22)),
    child: Row(
      spacing: 14,
      children: [
        const MockIcon(MockIcons.phone, size: 28),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.type.tag),
              Text(number, style: headFont(25, color: context.palette.ink)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Miejsce na zdjęcie z telefonu.
class CameraBox extends StatelessWidget {
  const CameraBox(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => DashedBox(
    child: SizedBox(
      height: 178,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          Container(
            width: 62,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: context.palette.linen, shape: BoxShape.circle),
            child: const MockIcon(MockIcons.camera, size: 32),
          ),
          Flexible(
            child: Text(text, textAlign: TextAlign.center, style: context.type.body),
          ),
        ],
      ),
    ),
  );
}
