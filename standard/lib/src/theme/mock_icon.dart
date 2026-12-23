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
  phone('<path d="M6 3h3l2 5-2.5 1.7a12 12 0 0 0 5.8 5.8L16 13l5 2v3a3 3 0 0 1-3 3A15 15 0 0 1 3 6a3 3 0 0 1 3-3z"/>'),
  lock('<rect x="5" y="11" width="14" height="9" rx="2.5"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>'),
  play('<path d="M8 5.5l10.5 6.5L8 18.5z" fill="currentColor"/>'),
  minus('<path d="M5 12h14"/>'),
  find('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>'),
  person('<circle cx="12" cy="8" r="3.8"/><path d="M4.5 20.5a7.5 7.5 0 0 1 15 0"/>'),
  people(
    '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0M16 5a3.5 3.5 0 0 1 0 6.5M18 14a6 6 0 0 1 3.5 6"/>',
  ),
  key('<circle cx="8" cy="8" r="4.5"/><path d="M11.5 11.5L20 20M16 16l2.5-2.5M18.5 18.5L20.5 16.5"/>'),
  decide('<path d="M4 5h16v11H11l-4 4v-4H4z"/><path d="M9 10.5l2 2 4-4"/>'),
  alert('<path d="M12 4l9 16H3z"/><path d="M12 10v4M12 17v.1"/>'),
  mic('<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11.5a6.5 6.5 0 0 0 13 0M12 18v3"/>'),
  list('<path d="M9 6h11M9 12h11M9 18h11"/><path d="M4 6h.1M4 12h.1M4 18h.1" stroke-width="3"/>'),
  tool(
    '<path d="M14.5 6.5a4 4 0 0 1 5-2.3l-2.7 2.7.4 2.4 2.4.3 2.3-2.5a4.5 4.5 0 0 1-6 5.2L8 20a2.3 2.3 0 0 1-3.5-3.3l8-7.2a4 4 0 0 1 2-3z" transform="translate(-1 0)"/>',
  ),
  crack('<rect x="4" y="4" width="16" height="16" rx="2"/><path d="M13 4l-3 5 4 3-4 4 1 4"/>'),
  bag('<path d="M5 8h14l1 12H4z"/><path d="M8.5 10V7a3.5 3.5 0 0 1 7 0v3"/>'),
  smoke('<path d="M3 16h13v4H3zM16 16h4v4h-4M13 12c0-3 4-2.5 4-5.5M17 12c0-1.5 2.5-1.5 2.5-4"/>'),
  swap('<path d="M4 8h14M14 4l4 4-4 4M20 16H6M10 12l-4 4 4 4"/>'),
  walk('<circle cx="13" cy="4" r="2"/><path d="M10 21l2.5-6-2.5-3 1-5 4 3 3 1M11 7L7.5 9.5 7 13M12.5 15l3 2 1 4"/>'),
  bike(
    '<circle cx="6" cy="16" r="3.8"/><circle cx="18" cy="16" r="3.8"/><path d="M6 16l3.5-7H15l3 7M9.5 9l3 7H6M12.5 16L15 9l-1-3h3M8 6.5h3"/>',
  ),
  taxi(
    '<path d="M3 17v-4.5l2.5-1L8 7h8l2.5 4.5 2.5 1V17zM5.5 11.5h13M10 7V4.5h4V7"/><circle cx="7.5" cy="17" r="2"/><circle cx="16.5" cy="17" r="2"/>',
  ),
  take('<path d="M12 4v10M8 10l4 4 4-4M4 14v5h16v-5"/>'),
  shelf('<path d="M4 3v18M20 3v18M4 11h16M4 20h16M8 11V7h8v4M8 20v-4h8v4"/>'),
  seal('<circle cx="12" cy="9" r="5.5"/><path d="M8.5 13.5L7 21l5-2.5L17 21l-1.5-7.5M9.8 9l1.6 1.6L14.4 7.6"/>');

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
