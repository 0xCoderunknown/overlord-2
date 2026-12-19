import 'package:material_ui/material_ui.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';
import 'hit_shake.dart';
import 'scout_rig_view.dart';
import 'sprite_catalog.dart';
import 'weapon_catalog.dart';
import 'whole_body_sprite_view.dart';

class RoomHeroView extends StatelessWidget {
  final ScoutCharacter player;
  final bool isShaking;
  final String? damagePopup;
  final bool facesRight;
  final bool isLyingOnGround;
  final bool isWalking;
  final bool isAttacking;

  const RoomHeroView({
    super.key,
    required this.player,
    required this.isShaking,
    this.damagePopup,
    this.facesRight = true,
    this.isLyingOnGround = false,
    this.isWalking = false,
    this.isAttacking = false,
  });

  @override
  Widget build(BuildContext context) {
    final hpRatio = (player.currentHp / player.maxHp).clamp(0.0, 1.0);
    final spec = SpriteCatalog.forHero(player);
    final heldWeapon = spec.allowModularWeapon
        ? WeaponCatalog.forEquipment(player.equippedWeapon)
        : null;
    final isRanged = heldWeapon?.isRanged ??
        WeaponCatalog.isRangedWeapon(player.equippedWeapon);
    final auraColor = player.psychoActive
        ? PixelTheme.alertRed
        : (player.vodkaActive ? PixelTheme.elevatorCyan : null);
    final spriteWidget = spec.mode == SpriteAnimMode.humanoid
        ? ScoutRigView(
            assetPath: spec.assetPath,
            width: spec.width,
            height: spec.height,
            isShaking: isShaking,
            isLyingOnGround: isLyingOnGround,
            isWalking: isWalking,
            isAttacking: isAttacking,
            isRangedAttack: isRanged,
            deathSparkColor: PixelTheme.alertRed,
            tintColor: spec.tintColor,
            auraColor: auraColor,
          )
        : WholeBodySpriteView(
            assetPath: spec.assetPath,
            mode: spec.mode,
            width: spec.width,
            height: spec.height,
            isShaking: isShaking,
            isLyingOnGround: isLyingOnGround,
            isWalking: isWalking,
            isAttacking: isAttacking,
            isRangedAttack: isRanged,
            deathSparkColor: PixelTheme.alertRed,
            tintColor: spec.tintColor,
            auraColor: auraColor,
            heldWeapon: heldWeapon,
            triggerHandAnchor: spec.triggerHandAnchor,
            forwardHandAnchor: spec.forwardHandAnchor,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Healthbar on top of the scout (matching enemy/boss healthbar design)
        if (!isLyingOnGround) ...[
          Container(
            height: 4,
            width: 50,
            color: PixelTheme.roomVoid,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: hpRatio,
              child: Container(
                color: hpRatio <= 0.25
                    ? PixelTheme.alertRed
                    : (hpRatio <= 0.5 ? PixelTheme.warningAmber : PixelTheme.neonGreen),
              ),
            ),
          ),
          const SizedBox(height: 2),
        ],
        AnimatedSlide(
          offset: Offset(0, isLyingOnGround ? 0.16 : 0.0),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          child: HitShake(
            isHero: true,
            isShaking: isShaking,
            damagePopup: damagePopup,
            child: Transform.flip(
              flipX: !facesRight,
              child: spriteWidget,
            ),
          ),
        ),
        // Ground shadow on the walking rail
        Container(
          width: isLyingOnGround ? 54 : 32,
          height: 3,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 1),
        if (!isLyingOnGround)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            color: PixelTheme.roomVoid.withValues(alpha: 0.9),
            child: Text(
              '${player.name.toUpperCase()} (${player.currentHp}HP)',
              style: PixelTheme.pixelStyle(
                fontSize: 7,
                fontWeight: FontWeight.bold,
                color: PixelTheme.neonGreen,
              ),
            ),
          ),
      ],
    );
  }
}
