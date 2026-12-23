import 'package:flutter/widgets.dart';

import 'session/mock_page.dart';
import 'theme/drawing.dart';
import 'theme/mock_theme.dart';

BoxDecoration sunDecoration(Color sun, Color light) => BoxDecoration(
  gradient: RadialGradient(center: Alignment.topRight, radius: 1.3, stops: const [0, 0.62], colors: [light, sun]),
);

/// Żółty początek ekranu: tytuł, zdanie pod nim i rysunek.
class PageHero extends StatelessWidget {
  const PageHero(this.page, {required this.width, super.key});

  final MockPage page;
  final double width;

  // Ziemia z rysunku (16) i miejsce, na które zachodzi kartka z treścią (26).
  static const _ground = 42.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return DecoratedBox(
      decoration: sunDecoration(palette.sun, palette.sunLight),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _ground,
            child: ColoredBox(color: palette.sunDeep),
          ),
          Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              Semantics(header: true, child: Text(page.title, style: context.type.title)),
                              if (page.lead case final lead?)
                                Text(lead, style: bodyFont(18, color: palette.ink, height: 1.35)),
                            ],
                          ),
                        ),
                        if (page.initial case final initial?)
                          ExcludeSemantics(
                            child: Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: palette.card,
                                shape: BoxShape.circle,
                                boxShadow: palette.lift,
                              ),
                              child: Text(initial, style: headFont(20, color: palette.ink)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),
                child: DrawingView(page.drawing!, height: 148, fit: BoxFit.contain),
              ),
              const SizedBox(height: 26),
            ],
          ),
        ],
      ),
    );
  }
}

/// Jasna kartka z treścią, która zachodzi na żółte tło.
class ContentSheet extends StatelessWidget {
  const ContentSheet({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(0, -26),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: child,
    ),
  );
}
