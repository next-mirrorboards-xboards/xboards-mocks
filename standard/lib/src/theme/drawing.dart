import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'mock_theme.dart';
import 'palette.dart';

/// Napis na rysunku, wyśrodkowany w punkcie.
typedef DrawingLabel = ({double x, double y, String text, double size});

/// Rysunek w zapisie SVG. Kolory motywu wstawia się jako `{nazwa}` z [Palette.scene],
/// a kolor tylko dla tego rysunku jako `{#jasny/#ciemny}`.
class Drawing {
  const Drawing(this.width, this.height, this.body, {this.labels = const []});

  final double width;
  final double height;
  final String body;

  /// Napisy rysuje Flutter, bo krój pisma makiety nie działa wewnątrz SVG.
  final List<DrawingLabel> labels;

  static final _themeColor = RegExp(r'\{([a-z-]+)\}');
  static final _ownColor = RegExp(r'\{(#[0-9a-f]+)/(#[0-9a-f]+)\}');

  String svgIn(Palette palette) {
    final painted = body
        .replaceAllMapped(_ownColor, (match) => match[palette.isDark ? 2 : 1]!)
        .replaceAllMapped(_themeColor, (match) => palette.scene[match[1]]!);
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $width $height">$painted</svg>';
  }
}

/// Rysunek jest ozdobą, więc czytnik ekranu go pomija. Nadmiar obcina u góry i po bokach.
class DrawingView extends StatelessWidget {
  const DrawingView(this.drawing, {this.height, this.fit = BoxFit.cover, super.key});

  final Drawing drawing;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: FittedBox(
        fit: fit,
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: drawing.width,
          height: drawing.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SvgPicture.string(drawing.svgIn(context.palette), width: drawing.width, height: drawing.height),
              for (final label in drawing.labels)
                Positioned(
                  left: label.x,
                  top: label.y,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, -0.5),
                    child: Text(
                      label.text,
                      textScaler: TextScaler.noScaling,
                      style: headFont(label.size, color: context.palette.ink),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Akt na biurku. Pieczęć ma tylko wtedy, gdy wiadomość jest dobra.
Drawing messageScene({required bool isGood}) {
  const seal =
      '<path d="M186 150l-10 40 16-9 12 14 8-44z" fill="{go}"/><circle cx="198" cy="146" r="26" fill="{go}"/>'
      '<path d="M186 147l9 9 16-18" fill="none" stroke="{go-ink}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>';
  const signature =
      '<path d="M112 160q12-14 20 0t22-2 16 2" fill="none" stroke="{ink}" stroke-width="4" stroke-linecap="round"/>';

  return Drawing(320, 210, '''
<rect y="186" width="320" height="24" fill="{sun-deep}"/><ellipse cx="164" cy="190" rx="92" ry="5" fill="{wood}" opacity=".34"/>
<path d="M104 26h118l20 20v144H104z" fill="{linen-deep}"/><path d="M92 16h118l20 20v152H92z" fill="{sheet}"/><path d="M210 16v20h20z" fill="{linen}"/>
<path d="M112 46h70M112 62h94" stroke="{linen-deep}" stroke-width="7" stroke-linecap="round"/>
<path d="M112 84h96M112 98h84M112 112h92M112 126h52" stroke="{linen}" stroke-width="6" stroke-linecap="round"/>
${isGood ? seal : signature}''');
}
