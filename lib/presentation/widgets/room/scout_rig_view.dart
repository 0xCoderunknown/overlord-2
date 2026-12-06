import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 5-part modular sprite rig sliced from [assetPath]
/// (Head, Torso, Back Arm, Front Arm + Weapon, Legs) with idle breathing & hit flinch.
class ScoutRigView extends StatefulWidget {
  final String assetPath;
  final double width;
  final double height;
  final bool isShaking;
  final bool isLyingOnGround;

  const ScoutRigView({
    super.key,
    this.assetPath = 'assets/images/hero.png',
    this.width = 52,
    this.height = 62,
    this.isShaking = false,
    this.isLyingOnGround = false,
  });

  @override
  State<ScoutRigView> createState() => _ScoutRigViewState();
}

class _ScoutRigViewState extends State<ScoutRigView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleController;
  ui.Image? _heroImage;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _loadHeroImage();
  }

  Future<void> _loadHeroImage() async {
    try {
      final data = await rootBundle.load(widget.assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      if (mounted) {
        setState(() => _heroImage = frame.image);
      }
    } catch (_) {
      // Fallback handled in painter if asset is unavailable
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _idleController,
        builder: (context, _) {
          final phase = widget.isLyingOnGround
              ? 0.0
              : sin(_idleController.value * 2 * pi);
          return CustomPaint(
            painter: _ScoutRigPainter(
              image: _heroImage,
              breath: phase,
              isHit: widget.isShaking,
            ),
          );
        },
      ),
    );
  }
}

class _ScoutRigPainter extends CustomPainter {
  final ui.Image? image;
  final double breath;
  final bool isHit;

  _ScoutRigPainter({
    required this.image,
    required this.breath,
    required this.isHit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final img = image;
    if (img == null) return;

    final iw = img.width.toDouble();
    final ih = img.height.toDouble();
    final dw = size.width;
    final dh = size.height;

    final bobY = breath * 1.4;
    final armSwing = breath * 0.07 + (isHit ? -0.30 : 0.0);
    final torsoTilt = isHit ? -0.12 : breath * 0.02;
    final paint = Paint()..filterQuality = FilterQuality.none;

    // 1. Legs (grounded, full width so wide stance isn't clipped)
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, ih * 0.60, iw, ih * 0.40),
      Rect.fromLTWH(0, dh * 0.60, dw, dh * 0.40),
      paint,
    );

    // 2. Back Arm
    canvas.save();
    canvas.translate(dw * 0.25, dh * 0.34 + bobY);
    canvas.rotate(-armSwing * 0.8);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, ih * 0.28, iw * 0.32, ih * 0.34),
      Rect.fromLTWH(-dw * 0.25, -dh * 0.06, dw * 0.32, dh * 0.34),
      paint,
    );
    canvas.restore();

    // 3. Torso
    canvas.save();
    canvas.translate(dw * 0.50, dh * 0.46 + bobY);
    canvas.rotate(torsoTilt);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(iw * 0.20, ih * 0.28, iw * 0.60, ih * 0.36),
      Rect.fromLTWH(-dw * 0.30, -dh * 0.18, dw * 0.60, dh * 0.36),
      paint,
    );
    canvas.restore();

    // 4. Head
    canvas.save();
    canvas.translate(dw * 0.50, dh * 0.24 + bobY * 1.15);
    canvas.rotate(torsoTilt * 1.1);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, iw, ih * 0.32),
      Rect.fromLTWH(-dw * 0.50, -dh * 0.24, dw, dh * 0.32),
      paint,
    );
    canvas.restore();

    // 5. Front Arm + Weapon
    canvas.save();
    canvas.translate(dw * 0.60, dh * 0.34 + bobY);
    canvas.rotate(armSwing);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(iw * 0.54, ih * 0.26, iw * 0.46, ih * 0.38),
      Rect.fromLTWH(-dw * 0.06, -dh * 0.08, dw * 0.46, dh * 0.38),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScoutRigPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.breath != breath ||
      oldDelegate.isHit != isHit;
}
