import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../theme/mock_theme.dart';

/// Ramka z przerywaną krawędzią: puste miejsce albo coś, co nie należy do aplikacji.
class DashedBox extends StatelessWidget {
  const DashedBox({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedBorder(context.palette.edge),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  static const _dash = 6.0;
  static const _gap = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(22)));

    for (final PathMetric edge in outline.computeMetrics()) {
      for (var from = 0.0; from < edge.length; from += _dash + _gap) {
        canvas.drawPath(edge.extractPath(from, from + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => color != oldDelegate.color;
}
