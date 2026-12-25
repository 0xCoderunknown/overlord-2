import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../engine/bunker_manager.dart';
import '../../widgets/terminal/pixel_item_icon.dart';

/// Shared crisp icon widget for both `MARKET` cards and `GAMBLE` mystery reveals.
class TraderItemIcon extends StatelessWidget {
  final String? itemId;
  final Color color;
  final double size;

  const TraderItemIcon({
    super.key,
    required this.itemId,
    required this.color,
    this.size = 34,
  });

  @override
  Widget build(BuildContext context) {
    if (itemId == 'c_medkit') {
      return Image.asset(
        'assets/images/items/medkit.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none,
      );
    }
    if (itemId == null) {
      return CustomPaint(
        size: Size.square(size),
        painter: _BottleCapPainter(),
      );
    }
    final type = switch (itemId) {
      'c_psycho' => 'psycho',
      'c_vodka' => 'vodka',
      'c_buffout' => 'buffout',
      'c_stealthboy' => 'stealth',
      'c_key' => 'key',
      'c_lockpick' => 'lockpick',
      _ => null,
    };
    if (type != null && PixelItemIcon.supports(type)) {
      return PixelItemIcon(type: type, color: color, size: size);
    }
    return Icon(Icons.inventory_2, color: color, size: size * 0.85);
  }
}

/// Interactive sealed-crate mystery card with:
/// - Diagonal CRT hatching, corner L-brackets, and staggered `?` shimmer
/// - 3D Y-axis flip reveal (`Matrix4.rotationY`)
/// - Rarity-matched finish (dud micro-shake, rare brackets, jackpot gold glow)
class TraderMysteryCard extends StatefulWidget {
  final TraderShelfSlot slot;
  final int nextCost;
  final bool canFlip;
  final VoidCallback? onFlip;

  const TraderMysteryCard({
    super.key,
    required this.slot,
    required this.nextCost,
    required this.canFlip,
    this.onFlip,
  });

  @override
  State<TraderMysteryCard> createState() => _TraderMysteryCardState();
}

