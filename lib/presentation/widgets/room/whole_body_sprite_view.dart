import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'sprite_catalog.dart';
import 'sprite_motion_engine.dart';
import 'weapon_catalog.dart';

/// Whole-body animated pixel-art sprite view powered by [SpriteMotionEngine],
/// with optional modular [HeldWeaponSpec] attached to hand anchors.
class WholeBodySpriteView extends StatefulWidget {
  final String assetPath;
  final SpriteAnimMode mode;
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
  final HeldWeaponSpec? heldWeapon;
  final Offset? triggerHandAnchor;
  final Offset? forwardHandAnchor;

  const WholeBodySpriteView({
    super.key,
    required this.assetPath,
    required this.mode,
    required this.width,
    required this.height,
    this.isShaking = false,
    this.isLyingOnGround = false,
    this.isWalking = false,
    this.isAttacking = false,
    this.isRangedAttack = false,
    this.deathSparkColor,
    this.tintColor,
    this.auraColor,
    this.heldWeapon,
    this.triggerHandAnchor,
    this.forwardHandAnchor,
  });

  @override
  State<WholeBodySpriteView> createState() => _WholeBodySpriteViewState();
}

class _WholeBodySpriteViewState extends State<WholeBodySpriteView>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _walkController;
  late final AnimationController _deathController;
  late final AnimationController _attackController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.mode == SpriteAnimMode.heavy ? 1800 : 1400,
      ),
    )..repeat();
    _walkController = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.mode == SpriteAnimMode.quadruped ? 420 : 560,
      ),
    );
    _deathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _attackController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.isRangedAttack ? 240 : 320),
    );
    if (widget.isWalking) _walkController.repeat();
    if (widget.isLyingOnGround) _deathController.value = 1.0;
    if (widget.isAttacking) _attackController.forward(from: 0.0);
  }

  @override
  void didUpdateWidget(covariant WholeBodySpriteView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRangedAttack != oldWidget.isRangedAttack) {
      _attackController.duration =
          Duration(milliseconds: widget.isRangedAttack ? 240 : 320);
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

  @override
  void dispose() {
    _idleController.dispose();
    _walkController.dispose();
    _deathController.dispose();
    _attackController.dispose();
    super.dispose();
  }

  Offset? _weaponAnchorFor(HeldWeaponSpec? w) {
    if (w == null) return null;
    if (w.isTwoHanded) return widget.triggerHandAnchor ?? widget.forwardHandAnchor;
    return widget.forwardHandAnchor ?? widget.triggerHandAnchor;
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyImg = Image.asset(
      widget.assetPath,
      width: widget.width,
      height: widget.height,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.none,
      errorBuilder: (_, _, _) => SizedBox(
        width: widget.width,
        height: widget.height,
      ),
    );
    if (widget.tintColor != null) {
      bodyImg = ColorFiltered(
        colorFilter: ColorFilter.mode(widget.tintColor!, BlendMode.modulate),
        child: bodyImg,
      );
    }

    final weapon = widget.heldWeapon;
    final anchor = _weaponAnchorFor(weapon);
    final weaponScale = (widget.height / 62.0).clamp(0.9, 1.35);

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
        builder: (context, child) {
          final attackP =
              (_attackController.isAnimating && !widget.isLyingOnGround)
                  ? _attackController.value
                  : 0.0;
          final deathP = widget.isLyingOnGround
              ? Curves.easeOut.transform(_deathController.value)
              : 0.0;
          final pose = SpriteMotionEngine.evaluate(
            mode: widget.mode,
            spriteHeight: widget.height,
            idleValue: _idleController.value,
            walkValue: _walkController.value,
            attackProgress: attackP,
            deathValue: _deathController.value,
            isWalking: widget.isWalking,
            isShaking: widget.isShaking,
            isLyingOnGround: widget.isLyingOnGround,
            isRanged: widget.isRangedAttack,
            hasAura: widget.auraColor != null,
          );

          Offset? flashPoint;
          if (weapon != null && anchor != null) {
            final ww = weapon.width * weaponScale;
            final wh = weapon.height * weaponScale;
            final hx = anchor.dx * widget.width;
            final hy = anchor.dy * widget.height;
            flashPoint = Offset(
              hx + (weapon.muzzleAnchor.dx - weapon.gripAnchor.dx) * ww,
              hy + (weapon.muzzleAnchor.dy - weapon.gripAnchor.dy) * wh,
            );
          }

          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (widget.auraColor != null && pose.auraAlpha > 0)
                Positioned(
                  left: -4,
                  right: -4,
                  top: -4,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.auraColor!.withValues(alpha: pose.auraAlpha),
                    ),
                  ),
                ),
              Transform(
                alignment: Alignment.bottomCenter,
                transform: pose.toMatrix(),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    child!,
                    if (weapon != null && anchor != null)
                      _buildWeaponOverlay(
                        weapon: weapon,
                        anchor: anchor,
                        scale: weaponScale,
                        pose: pose,
                      ),
                  ],
                ),
              ),
              if (pose.showAttackVfx ||
                  (deathP > 0 &&
                      deathP < 0.95 &&
                      widget.deathSparkColor != null))
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _SpriteVfxOverlayPainter(
                        vfxAlpha: pose.vfxAlpha,
                        showAttackVfx: pose.showAttackVfx,
                        isRangedAttack: widget.isRangedAttack,
                        deathProgress: deathP,
                        deathSparkColor: widget.deathSparkColor,
                        effectOrigin: flashPoint,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        child: bodyImg,
      ),
    );
  }

  Widget _buildWeaponOverlay({
    required HeldWeaponSpec weapon,
    required Offset anchor,
    required double scale,
    required SpritePose pose,
  }) {
    final ww = weapon.width * scale;
    final wh = weapon.height * scale;
    final left = anchor.dx * widget.width - weapon.gripAnchor.dx * ww;
    final top = anchor.dy * widget.height - weapon.gripAnchor.dy * wh;

    Widget img = Image.asset(
      weapon.assetPath,
      width: ww,
      height: wh,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.none,
    );
    if (weapon.tintColor != null) {
      img = ColorFiltered(
        colorFilter: ColorFilter.mode(weapon.tintColor!, BlendMode.modulate),
        child: img,
      );
    }

    return Positioned(
      left: left + pose.weaponRecoilX,
      top: top,
      child: Transform.rotate(
        alignment: Alignment(
          weapon.gripAnchor.dx * 2 - 1,
          weapon.gripAnchor.dy * 2 - 1,
        ),
        angle: weapon.restAngle + pose.weaponAngleDelta,
        child: img,
      ),
    );
  }
}

