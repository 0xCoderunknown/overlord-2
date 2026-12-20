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
  final bool isAttacking;
  final bool isRangedAttack;
  final Color? deathSparkColor;
  final Color? tintColor;
  final Color? auraColor;
  final Offset? attackOrigin;

  const ScoutRigView({
    super.key,
    this.assetPath = 'assets/images/hero.png',
    this.width = 52,
    this.height = 62,
    this.isShaking = false,
    this.isLyingOnGround = false,
    this.isWalking = false,
    this.isAttacking = false,
    this.isRangedAttack = false,
    this.deathSparkColor,
    this.tintColor,
    this.auraColor,
    this.attackOrigin,
  });

  @override
  State<ScoutRigView> createState() => _ScoutRigViewState();
}

class _ScoutRigViewState extends State<ScoutRigView>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _walkController;
  late final AnimationController _deathController;
  late final AnimationController _attackController;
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
    _attackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    if (widget.isWalking) _walkController.repeat();
    if (widget.isLyingOnGround) _deathController.value = 1.0;
    if (widget.isAttacking) _attackController.forward(from: 0.0);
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
    if (widget.isAttacking && !oldWidget.isAttacking) {
      _attackController.forward(from: 0.0);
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
    _attackController.dispose();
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
          _attackController,
        ]),
        builder: (context, _) {
          final phase = widget.isLyingOnGround
              ? 0.0
              : sin(_idleController.value * 2 * pi);
          final stride = widget.isWalking && !widget.isLyingOnGround
              ? sin(_walkController.value * 2 * pi)
              : 0.0;
          final attackProgress =
              (_attackController.isAnimating && !widget.isLyingOnGround)
                  ? _attackController.value
                  : 0.0;
          return CustomPaint(
            painter: _ScoutRigPainter(
              rig: _rig,
              breath: phase,
              stride: stride,
              deathProgress: widget.isLyingOnGround
                  ? Curves.easeOut.transform(_deathController.value)
                  : 0.0,
              attackProgress: attackProgress,
              isRangedAttack: widget.isRangedAttack,
              deathSparkColor: widget.deathSparkColor,
              tintColor: widget.tintColor,
              auraColor: widget.auraColor,
              attackOrigin: widget.attackOrigin,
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
  final double attackProgress;
  final bool isRangedAttack;
  final Color? deathSparkColor;
  final Color? tintColor;
  final Color? auraColor;
  final Offset? attackOrigin;
  final bool isWalking;
  final bool isHit;

  _ScoutRigPainter({
    required this.rig,
    required this.breath,
    required this.stride,
    required this.deathProgress,
    required this.attackProgress,
    required this.isRangedAttack,
    required this.deathSparkColor,
    this.tintColor,
    this.auraColor,
    this.attackOrigin,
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
    final punch = attackProgress > 0 ? sin(attackProgress * pi) : 0.0;
    final lungeX = (!isRangedAttack && punch > 0) ? punch * 4.5 : 0.0;
    final bobY = isWalking ? -stride.abs() * 2.5 : breath * 1.2;
    final armAttackAngle = punch > 0
        ? (isRangedAttack ? -punch * 0.28 : punch * 0.72)
        : 0.0;
    final armSwing =
        (isWalking ? stride * 0.16 : breath * 0.05 + (isHit ? -0.25 : 0.0)) +
        armAttackAngle;
    final torsoTilt =
        (isHit ? -0.10 : (isWalking ? 0.06 : breath * 0.015)) +
        (punch > 0 ? (isRangedAttack ? -punch * 0.05 : punch * 0.14) : 0.0);
    final collapseSink = deathProgress * dh * 0.28;
    final collapseTilt = -deathProgress * 1.15;

    final paint = Paint()..filterQuality = FilterQuality.none;
    if (tintColor != null) {
      paint.colorFilter = ColorFilter.mode(tintColor!, BlendMode.modulate);
    }

    // 0. Active Chem Aura (Psycho / Vodka pulsing glow)
    if (auraColor != null && deathProgress == 0) {
      final pulse = 0.22 + ((breath + 1.0) * 0.5) * 0.20;
      final auraPaint = Paint()..color = auraColor!.withValues(alpha: pulse);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(dw * 0.5, dh * 0.52),
          width: dw * 0.78,
          height: dh * 0.88,
        ),
        auraPaint,
      );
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
      offset: Offset(lungeX, bobY + collapseSink),
      angle: torsoTilt + collapseTilt,
    );

    // 4. Head
    _drawPart(
      canvas,
      size,
      loadedRig,
      RigPartId.head,
      paint,
      offset: Offset(
        lungeX - deathProgress * 10.0,
        bobY * 1.1 + collapseSink * 1.35,
      ),
      angle: torsoTilt * 1.1 + collapseTilt * 1.1,
    );

    // 5. Front Arm + Weapon
    _drawPart(
      canvas,
      size,
      loadedRig,
      RigPartId.frontArm,
      paint,
      offset: Offset(lungeX + deathProgress * 4.0, bobY + collapseSink * 1.15),
      angle: armSwing + deathProgress * 0.75,
    );

    // 5b. Attack VFX: Muzzle Flash (ranged) or Slash Arc (melee)
    if (attackProgress > 0 && attackProgress < 0.75) {
      final flashAlpha = (1.0 - (attackProgress / 0.75)).clamp(0.0, 1.0);
      if (isRangedAttack) {
        final origin = attackOrigin ?? const Offset(0.99, 0.28);
        final mx = dw * origin.dx + lungeX;
        final my = dh * origin.dy + bobY;
        final outer = Paint()
          ..color = const Color(0xFFFFB300).withValues(alpha: flashAlpha);
        final core = Paint()
          ..color = const Color(0xFFFFFFCC).withValues(alpha: flashAlpha);
        canvas.drawRect(Rect.fromLTWH(mx - 2, my - 4, 9, 8), outer);
        canvas.drawRect(Rect.fromLTWH(mx + 4, my - 2, 7, 4), outer);
        canvas.drawRect(Rect.fromLTWH(mx, my - 2, 5, 4), core);
      } else {
        final sx = dw * 0.84 + lungeX;
        final sy = dh * 0.44 + bobY;
        final slashPaint = Paint()
          ..color = const Color(0xFFFF5252).withValues(alpha: flashAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0;
        canvas.drawArc(
          Rect.fromCenter(center: Offset(sx, sy), width: 18, height: 26),
          -pi * 0.45,
          pi * 0.9,
          false,
          slashPaint,
        );
      }
    }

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
      oldDelegate.attackProgress != attackProgress ||
      oldDelegate.isRangedAttack != isRangedAttack ||
      oldDelegate.deathSparkColor != deathSparkColor ||
      oldDelegate.tintColor != tintColor ||
      oldDelegate.auraColor != auraColor ||
      oldDelegate.attackOrigin != attackOrigin ||
      oldDelegate.isWalking != isWalking ||
      oldDelegate.isHit != isHit;
}
