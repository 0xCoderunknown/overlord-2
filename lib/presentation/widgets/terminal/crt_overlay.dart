import 'package:material_ui/material_ui.dart';
import '../../../core/pixel_theme.dart';

/// Non-interactive Fallout-style CRT scanline, phosphor glow, and curved vignette overlay.
class CrtOverlay extends StatelessWidget {
  final Widget child;

  const CrtOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: PixelTheme.neonGreen.withValues(alpha: 0.12),
                    width: 1.5,
                  ),
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.15,
                    colors: [
                      PixelTheme.neonGreen.withValues(alpha: 0.025),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.22),
                    ],
                    stops: const [0.0, 0.72, 1.0],
                  ),
                ),
                child: const CustomPaint(painter: _CrtScanlinePainter()),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CrtScanlinePainter extends CustomPainter {
  const _CrtScanlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Fine phosphor scanlines (2.0px pitch) so high-DPI screens don't look striped
    final scanPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.085)
      ..strokeWidth = 0.7;

    for (double y = 0; y < size.height; y += 2.0) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), scanPaint);
    }

    // Subtle top-left CRT glass specular sheen
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.035),
          Colors.transparent,
        ],
        stops: const [0.0, 0.38],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sheenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
