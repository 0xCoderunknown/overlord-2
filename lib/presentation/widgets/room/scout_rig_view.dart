import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 5-part modular sprite rig sliced from [assetPath]
/// (Head, Torso, Back Arm, Front Arm + Weapon, Split Legs) with idle breathing, walk stride & hit flinch.
class ScoutRigView extends StatefulWidget {
  final String assetPath;
  final double width;
  final double height;
  final bool isShaking;
  final bool isLyingOnGround;
  final bool isWalking;
  final Color? deathSparkColor;
  final Color? tintColor;

  const ScoutRigView({
    super.key,
    this.assetPath = 'assets/images/hero.png',
    this.width = 52,
    this.height = 62,
    this.isShaking = false,
    this.isLyingOnGround = false,
    this.isWalking = false,
    this.deathSparkColor,
    this.tintColor,
  });

  @override
  State<ScoutRigView> createState() => _ScoutRigViewState();
}

class _ScoutRigViewState extends State<ScoutRigView>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _walkController;
  late final AnimationController _deathController;
  ui.Image? _heroImage;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _walkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _deathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    if (widget.isWalking) _walkController.repeat();
    if (widget.isLyingOnGround) _deathController.value = 1.0;
    _loadHeroImage();
  }

  @override
  void didUpdateWidget(covariant ScoutRigView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isWalking && !oldWidget.isWalking) {
      _walkController.forward(from: 0.0);
      _walkController.repeat();
    } else if (!widget.isWalking && oldWidget.isWalking) {
      _walkController.stop();
      _walkController.value = 0.0;
    }
    if (widget.isLyingOnGround && !oldWidget.isLyingOnGround) {
      _deathController.forward(from: 0.0);
    } else if (!widget.isLyingOnGround && oldWidget.isLyingOnGround) {
      _deathController.value = 0.0;
    }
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
    _walkController.dispose();
    _deathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _idleController,
          _walkController,
          _deathController,
        ]),
        builder: (context, _) {
          final phase = widget.isLyingOnGround
              ? 0.0
              : sin(_idleController.value * 2 * pi);
          final stride = widget.isWalking && !widget.isLyingOnGround
              ? sin(_walkController.value * 2 * pi)
              : 0.0;
          return CustomPaint(
            painter: _ScoutRigPainter(
              image: _heroImage,
              breath: phase,
              stride: stride,
              deathProgress: widget.isLyingOnGround
                  ? Curves.easeOut.transform(_deathController.value)
                  : 0.0,
              deathSparkColor: widget.deathSparkColor,
              tintColor: widget.tintColor,
              isWalking: widget.isWalking && !widget.isLyingOnGround,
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
  final double stride;
  final double deathProgress;
  final Color? deathSparkColor;
  final Color? tintColor;
  final bool isWalking;
  final bool isHit;

  _ScoutRigPainter({
    required this.image,
    required this.breath,
    required this.stride,
    required this.deathProgress,
    required this.deathSparkColor,
    this.tintColor,
    required this.isWalking,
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

    final bobY = isWalking ? -stride.abs() * 3.0 : breath * 1.4;
    final armSwing = isWalking
        ? stride * 0.28
        : breath * 0.07 + (isHit ? -0.30 : 0.0);
    final torsoTilt = isHit ? -0.12 : (isWalking ? 0.09 : breath * 0.02);
    final collapseSink = deathProgress * dh * 0.28;
    final collapseTilt = -deathProgress * 1.15;
    final paint = Paint()..filterQuality = FilterQuality.none;
    if (tintColor != null) {
      paint.colorFilter = ColorFilter.mode(tintColor!, BlendMode.modulate);
    }

    // 1. Legs (split swing when walking, buckled when collapsing, planted when idle)
    if (isWalking) {
      final legAngle = stride * 0.34;
      // Back leg
      canvas.save();
      canvas.translate(dw * 0.36, dh * 0.60 + bobY * 0.4);
      canvas.rotate(-legAngle);
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, ih * 0.60, iw * 0.50, ih * 0.40),
        Rect.fromLTWH(-dw * 0.36, 0, dw * 0.50, dh * 0.40),
        paint,
      );
      canvas.restore();

      // Front leg
      canvas.save();
      canvas.translate(dw * 0.62, dh * 0.60 + bobY * 0.4);
      canvas.rotate(legAngle);
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(iw * 0.50, ih * 0.60, iw * 0.50, ih * 0.40),
        Rect.fromLTWH(-dw * 0.12, 0, dw * 0.50, dh * 0.40),
        paint,
      );
      canvas.restore();
    } else {
      canvas.save();
      canvas.translate(0, dh * 0.60 + deathProgress * dh * 0.18);
      canvas.scale(1.0, 1.0 - deathProgress * 0.45);
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, ih * 0.60, iw, ih * 0.40),
        Rect.fromLTWH(0, 0, dw, dh * 0.40),
        paint,
      );
      canvas.restore();
    }

    // 2. Back Arm
    canvas.save();
    canvas.translate(
      dw * 0.25 - deathProgress * 6.0,
      dh * 0.34 + bobY + collapseSink,
    );
    canvas.rotate(-armSwing * 0.8 + collapseTilt * 0.7);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, ih * 0.28, iw * 0.32, ih * 0.34),
      Rect.fromLTWH(-dw * 0.25, -dh * 0.06, dw * 0.32, dh * 0.34),
      paint,
    );
    canvas.restore();

    // 3. Torso
    canvas.save();
    canvas.translate(dw * 0.50, dh * 0.46 + bobY + collapseSink);
    canvas.rotate(torsoTilt + collapseTilt);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(iw * 0.20, ih * 0.28, iw * 0.60, ih * 0.36),
      Rect.fromLTWH(-dw * 0.30, -dh * 0.18, dw * 0.60, dh * 0.36),
      paint,
    );
    canvas.restore();

    // 4. Head
    canvas.save();
    canvas.translate(
      dw * 0.50 - deathProgress * 10.0,
      dh * 0.24 + bobY * 1.15 + collapseSink * 1.35,
    );
    canvas.rotate(torsoTilt * 1.1 + collapseTilt * 1.1);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, iw, ih * 0.32),
      Rect.fromLTWH(-dw * 0.50, -dh * 0.24, dw, dh * 0.32),
      paint,
    );
    canvas.restore();

    // 5. Front Arm + Weapon (drops onto floor rail)
    canvas.save();
    canvas.translate(
      dw * 0.60 + deathProgress * 4.0,
      dh * 0.34 + bobY + collapseSink * 1.15,
    );
    canvas.rotate(armSwing + deathProgress * 0.75);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(iw * 0.54, ih * 0.26, iw * 0.46, ih * 0.38),
      Rect.fromLTWH(-dw * 0.06, -dh * 0.08, dw * 0.46, dh * 0.38),
      paint,
    );
    canvas.restore();

    // 6. Archetype Death Spark / Impact Particles
    if (deathProgress > 0 && deathProgress < 0.95 && deathSparkColor != null) {
      final sparkAlpha = (1.0 - deathProgress).clamp(0.0, 1.0);
      final sparkPaint = Paint()
        ..color = deathSparkColor!.withValues(alpha: sparkAlpha);
      for (int i = 0; i < 8; i++) {
        final angle = (i * pi / 4) + 0.3;
        final dist = 8.0 + deathProgress * 28.0;
        final sx = dw * 0.5 + cos(angle) * dist;
        final sy = dh * 0.55 + sin(angle) * dist * 0.7;
        canvas.drawRect(Rect.fromCenter(center: Offset(sx, sy), width: 3, height: 3), sparkPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScoutRigPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.breath != breath ||
      oldDelegate.stride != stride ||
      oldDelegate.deathProgress != deathProgress ||
      oldDelegate.deathSparkColor != deathSparkColor ||
      oldDelegate.tintColor != tintColor ||
      oldDelegate.isWalking != isWalking ||
      oldDelegate.isHit != isHit;
}
