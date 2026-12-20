import 'package:material_ui/material_ui.dart';

/// Crisp 16x16 pixel-art item sprites for utility and Bunker material items
/// that do not have dedicated PNG assets.
class PixelItemIcon extends StatelessWidget {
  final String type;
  final Color color;
  final double size;

  const PixelItemIcon({
    super.key,
    required this.type,
    required this.color,
    this.size = 36,
  });

  static bool supports(String? type) =>
      type == 'psycho' ||
      type == 'vodka' ||
      type == 'buffout' ||
      type == 'stealth' ||
      type == 'key' ||
      type == 'lockpick' ||
      type == 'material' ||
      type == 'burial';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PixelItemPainter(type: type, accent: color),
      ),
    );
  }
}

class _PixelItemPainter extends CustomPainter {
  final String type;
  final Color accent;

  const _PixelItemPainter({required this.type, required this.accent});

  // 16x16 ASCII sprites: '.' = empty, '#' = accent, 'W' = highlight, 'D' = dark/metal
  static const Map<String, List<String>> _sprites = {
    'psycho': [
      '.............WW.',
      '............WW..',
      '...........DD...',
      '..........DD....',
      '........WWWW....',
      '.......W####W...',
      '......W######W..',
      '.....W####WW#W..',
      '....W####W..W...',
      '...W####W.......',
      '..W####W........',
      '..W###W.........',
      '.DDWW...........',
      'DD..............',
      '................',
      '................',
    ],
    'vodka': [
      '......WWWW......',
      '......D##D......',
      '......D##D......',
      '......D##D......',
      '.....D####D.....',
      '....D######D....',
      '....D#WWWW#D....',
      '....D#W##W#D....',
      '....D#WWWW#D....',
      '....D######D....',
      '....D######D....',
      '....D######D....',
      '....D######D....',
      '.....DDDDDD.....',
      '................',
      '................',
    ],
    'buffout': [
      '................',
      '....WWWWWWWW....',
      '...W########W...',
      '...W#WWWWWW#W...',
      '...W#W####W#W...',
      '...W#W####W#W...',
      '...W#WWWWWW#W...',
      '...W########W...',
      '...W#DDDDDD#W...',
      '...W#D####D#W...',
      '...W#DDDDDD#W...',
      '...W########W...',
      '....WWWWWWWW....',
      '................',
      '................',
      '................',
    ],
    'stealth': [
      '................',
      '....DDDDDDDD....',
      '...D########D...',
      '..D##########D..',
      '..D#WWWWWWWW#D..',
      '..D#WDDDDDDW#D..',
      '..D#WD####DW#D..',
      '..D#WD#WW#DW#D..',
      '..D#WD####DW#D..',
      '..D#WDDDDDDW#D..',
      '..D#WWWWWWWW#D..',
      '..D##DD##DD##D..',
      '...D########D...',
      '....DDDDDDDD....',
      '................',
      '................',
    ],
    'key': [
      '................',
      '....WWWW........',
      '...W####W.......',
      '..W#W..W#W......',
      '..W#W..W#W......',
      '...W####W.......',
      '....WWWW........',
      '.....##.........',
      '.....##.........',
      '.....#####......',
      '.....##.........',
      '.....####.......',
      '.....##.........',
      '................',
      '................',
      '................',
    ],
    'lockpick': [
      '................',
      '...........WWW..',
      '..........W###..',
      '.........W##....',
      '........W##.....',
      '.......W##......',
      '......W##.......',
      '.....W##........',
      '....W##.........',
      '...W##..........',
      '..W##...........',
      '.W##............',
      '.DD.............',
      '................',
      '................',
      '................',
    ],
    'material': [
      '......WWWW......',
      '......D##D......',
      '......D##D......',
      '.....D####D.....',
      '....D######D....',
      '...D########D...',
      '..D##WWWWWW##D..',
      '..D#W######W#D..',
      '..D##########D..',
      '..D##########D..',
      '...D########D...',
      '....DDDDDDDD....',
      '................',
      '................',
      '................',
      '................',
    ],
    'burial': [
      '................',
      '....WWWWWWWW....',
      '...W########W...',
      '..W##########W..',
      '..W##WWWWWW##W..',
      '..W##########W..',
      '..W##WWWWWW##W..',
      '..W##########W..',
      '..W##WWWWWW##W..',
      '..W##########W..',
      '..W##########W..',
      '...W########W...',
      '....WWWWWWWW....',
      '................',
      '................',
      '................',
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final grid = _sprites[type];
    if (grid == null) return;

    final cellW = size.width / 16.0;
    final cellH = size.height / 16.0;

    final accentPaint = Paint()..color = accent;
    final highlightPaint = Paint()
      ..color = Color.lerp(accent, const Color(0xFFFFFFFF), 0.45)!;
    final darkPaint = Paint()
      ..color = Color.lerp(accent, const Color(0xFF0A0E0A), 0.55)!;

    for (int y = 0; y < grid.length; y++) {
      final row = grid[y];
      for (int x = 0; x < row.length; x++) {
        final ch = row[x];
        if (ch == '.') continue;
        final paint = ch == '#'
            ? accentPaint
            : (ch == 'W' ? highlightPaint : darkPaint);
        canvas.drawRect(
          Rect.fromLTWH(x * cellW, y * cellH, cellW + 0.3, cellH + 0.3),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelItemPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.accent != accent;
}
