import 'package:flutter/widgets.dart';
import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';

import 'registry.dart';

/// Lista wszystkich tablic.
class Gallery extends StatelessWidget {
  const Gallery({super.key});

  static const _width = 1000.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: sunDecoration(context.palette.sun, context.palette.sunLight),
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _width),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Tablice', style: headFont(44, color: context.palette.ink)),
                  ),
                  Text(
                    'Na razie same makiety. Osoby, adresy i kwoty są przykładowe.',
                    style: bodyFont(18, color: context.palette.ink),
                  ),
                  const SizedBox(height: 16),
                  for (final board in boards) _BoardCard(board),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _BoardCard extends StatelessWidget {
  const _BoardCard(this.board);

  final BoardMock board;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Pressable(
      onPressed: () => Navigator.of(context).pushNamed('/${board.id}'),
      radius: 28,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(28),
          boxShadow: palette.lift,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: palette.sunLight,
              child: DrawingView(board.cover, height: 180, fit: BoxFit.contain),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(board.name, style: headFont(28, color: palette.ink)),
                  Text(board.description, style: context.type.lead),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
