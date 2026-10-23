import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Lucide icon shapes used by the web cabinet (lucide-react), so mobile
/// screens draw the very same glyphs. Bodies are copied from the 24×24 icon
/// nodes; add more from `lucide-react/dist/esm/icons/*.mjs` when needed.
abstract final class Lucide {
  static const network =
      '<rect x="16" y="16" width="6" height="6" rx="1"/><rect x="2" y="16" width="6" height="6" rx="1"/><rect x="9" y="2" width="6" height="6" rx="1"/><path d="M5 16v-3a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v3"/><path d="M12 12V8"/>';
  static const listTree =
      '<path d="M8 5h13"/><path d="M13 12h8"/><path d="M13 19h8"/><path d="M3 10a2 2 0 0 0 2 2h3"/><path d="M3 5v12a2 2 0 0 0 2 2h3"/>';
  static const rotateCcw =
      '<path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/>';
  static const search =
      '<path d="m21 21-4.34-4.34"/><circle cx="11" cy="11" r="8"/>';
  static const x = '<path d="M18 6 6 18"/><path d="m6 6 12 12"/>';
  static const minus = '<path d="M5 12h14"/>';
  static const plus = '<path d="M5 12h14"/><path d="M12 5v14"/>';
  static const locateFixed =
      '<line x1="2" x2="5" y1="12" y2="12"/><line x1="19" x2="22" y1="12" y2="12"/><line x1="12" x2="12" y1="2" y2="5"/><line x1="12" x2="12" y1="19" y2="22"/><circle cx="12" cy="12" r="7"/><circle cx="12" cy="12" r="3"/>';
  static const info =
      '<circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/>';
  static const chevronDown = '<path d="m6 9 6 6 6-6"/>';
  static const chevronRight = '<path d="m9 18 6-6-6-6"/>';
  static const userRound =
      '<circle cx="12" cy="8" r="5"/><path d="M20 21a8 8 0 0 0-16 0"/>';
}

class LucideIcon extends StatelessWidget {
  const LucideIcon(this.body,
      {super.key, this.size = 24, this.strokeWidth = 2, required this.color});
  final String body;
  final double size, strokeWidth;
  final Color color;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
        'stroke="currentColor" stroke-width="$strokeWidth" stroke-linecap="round" '
        'stroke-linejoin="round">$body</svg>',
        width: size,
        height: size,
        theme: SvgTheme(currentColor: color),
      );
}
