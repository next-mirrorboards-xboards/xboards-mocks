import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'mock_theme.dart';

enum MockIcons {
  home('<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1z"/><path d="M10 20v-6h4v6"/>'),
  cases(
    '<path d="M3.5 7a1.5 1.5 0 0 1 1.5-1.5h4l2 2.5h8a1.5 1.5 0 0 1 1.5 1.5V18a1.5 1.5 0 0 1-1.5 1.5H5A1.5 1.5 0 0 1 3.5 18z"/>',
  ),
  clock('<circle cx="12" cy="12" r="8.5"/><path d="M12 7v5.5l3.5 2"/>'),
  paper('<path d="M6 3h8l4 4v14H6z"/><path d="M9.5 11h5M9.5 15h5"/>'),
  money('<rect x="3" y="6" width="18" height="13" rx="3"/><path d="M15 12.5h6M3 9.5h18"/>'),
  plus('<path d="M12 5v14M5 12h14"/>'),
  back('<path d="M15 5l-7 7 7 7"/>'),
  next('<path d="M9 5l7 7-7 7"/>'),
  down('<path d="M5 9l7 7 7-7"/>'),
  yes('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
  camera('<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>'),
  phone('<path d="M6 3h3l2 5-2.5 1.7a12 12 0 0 0 5.8 5.8L16 13l5 2v3a3 3 0 0 1-3 3A15 15 0 0 1 3 6a3 3 0 0 1 3-3z"/>');

  const MockIcons(this.body);

  final String body;
}

class MockIcon extends StatelessWidget {
  const MockIcon(this.icon, {this.size = 24, this.color, this.stroke = 1.9, super.key});

  final MockIcons icon;
  final double size;
  final Color? color;
  final double stroke;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="$stroke" '
    'stroke-linecap="round" stroke-linejoin="round">${icon.body}</svg>',
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color ?? context.palette.ink, BlendMode.srcIn),
    excludeFromSemantics: true,
  );
}
