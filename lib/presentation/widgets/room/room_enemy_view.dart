import 'package:material_ui/material_ui.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';
import '../../../engine/banter_engine.dart';
import 'hit_shake.dart';
import 'scout_rig_view.dart';
import 'sprite_catalog.dart';
import 'weapon_catalog.dart';
import 'whole_body_sprite_view.dart';

class RoomEnemyView extends StatelessWidget {
  final Enemy enemy;
  final bool isShaking;
  final String? damagePopup;
  final bool facesLeft;
  final bool isAggroed;
  final bool isLyingOnGround;
  final bool isAttacking;
  final bool showBossAura;
  final bool canPowerStrike;
  final VoidCallback? onPowerStrike;

  const RoomEnemyView({
    super.key,
    required this.enemy,
    required this.isShaking,
    this.damagePopup,
    this.facesLeft = true,
    this.isAggroed = false,
    this.isLyingOnGround = false,
    this.isAttacking = false,
    this.showBossAura = false,
    this.canPowerStrike = false,
    this.onPowerStrike,
  });

  @override
  Widget build(BuildContext context) {
    final hpRatio = (enemy.currentHp / enemy.maxHp).clamp(0.0, 1.0);
    final kind = BanterEngine.classify(enemy);
    final isRobot = kind == EnemySpeakerKind.robot;
    final spec = SpriteCatalog.forEnemy(enemy);
    final heldWeapon =
        spec.allowModularWeapon ? WeaponCatalog.forEnemy(enemy) : null;
    final isRanged = heldWeapon?.isRanged ?? WeaponCatalog.isRangedForEnemy(enemy);
    // Alpha / Apex Boss rule: 1.2x visual scale + pulsing red aura
    final alphaScale = enemy.isBoss ? 1.2 : 1.0;
    final drawW = spec.width * alphaScale;
    final drawH = spec.height * alphaScale;
    final auraColor =
        (enemy.isBoss && showBossAura && !isLyingOnGround)
            ? PixelTheme.alertRed
            : null;

    // Keep defeated enemies anchored on their floor spot so they collapse in
    // place into the loot pile instead of slinging out of the room.
    final slideOffset = Offset(
      (!isLyingOnGround && isAggroed) ? (facesLeft ? -0.12 : 0.12) : 0.0,
      0.0,
    );

    final sparkColor = enemy.isBoss
        ? PixelTheme.warningAmber
        : (isRobot ? PixelTheme.elevatorCyan : PixelTheme.alertRed);

    final spriteWidget = spec.mode == SpriteAnimMode.humanoid
        ? ScoutRigView(
            assetPath: spec.assetPath,
            width: drawW,
            height: drawH,
            isShaking: isShaking,
            isLyingOnGround: isLyingOnGround,
            isAttacking: isAttacking,
            isRangedAttack: isRanged,
            deathSparkColor: sparkColor,
            tintColor: spec.tintColor,
            auraColor: auraColor,
            attackOrigin: spec.attackOrigin,
          )
        : WholeBodySpriteView(
            assetPath: spec.assetPath,
            mode: spec.mode,
            width: drawW,
            height: drawH,
            isShaking: isShaking,
            isLyingOnGround: isLyingOnGround,
            isAttacking: isAttacking,
            isRangedAttack: isRanged,
            deathSparkColor: sparkColor,
            tintColor: spec.tintColor,
            auraColor: auraColor,
            heldWeapon: heldWeapon,
            triggerHandAnchor: spec.triggerHandAnchor,
            forwardHandAnchor: spec.forwardHandAnchor,
            walkSplit: spec.walkSplit,
            attackOrigin: spec.attackOrigin,
          );

    return AnimatedSlide(
      offset: slideOffset,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Transform.translate(
        offset: Offset(
          0,
          (spec.mode == SpriteAnimMode.floating && !isLyingOnGround)
              ? -12.0
              : 0.0,
        ),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canPowerStrike && onPowerStrike != null && !isLyingOnGround) ...[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPowerStrike,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 3, left: 4, right: 4, top: 2),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: PixelTheme.warningAmber,
                    border: Border.all(
                      color: PixelTheme.alertRed,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.flash_on,
                        size: 9,
                        color: PixelTheme.roomVoid,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        'POWER STRIKE',
                        style: PixelTheme.pixelStyle(
                          fontSize: 6.5,
                          fontWeight: FontWeight.bold,
                          color: PixelTheme.roomVoid,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (enemy.isBoss && !isLyingOnGround) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: PixelTheme.alertRed,
              child: Text(
                '★ APEX BOSS ★',
                style: PixelTheme.pixelStyle(
                  fontSize: 6,
                  fontWeight: FontWeight.bold,
                  color: PixelTheme.roomVoid,
                ),
              ),
            ),
            const SizedBox(height: 2),
          ],
          if (!isLyingOnGround) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: PixelTheme.roomVoid.withValues(alpha: 0.9),
              child: Text(
                '${enemy.name.toUpperCase()} (${enemy.currentHp}HP)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PixelTheme.pixelStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                  color: PixelTheme.alertRed,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(height: 1),
            Container(
              height: 4,
              width: enemy.isBoss ? 70 : 50,
              color: PixelTheme.roomVoid,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: hpRatio,
                child: Container(color: PixelTheme.alertRed),
              ),
            ),
            const SizedBox(height: 2),
          ],
          Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              // Contact shadow seated on the floor rail (floating drones hover above it)
              Container(
                width: isLyingOnGround
                    ? 54
                    : (enemy.isBoss
                        ? 48
                        : (spec.mode == SpriteAnimMode.floating ? 24 : 36)),
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(
                    alpha: spec.mode == SpriteAnimMode.floating ? 0.45 : 0.7,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              HitShake(
                isHero: false,
                isShaking: isShaking,
                damagePopup: damagePopup,
                child: Transform.flip(
                  flipX: facesLeft,
                  child: spriteWidget,
                ),
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }
}