class _SpriteVfxOverlayPainter extends CustomPainter {
  final double vfxAlpha;
  final bool showAttackVfx;
  final bool isRangedAttack;
  final double deathProgress;
  final Color? deathSparkColor;
  final Offset? effectOrigin;

  _SpriteVfxOverlayPainter({
    required this.vfxAlpha,
    required this.showAttackVfx,
    required this.isRangedAttack,
    required this.deathProgress,
    required this.deathSparkColor,
    this.effectOrigin,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dw = size.width;
    final dh = size.height;

    if (showAttackVfx && vfxAlpha > 0) {
      if (isRangedAttack) {
        final origin = effectOrigin ?? Offset(dw * 0.92, dh * 0.42);
        final outer = Paint()
          ..color = const Color(0xFFFFB300).withValues(alpha: vfxAlpha);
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
  bool shouldRepaint(covariant _SpriteVfxOverlayPainter oldDelegate) =>
      oldDelegate.vfxAlpha != vfxAlpha ||
      oldDelegate.showAttackVfx != showAttackVfx ||
      oldDelegate.deathProgress != deathProgress ||
      oldDelegate.isRangedAttack != isRangedAttack ||
      oldDelegate.deathSparkColor != deathSparkColor ||
      oldDelegate.effectOrigin != effectOrigin;
}
