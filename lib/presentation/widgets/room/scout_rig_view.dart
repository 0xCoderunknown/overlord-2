import 'dart:math';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'sprite_rig_engine.dart';

/// Articulated sprite rig powered by [SpriteRigCache], partitioning [assetPath]
/// into 6 pixel-disjoint layers (`backLeg`, `frontLeg`, `backArm`, `torso`,
/// `head`, `frontArm`) with idle breathing, walk stride, hit flinch & collapse.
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
  PartitionedRig? _rig;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _walkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _deathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    if (widget.isWalking) _walkController.repeat();
    if (widget.isLyingOnGround) _deathController.value = 1.0;
    _loadRig();
  }

  @override
  void didUpdateWidget(covariant ScoutRigView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.assetPath != oldWidget.assetPath) {
      _loadRig();
    }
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

  Future<void> _loadRig() async {
    try {
      final rig = await SpriteRigCache.load(widget.assetPath);
      if (mounted) {
        setState(() => _rig = rig);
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
              rig: _rig,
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
  final PartitionedRig? rig;
  final double breath;
  final double stride;
  final double deathProgress;
  final Color? deathSparkColor;
  final Color? tintColor;
  final bool isWalking;
  final bool isHit;

  _ScoutRigPainter({
    required this.rig,
    required this.breath,
    required this.stride,
    required this.deathProgress,
    required this.deathSparkColor,
    this.tintColor,
    required this.isWalking,
    required this.isHit,
  });

  void _drawPart(
    Canvas canvas,
    Size size,
    PartitionedRig loadedRig,
    RigPartId id,
    Paint paint, {
    Offset offset = Offset.zero,
    double angle = 0.0,
    double scaleY = 1.0,
  }) {
    final ui.Image? partImg = loadedRig.parts[id];
    if (partImg == null) return;

    final pivot = loadedRig.blueprint.pivotFor(id);
    final px = pivot.dx * size.width;
    final py = pivot.dy * size.height;

    canvas.save();
    canvas.translate(px + offset.dx, py + offset.dy);
    if (angle != 0.0) canvas.rotate(angle);
    if (scaleY != 1.0) canvas.scale(1.0, scaleY);
    canvas.drawImageRect(
      partImg,
      Rect.fromLTWH(0, 0, partImg.width.toDouble(), partImg.height.toDouble()),
      Rect.fromLTWH(-px, -py, size.width, size.height),
      paint,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final loadedRig = rig;
    if (loadedRig == null) return;

    final dw = size.width;
    final dh = size.height;
    final bobY = isWalking ? -stride.abs() * 2.5 : breath * 1.2;
    final armSwing = isWalking
        ? stride * 0.16
        : breath * 0.05 + (isHit ? -0.25 : 0.0);
    final torsoTilt = isHit ? -0.10 : (isWalking ? 0.06 : breath * 0.015);
    final collapseSink = deathProgress * dh * 0.28;
    final collapseTilt = -deathProgress * 1.15;

    final paint = Paint()..filterQuality = FilterQuality.none;
    if (tintColor != null) {
      paint.colorFilter = ColorFilter.mode(tintColor!, BlendMode.modulate);
    }

    // 1. Legs (disjoint backLeg & frontLeg)
    final legAngle = isWalking ? stride * 0.30 : 0.0;
    final legOffset = Offset(0, isWalking ? bobY * 0.35 : deathProgress * dh * 0.18);
    final legScaleY = isWalking ? 1.0 : 1.0 - deathProgress * 0.45;
    _drawPart(
      canvas,
      size,
      loadedRig,
      RigPartId.backLeg,
      paint,
      offset: legOffset,
      angle: -legAngle,
      scaleY: legScaleY,
    );
    _drawPart(
      canvas,
      size,
      loadedRig,
      RigPartId.frontLeg,
      paint,
      offset: legOffset,
      angle: legAngle,
      scaleY: legScaleY,
    );

    // 2. Back Arm / Backpack
    _drawPart(
      canvas,
      size,
      loadedRig,
      RigPartId.backArm,
      paint,
      offset: Offset(-deathProgress * 6.0, bobY + collapseSink),
      angle: -armSwing * 0.6 + collapseTilt * 0.7,
    );

    // 3. Torso
    _drawPart(
      canvas,
      size,
      loadedRig,
      RigPartId.torso,
      paint,
      offset: Offset(0, bobY + collapseSink),
      angle: torsoTilt + collapseTilt,
    );

    // 4. Head
    _drawPart(
      canvas,
      size,
      loadedRig,
      RigPartId.head,
      paint,
      offset: Offset(-deathProgress * 10.0, bobY * 1.1 + collapseSink * 1.35),
      angle: torsoTilt * 1.1 + collapseTilt * 1.1,
    );

    // 5. Front Arm + Weapon
    _drawPart(
      canvas,
      size,
      loadedRig,
      RigPartId.frontArm,
      paint,
      offset: Offset(deathProgress * 4.0, bobY + collapseSink * 1.15),
      angle: armSwing + deathProgress * 0.75,
    );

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
        canvas.drawRect(
          Rect.fromCenter(center: Offset(sx, sy), width: 3, height: 3),
          sparkPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScoutRigPainter oldDelegate) =>
      oldDelegate.rig != rig ||
      oldDelegate.breath != breath ||
      oldDelegate.stride != stride ||
      oldDelegate.deathProgress != deathProgress ||
      oldDelegate.deathSparkColor != deathSparkColor ||
      oldDelegate.tintColor != tintColor ||
      oldDelegate.isWalking != isWalking ||
      oldDelegate.isHit != isHit;
}