class _TraderMysteryCardState extends State<TraderMysteryCard>
    with TickerProviderStateMixin {
  late final AnimationController _flipCtrl;
  late final AnimationController _pulseCtrl;
  bool _showBack = true;

  Color get _rarityColor => switch (widget.slot.itemId) {
        'c_medkit' => PixelTheme.chestGold,
        'c_psycho' || 'c_vodka' || 'c_key' => PixelTheme.elevatorCyan,
        'c_lockpick' => PixelTheme.neonGreen,
        _ => AppTheme.grey,
      };

  String get _rarityTag => switch (widget.slot.itemId) {
        'c_medkit' => 'JACKPOT',
        'c_psycho' || 'c_vodka' || 'c_key' => 'RARE',
        'c_lockpick' => 'SUPPLY',
        _ => 'DUD',
      };

  String get _shortLabel {
    if (widget.slot.itemId == null) return '+${widget.slot.bonusCaps}C';
    return widget.slot.label.replaceFirst('+1 ', '');
  }

  @override
  void initState() {
    super.initState();
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat(reverse: true);
    _showBack = !widget.slot.revealed;
    if (widget.slot.revealed) {
      _flipCtrl.value = 1.0;
    }
    _flipCtrl.addListener(() {
      // Spin 1.5 turns (3 * pi): swap cleanly edge-on (eased >= 0.72) so the
      // revealed prize settles smoothly instead of snapping at the last frame.
      final eased = Curves.easeOutCubic.transform(_flipCtrl.value);
      final nowBack = eased < 0.72;
      if (nowBack != _showBack && mounted) {
        setState(() => _showBack = nowBack);
      }
    });
  }

  @override
  void didUpdateWidget(covariant TraderMysteryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.slot.revealed && !oldWidget.slot.revealed) {
      _flipCtrl.forward(from: 0.0);
    } else if (!widget.slot.revealed && oldWidget.slot.revealed) {
      _flipCtrl.reset();
      _showBack = true;
    }
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isJackpot = widget.slot.itemId == 'c_medkit';
    final isDud = widget.slot.itemId == null;

    return GestureDetector(
      onTap: widget.canFlip ? widget.onFlip : null,
      child: AnimatedBuilder(
        animation: Listenable.merge([_flipCtrl, _pulseCtrl]),
        builder: (context, _) {
          final t = Curves.easeOutCubic.transform(_flipCtrl.value);
          final angle = t * 3 * pi;
          final lift = 1.0 + sin(t * pi) * 0.08;
          final shakeX = (widget.slot.revealed && isDud && _flipCtrl.value > 0.85)
              ? sin((_flipCtrl.value - 0.85) / 0.15 * 2 * pi * 2) *
                  (1.0 - _flipCtrl.value) *
                  28.0
              : 0.0;
          final staggeredPulse =
              ((_pulseCtrl.value + widget.slot.index * 0.18) % 1.0);
          final glow = 0.5 + 0.5 * sin(staggeredPulse * 2 * pi);

          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0016)
            ..translateByDouble(shakeX, 0.0, 0.0, 1.0)
            ..scaleByDouble(lift, lift, 1.0, 1.0)
            ..rotateY(_showBack ? angle : angle - 3 * pi);

          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: _showBack
                ? _buildBackFace(glow)
                : _buildFrontFace(isJackpot: isJackpot, glow: glow),
          );
        },
      ),
    );
  }

  Widget _buildBackFace(double glow) {
    final borderColor = widget.canFlip
        ? PixelTheme.warningAmber.withValues(alpha: 0.55 + glow * 0.45)
        : PixelTheme.borderPixel;
    final glyphColor = widget.canFlip
        ? PixelTheme.chestGold.withValues(alpha: 0.72 + glow * 0.28)
        : PixelTheme.borderPixel;

    return CustomPaint(
      painter: _CardHatchPainter(
        accent: widget.canFlip ? PixelTheme.warningAmber : PixelTheme.borderPixel,
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: borderColor, width: 1.5),
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Text(
                '#0${widget.slot.index + 1}',
                style: AppTheme.retroText(
                  color: PixelTheme.textMuted.withValues(alpha: 0.7),
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: PixelTheme.roomVoid.withValues(alpha: 0.85),
                border: Border.all(
                  color: glyphColor.withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              child: Text(
                '?',
                style: AppTheme.retroText(
                  color: glyphColor,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 5),
              alignment: Alignment.center,
              color: widget.canFlip
                  ? PixelTheme.warningAmber.withValues(alpha: 0.16)
                  : PixelTheme.roomVoid,
              child: Text(
                '${widget.nextCost}C',
                style: AppTheme.retroText(
                  color: widget.canFlip
                      ? PixelTheme.warningAmber
                      : PixelTheme.borderPixel,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrontFace({required bool isJackpot, required double glow}) {
    final color = _rarityColor;
    final flashAlpha =
        (isJackpot ? (0.18 + glow * 0.12) : 0.12).clamp(0.0, 0.35);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgBlack,
        border: Border.all(
          color: color,
          width: isJackpot ? 2 : 1.5,
        ),
        boxShadow: isJackpot
            ? [
                BoxShadow(
                  color: PixelTheme.chestGold.withValues(alpha: 0.25 + glow * 0.2),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.85,
                colors: [
                  color.withValues(alpha: flashAlpha),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  color: color.withValues(alpha: 0.18),
                  alignment: Alignment.center,
                  child: Text(
                    _rarityTag,
                    style: AppTheme.retroText(
                      color: color,
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TraderItemIcon(
                  itemId: widget.slot.itemId,
                  color: color,
                  size: isJackpot ? 46 : 38,
                ),
                Text(
                  _shortLabel,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.retroText(
                    color: AppTheme.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardHatchPainter extends CustomPainter {
  final Color accent;

  const _CardHatchPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0A0C12);
    canvas.drawRect(Offset.zero & size, bg);

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final linePaint = Paint()
      ..color = accent.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;
    const step = 12.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        linePaint,
      );
    }

    // Crisp corner L-brackets
    final bracket = Paint()
      ..color = accent.withValues(alpha: 0.45)
      ..strokeWidth = 1.5;
    const b = 9.0;
    canvas.drawLine(const Offset(3, 3), const Offset(3 + b, 3), bracket);
    canvas.drawLine(const Offset(3, 3), const Offset(3, 3 + b), bracket);
    canvas.drawLine(
      Offset(size.width - 3, 3),
      Offset(size.width - 3 - b, 3),
      bracket,
    );
    canvas.drawLine(
      Offset(size.width - 3, 3),
      Offset(size.width - 3, 3 + b),
      bracket,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CardHatchPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

/// Crisp scalloped Vault bottle cap replacing the placeholder Bitcoin icon.
class _BottleCapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.shortestSide * 0.44;
    final innerR = outerR * 0.84;
    const teeth = 14;

    final path = Path();
    for (int i = 0; i < teeth * 2; i++) {
      final a = (i * pi) / teeth;
      final r = i.isEven ? outerR : innerR;
      final pt = Offset(center.dx + cos(a) * r, center.dy + sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    canvas.drawPath(path, Paint()..color = const Color(0xFFB33A2E));
    canvas.drawPath(
      path,
      Paint()
        ..color = PixelTheme.chestGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(
      center,
      innerR * 0.72,
      Paint()
        ..color = const Color(0xFF8C2A21)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      innerR * 0.68,
      Paint()
        ..color = PixelTheme.chestGold.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    // Simple center "C" notch
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'C',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: size.shortestSide * 0.34,
          fontWeight: FontWeight.bold,
          color: PixelTheme.chestGold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
