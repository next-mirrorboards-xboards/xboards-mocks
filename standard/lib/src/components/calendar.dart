import 'package:flutter/widgets.dart';

import '../formats.dart';
import '../theme/mock_icon.dart';
import '../theme/mock_theme.dart';

/// Kartka z kalendarza.
class CalendarLeaf extends StatelessWidget {
  const CalendarLeaf(this.day, {this.isUrgent = false, this.isFlat = false, super.key});

  /// Brak dnia znaczy: jak najszybciej.
  final DateTime? day;
  final bool isUrgent;
  final bool isFlat;

  static const width = 92.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final day = this.day;
    final edge = isUrgent ? palette.bad : (isFlat ? palette.go : palette.linenDeep);

    return Container(
      width: width,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), boxShadow: isFlat ? null : palette.lift),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(3, 11, 3, 9),
          decoration: BoxDecoration(
            color: isFlat ? palette.soft : palette.card,
            border: Border(top: BorderSide(color: edge, width: 9)),
          ),
          child: Column(
            children: [
              Text(day == null ? '!' : '${day.day}', style: headFont(34, color: palette.ink)),
              Text(
                day == null ? 'jak najszybciej' : '${monthOf(day)}\n${weekdayOf(day)}',
                textAlign: TextAlign.center,
                style: bodyFont(13.5, color: palette.ink, height: 1.25),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dzień i to, co się w nim dzieje.
typedef TimelineDay = ({DateTime? day, bool isUrgent, Widget child});

/// Kartki z kalendarza na jednej osi.
class DayTimeline extends StatelessWidget {
  const DayTimeline(this.days, {super.key});

  final List<TimelineDay> days;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: CalendarLeaf.width / 2 - 2,
        top: 8,
        bottom: 0,
        child: Container(width: 4, color: context.palette.linenDeep),
      ),
      Column(
        spacing: 22,
        children: [
          for (final (:day, :isUrgent, :child) in days)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                CalendarLeaf(day, isUrgent: isUrgent),
                Expanded(child: child),
              ],
            ),
        ],
      ),
    ],
  );
}

/// Umówione spotkanie.
class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    required this.day,
    required this.title,
    required this.place,
    this.note,
    this.action,
    super.key,
  });

  final DateTime day;
  final String title;
  final String place;
  final String? note;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(22),
      boxShadow: context.palette.lift,
    ),
    child: Column(
      spacing: 14,
      children: [
        Row(
          spacing: 16,
          children: [
            CalendarLeaf(day, isFlat: true),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(title, style: headFont(21, color: context.palette.ink)),
                  Text(place, style: context.type.body),
                  if (note case final note?) Text(note, style: context.type.small),
                ],
              ),
            ),
          ],
        ),
        ?action,
      ],
    ),
  );
}

/// Zmiana dnia: z którego na który.
class DayChange extends StatelessWidget {
  const DayChange({required this.from, required this.to, super.key});

  final DateTime from;
  final DateTime to;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(child: _side(context, 'Teraz', from, context.palette.card)),
      const MockIcon(MockIcons.next),
      Expanded(child: _side(context, 'Prośba', to, context.palette.sun)),
    ],
  );

  Widget _side(BuildContext context, String label, DateTime day, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22), boxShadow: context.palette.lift),
    child: Column(
      spacing: 4,
      children: [
        Text(label, style: bodyFont(14, color: context.palette.ink)),
        Text(
          longDay(day),
          textAlign: TextAlign.center,
          style: headFont(22, color: context.palette.ink),
        ),
        Text(weekdayOf(day), style: bodyFont(14, color: context.palette.ink)),
      ],
    ),
  );
}
