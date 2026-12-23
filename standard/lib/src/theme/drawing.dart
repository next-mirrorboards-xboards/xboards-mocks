import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'mock_theme.dart';
import 'palette.dart';

/// Rysunek w zapisie SVG. Kolory motywu wstawia się jako `{nazwa}` z [Palette.scene].
class Drawing {
  const Drawing(this.width, this.height, this.body);

  final double width;
  final double height;
  final String body;

  String svgIn(Palette palette) {
    final painted = body.replaceAllMapped(RegExp(r'\{([a-z-]+)\}'), (match) => palette.scene[match[1]]!);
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
  Widget build(BuildContext context) => SvgPicture.string(
    drawing.svgIn(context.palette),
    height: height,
    width: double.infinity,
    fit: fit,
    alignment: Alignment.bottomCenter,
    excludeFromSemantics: true,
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
