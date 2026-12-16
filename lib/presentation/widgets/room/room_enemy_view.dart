import 'package:material_ui/material_ui.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';
import '../../../engine/banter_engine.dart';
import 'hit_shake.dart';
import 'scout_rig_view.dart';

class RoomEnemyView extends StatelessWidget {
  final Enemy enemy;
  final bool isShaking;
  final String? damagePopup;
  final bool facesLeft;
  final bool isAggroed;
  final bool isLyingOnGround;
  final bool isAttacking;

  const RoomEnemyView({
    super.key,
    required this.enemy,
    required this.isShaking,
    this.damagePopup,
    this.facesLeft = true,
    this.isAggroed = false,
    this.isLyingOnGround = false,
    this.isAttacking = false,
  });

  @override
  Widget build(BuildContext context) {
    final hpRatio = (enemy.currentHp / enemy.maxHp).clamp(0.0, 1.0);
    final kind = BanterEngine.classify(enemy);
    final isRobot = kind == EnemySpeakerKind.robot;
    final isBeastOrGhoul =
        kind == EnemySpeakerKind.animal || kind == EnemySpeakerKind.ghoul;

    final knockbackX = isLyingOnGround && !isBeastOrGhoul
        ? (facesLeft ? 0.16 : -0.16)
        : 0.0;
    final slideOffset = Offset(
      isAggroed ? (facesLeft ? -0.15 : 0.15) : knockbackX,
      isLyingOnGround ? (isBeastOrGhoul ? 0.22 : 0.14) : 0.0,
    );

    final sparkColor = enemy.isBoss
        ? PixelTheme.warningAmber
        : (isRobot ? PixelTheme.elevatorCyan : PixelTheme.alertRed);

    return AnimatedSlide(
      offset: slideOffset,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
          AnimatedScale(
            scale: isLyingOnGround && isBeastOrGhoul ? 0.84 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: HitShake(
              isHero: false,
              isShaking: isShaking,
              damagePopup: damagePopup,
              child: Transform.flip(
                flipX: facesLeft,
                child: ScoutRigView(
                  assetPath: 'assets/images/enemy.png',
                  width: enemy.isBoss ? 76 : 62,
                  height: enemy.isBoss ? 82 : 66,
                  isShaking: isShaking,
                  isLyingOnGround: isLyingOnGround,
                  isAttacking: isAttacking,
                  deathSparkColor: sparkColor,
                ),
              ),
            ),
          ),
          // Ground shadow on walking rail
          Container(
            width: isLyingOnGround ? 54 : (enemy.isBoss ? 44 : 32),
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
                '${enemy.name.toUpperCase()} (${enemy.currentHp}HP)',
                style: PixelTheme.pixelStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                  color: PixelTheme.alertRed,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
