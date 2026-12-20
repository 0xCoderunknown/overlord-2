import 'dart:math';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'sprite_motion_engine.dart';
import 'walk_split_cache.dart';

/// Draws `backLeg -> frontLeg -> upperBody` from a cached [SplitWalkRig] with
/// `FilterQuality.none` and hip-pinned rotation.
class ArticulatedWalkPainter extends CustomPainter {
  final SplitWalkRig rig;
  final SpritePose pose;
  final Color? tintColor;

  ArticulatedWalkPainter({
    required this.rig,
    required this.pose,
    this.tintColor,
  });

  void _drawLeg(
    Canvas canvas,
    Size size,
    ui.Image image, {
    required double hipX,
    required double angle,
    required double liftY,
    required Paint paint,
  }) {
    final px = hipX * size.width;
    final py = rig.spec.splitY * size.height;
    canvas.save();
    canvas.translate(px + pose.offsetX * 0.35, py + liftY);
    if (angle != 0.0) canvas.rotate(angle);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(-px, -py, size.width, size.height),
      paint,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.none;
    if (tintColor != null) {
      paint.colorFilter = ColorFilter.mode(tintColor!, BlendMode.modulate);
    }

    _drawLeg(
      canvas,
      size,
      rig.backLeg,
      hipX: rig.spec.backHipX,
      angle: pose.backLegAngle,
      liftY: pose.backLegLiftY,
      paint: paint,
    );
    _drawLeg(
      canvas,
      size,
      rig.frontLeg,
      hipX: rig.spec.frontHipX,
      angle: pose.frontLegAngle,
      liftY: pose.frontLegLiftY,
      paint: paint,
    );

    final hipCenterX = size.width * 0.5;
    final hipCenterY = size.height * rig.spec.splitY;
    canvas.save();
    canvas.translate(hipCenterX + pose.offsetX, hipCenterY + pose.offsetY);
    if (pose.bodyAngle != 0.0) canvas.rotate(pose.bodyAngle);
    if (pose.scaleX != 1.0 || pose.scaleY != 1.0) {
      canvas.scale(pose.scaleX, pose.scaleY);
    }
    canvas.drawImageRect(
      rig.upperBody,
      Rect.fromLTWH(
        0,
        0,
        rig.upperBody.width.toDouble(),
        rig.upperBody.height.toDouble(),
      ),
      Rect.fromLTWH(-hipCenterX, -hipCenterY, size.width, size.height),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ArticulatedWalkPainter oldDelegate) =>
      oldDelegate.rig != rig ||
      oldDelegate.pose != pose ||
      oldDelegate.tintColor != tintColor;
}

/// Renders attack muzzle flashes, melee slash arcs, and death burst sparks.
class SpriteVfxOverlayPainter extends CustomPainter {
  final double vfxAlpha;
  final bool showAttackVfx;
  final bool isRangedAttack;
  final double deathProgress;
  final Color? deathSparkColor;
  final Offset? effectOrigin;
  final bool useFlashVfx;
  final Color? flashColor;

  SpriteVfxOverlayPainter({
    required this.vfxAlpha,
    required this.showAttackVfx,
    required this.isRangedAttack,
    required this.deathProgress,
    required this.deathSparkColor,
    this.effectOrigin,
    this.useFlashVfx = false,
    this.flashColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dw = size.width;
    final dh = size.height;

    if (showAttackVfx && vfxAlpha > 0) {
      if (isRangedAttack || useFlashVfx) {
        final origin = effectOrigin ?? Offset(dw * 0.92, dh * 0.42);
        final outerColor = flashColor ?? const Color(0xFFFFB300);
        final outer = Paint()..color = outerColor.withValues(alpha: vfxAlpha);
        final core = Paint()
          ..color = const Color(0xFFFFFFCC).withValues(alpha: vfxAlpha);
        canvas.drawRect(Rect.fromLTWH(origin.dx - 2, origin.dy - 4, 9, 8), outer);
        canvas.drawRect(Rect.fromLTWH(origin.dx + 4, origin.dy - 2, 7, 4), outer);
        canvas.drawRect(Rect.fromLTWH(origin.dx, origin.dy - 2, 5, 4), core);
      } else {
        final origin = effectOrigin ?? Offset(dw * 0.88, dh * 0.48);
        final slashPaint = Paint()
          ..color = const Color(0xFFFF5252).withValues(alpha: vfxAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0;
        canvas.drawArc(
          Rect.fromCenter(center: origin, width: 18, height: 26),
          -pi * 0.45,
          pi * 0.9,
          false,
          slashPaint,
        );
      }
    }

    if (deathProgress > 0 && deathProgress < 0.95 && deathSparkColor != null) {
      final sparkAlpha = (1.0 - deathProgress).clamp(0.0, 1.0);
      final sparkPaint = Paint()
        ..color = deathSparkColor!.withValues(alpha: sparkAlpha);
      for (int i = 0; i < 8; i++) {
        final angle = (i * pi / 4) + 0.3;
        final dist = 8.0 + deathProgress * 26.0;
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
  bool shouldRepaint(covariant SpriteVfxOverlayPainter oldDelegate) =>
      oldDelegate.vfxAlpha != vfxAlpha ||
      oldDelegate.showAttackVfx != showAttackVfx ||
      oldDelegate.deathProgress != deathProgress ||
      oldDelegate.isRangedAttack != isRangedAttack ||
      oldDelegate.deathSparkColor != deathSparkColor ||
      oldDelegate.effectOrigin != effectOrigin ||
      oldDelegate.useFlashVfx != useFlashVfx ||
      oldDelegate.flashColor != flashColor;
}
