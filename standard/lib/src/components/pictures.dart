import 'package:flutter/widgets.dart';

import '../theme/drawing.dart';
import '../theme/mock_icon.dart';
import '../theme/mock_theme.dart';
import '../theme/palette.dart';
import 'buttons.dart';
import 'dashed_box.dart';

/// Rysunek, który udaje zdjęcie, z podpisem na dole.
class PictureCard extends StatelessWidget {
  const PictureCard(this.drawing, {this.caption = 'Przykład', super.key});

  final Drawing drawing;
  final String caption;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: AspectRatio(
      aspectRatio: drawing.width / drawing.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DrawingView(drawing),
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: Palette.paper, borderRadius: BorderRadius.circular(8)),
              child: Text(
                caption,
                style: bodyFont(14, weight: FontWeight.w600, color: Palette.paperInk, height: 1.3),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Miejsce na zdjęcie. Naciśnięcie wstawia przykład, a drugie go usuwa.
class PhotoSlot extends StatelessWidget {
  const PhotoSlot({
    required this.drawing,
    required this.isTaken,
    required this.onPressed,
    this.label = 'Dodaj zdjęcie',
    super.key,
  });

  final Drawing drawing;
  final bool isTaken;
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    isSelected: isTaken,
    child: isTaken
        ? PictureCard(drawing, caption: 'Przykład. Usuń')
        : DashedBox(
            child: SizedBox(
              height: 84,
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  const MockIcon(MockIcons.camera, size: 30),
                  Flexible(
                    child: Text(label, textAlign: TextAlign.center, style: context.type.strong),
                  ),
                ],
              ),
            ),
          ),
  );
}

/// Zdjęcia obok siebie, najwyżej po dwa w rzędzie.
class PictureGrid extends StatelessWidget {
  const PictureGrid(this.pictures, {super.key});

  final List<Widget> pictures;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - _gap) / 2;
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [for (final picture in pictures) SizedBox(width: width, child: picture)],
      );
    },
  );
}
