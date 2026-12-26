import 'package:material_ui/material_ui.dart';
import 'sprite_catalog.dart';
import 'sprite_motion_engine.dart';
import 'walk_split_cache.dart';
import 'weapon_catalog.dart';
import 'whole_body_painters.dart';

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
  final WalkSplitSpec? walkSplit;
  final Offset? attackOrigin;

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
    this.walkSplit,
    this.attackOrigin,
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
  SplitWalkRig? _splitRig;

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
        milliseconds: switch (widget.mode) {
          SpriteAnimMode.quadruped => 420,
          SpriteAnimMode.heavy => 760,
          _ => 560,
        },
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
    _loadSplitRig();
  }

  @override
  void didUpdateWidget(covariant WholeBodySpriteView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.assetPath != oldWidget.assetPath ||
        widget.walkSplit != oldWidget.walkSplit) {
      _splitRig = null;
      _loadSplitRig();
    }
    if (widget.isRangedAttack != oldWidget.isRangedAttack) {
      _attackController.duration =
          Duration(milliseconds: widget.isRangedAttack ? 240 : 320);
    }
    if (widget.isWalking && !oldWidget.isWalking) {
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

  Future<void> _loadSplitRig() async {
    final split = widget.walkSplit;
    if (split == null) return;
    final path = widget.assetPath;
    try {
      final rig = await WalkSplitCache.load(path, split);
      if (mounted && widget.assetPath == path && widget.walkSplit == split) {
        setState(() => _splitRig = rig);
      }
    } catch (_) {
      // Fall back to whole-body Image.asset if slicing fails in tests/web.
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
          final splitRig = _splitRig;
          final useArticulatedLegs = splitRig != null && !widget.isLyingOnGround;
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
            hasSplitLegs: useArticulatedLegs,
            isThrust: weapon?.isThrust ?? false,
            motionProfile: weapon?.motionProfile,
            isUnarmedLunge: weapon == null && !widget.isRangedAttack,
          );

          Offset? effectOrigin;
          if (weapon != null && anchor != null) {
            final ww = weapon.width * weaponScale;
            final wh = weapon.height * weaponScale;
            final hx = anchor.dx * widget.width;
            final hy = anchor.dy * widget.height;
            effectOrigin = Offset(
              hx +
                  (weapon.muzzleAnchor.dx - weapon.gripAnchor.dx) * ww +
                  pose.weaponRecoilX,
              hy + (weapon.muzzleAnchor.dy - weapon.gripAnchor.dy) * wh,
            );
          } else if (widget.attackOrigin != null) {
            effectOrigin = Offset(
              widget.attackOrigin!.dx * widget.width,
              widget.attackOrigin!.dy * widget.height,
            );
          }

          final attackVfxLayer = pose.showAttackVfx
              ? Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: SpriteVfxOverlayPainter(
                        vfxAlpha: pose.vfxAlpha,
                        showAttackVfx: true,
                        isRangedAttack: widget.isRangedAttack,
                        deathProgress: 0.0,
                        deathSparkColor: null,
                        effectOrigin: effectOrigin,
                        useFlashVfx: weapon?.isThrust ?? false,
                        flashColor: weapon?.flashColor,
                      ),
                    ),
                  ),
                )
              : null;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (widget.auraColor != null && pose.auraAlpha > 0)
                Positioned(
                  left: -10,
                  right: -10,
                  top: -8,
                  bottom: -4,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0.0, 0.05),
                          radius: 0.62,
                          colors: [
                            widget.auraColor!.withValues(
                              alpha: (pose.auraAlpha * 1.35).clamp(0.0, 0.65),
                            ),
                            widget.auraColor!.withValues(
                              alpha: (pose.auraAlpha * 0.45).clamp(0.0, 0.25),
                            ),
                            widget.auraColor!.withValues(alpha: 0.0),
                          ],
                          stops: const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
              if (useArticulatedLegs)
                _buildArticulatedBody(
                  rig: splitRig,
                  pose: pose,
                  weapon: weapon,
                  anchor: anchor,
                  weaponScale: weaponScale,
                  attackVfxLayer: attackVfxLayer,
                )
              else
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
                      ?attackVfxLayer,
                    ],
                  ),
                ),
              if (deathP > 0 &&
                  deathP < 0.95 &&
                  widget.deathSparkColor != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: SpriteVfxOverlayPainter(
                        vfxAlpha: 0.0,
                        showAttackVfx: false,
                        isRangedAttack: widget.isRangedAttack,
                        deathProgress: deathP,
                        deathSparkColor: widget.deathSparkColor,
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

  Widget _buildArticulatedBody({
    required SplitWalkRig rig,
    required SpritePose pose,
    required HeldWeaponSpec? weapon,
    required Offset? anchor,
    required double weaponScale,
    Widget? attackVfxLayer,
  }) {
    final upperMatrix = Matrix4.identity()
      ..translateByDouble(pose.offsetX, pose.offsetY, 0.0, 1.0)
      ..rotateZ(pose.bodyAngle)
      ..scaleByDouble(pose.scaleX, pose.scaleY, 1.0, 1.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: ArticulatedWalkPainter(
              rig: rig,
              pose: pose,
              tintColor: widget.tintColor,
            ),
          ),
        ),
        if ((weapon != null && anchor != null) || attackVfxLayer != null)
          Positioned.fill(
            child: Transform(
              alignment: Alignment(0.0, rig.spec.splitY * 2 - 1),
              transform: upperMatrix,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (weapon != null && anchor != null)
                    _buildWeaponOverlay(
                      weapon: weapon,
                      anchor: anchor,
                      scale: weaponScale,
                      pose: pose,
                    ),
                  ?attackVfxLayer,
                ],
              ),
            ),
          ),
      ],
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
