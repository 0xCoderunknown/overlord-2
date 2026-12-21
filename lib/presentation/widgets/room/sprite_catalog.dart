import 'package:material_ui/material_ui.dart';
import '../../../domain/models.dart';
import 'walk_split_cache.dart';

/// Animation archetype for in-room character and enemy sprites.
/// [humanoid] uses the 6-part articulated [SpriteRigCache] blueprint (`enemy.png`).
/// The other modes animate the full crisp sprite cleanly and optionally mount
/// a modular [HeldWeaponSpec] at [triggerHandAnchor] / [forwardHandAnchor].
enum SpriteAnimMode {
  humanoid,
  wholeBody,
  quadruped,
  floating,
  heavy,
}

class UnitSpriteSpec {
  final String assetPath;
  final SpriteAnimMode mode;
  final double width;
  final double height;
  final Color? tintColor;
  final Offset? triggerHandAnchor;
  final Offset? forwardHandAnchor;
  final bool allowModularWeapon;
  final WalkSplitSpec? walkSplit;
  final Offset? attackOrigin;

  const UnitSpriteSpec({
    required this.assetPath,
    required this.mode,
    required this.width,
    required this.height,
    this.tintColor,
    this.triggerHandAnchor,
    this.forwardHandAnchor,
    this.allowModularWeapon = false,
    this.walkSplit,
    this.attackOrigin,
  });
}

/// Maps playable scouts and bestiary enemies to their in-room pixel-art sprite
/// and animation archetype (keeping bunker OL-1 portraits separate).
class SpriteCatalog {
  SpriteCatalog._();

  static const _vanceWalkSplit = WalkSplitSpec(
    splitY: 0.665,
    splitX: 0.438,
    backHipX: 0.29,
    frontHipX: 0.59,
  );

  static const _shinaWalkSplit = WalkSplitSpec(
    splitY: 0.593,
    splitX: 0.440,
    backHipX: 0.30,
    frontHipX: 0.59,
  );

  static const _drifterWalkSplit = WalkSplitSpec(
    splitY: 0.715,
    splitX: 0.435,
    backHipX: 0.28,
    frontHipX: 0.62,
    minLegX: 0.13,
  );

  static const _sentryBotWalkSplit = WalkSplitSpec(
    splitY: 0.678,
    splitX: 0.408,
    backHipX: 0.26,
    frontHipX: 0.57,
  );

  static const _alleyCatWalkSplit = WalkSplitSpec(
    splitY: 0.772,
    splitX: 0.486,
    backHipX: 0.36,
    frontHipX: 0.62,
  );

  static const _scrapperWalkSplit = WalkSplitSpec(
    splitY: 0.602,
    splitX: 0.411,
    backHipX: 0.27,
    frontHipX: 0.56,
  );

  static const _raiderWalkSplit = WalkSplitSpec(
    splitY: 0.57,
    splitX: 0.45,
    backHipX: 0.31,
    frontHipX: 0.58,
  );

  static UnitSpriteSpec forHero(ScoutCharacter player) {
    final key = player.name.trim().toLowerCase();
    return switch (key) {
      'shina' => const UnitSpriteSpec(
          assetPath: 'assets/images/char/shina_body.png',
          mode: SpriteAnimMode.wholeBody,
          width: 34,
          height: 62,
          triggerHandAnchor: Offset(0.49, 0.36),
          forwardHandAnchor: Offset(0.87, 0.34),
          allowModularWeapon: true,
          walkSplit: _shinaWalkSplit,
        ),
      'drifter' => const UnitSpriteSpec(
          assetPath: 'assets/images/char/drifter_body.png',
          mode: SpriteAnimMode.wholeBody,
          width: 38,
          height: 64,
          triggerHandAnchor: Offset(0.45, 0.42),
          forwardHandAnchor: Offset(0.89, 0.39),
          allowModularWeapon: true,
          walkSplit: _drifterWalkSplit,
        ),
      'sentry bot' => const UnitSpriteSpec(
          assetPath: 'assets/images/char/sentry_bot_body.png',
          mode: SpriteAnimMode.heavy,
          width: 38,
          height: 66,
          triggerHandAnchor: Offset(0.50, 0.56),
          forwardHandAnchor: Offset(0.88, 0.52),
          allowModularWeapon: true,
          walkSplit: _sentryBotWalkSplit,
        ),
      'alley cat' => const UnitSpriteSpec(
          assetPath: 'assets/images/char/alley_cat_sprite.png',
          mode: SpriteAnimMode.wholeBody,
          width: 53,
          height: 56,
          walkSplit: _alleyCatWalkSplit,
          attackOrigin: Offset(0.94, 0.38),
        ),
      'vault intern' => const UnitSpriteSpec(
          assetPath: 'assets/images/char/vance_body.png',
          mode: SpriteAnimMode.wholeBody,
          width: 37,
          height: 62,
          tintColor: Color(0xFFCFD8DC),
          triggerHandAnchor: Offset(0.48, 0.43),
          forwardHandAnchor: Offset(0.90, 0.42),
          allowModularWeapon: true,
          walkSplit: _vanceWalkSplit,
        ),
      _ => const UnitSpriteSpec(
          assetPath: 'assets/images/char/vance_body.png',
          mode: SpriteAnimMode.wholeBody,
          width: 37,
          height: 62,
          triggerHandAnchor: Offset(0.48, 0.43),
          forwardHandAnchor: Offset(0.90, 0.42),
          allowModularWeapon: true,
          walkSplit: _vanceWalkSplit,
        ),
    };
  }

  static UnitSpriteSpec forEnemy(Enemy enemy) {
    return switch (enemy.kind) {
      EnemyKind.mutatedRat => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/mutated_rat.png',
          mode: SpriteAnimMode.quadruped,
          width: 69,
          height: 36,
          attackOrigin: Offset(0.94, 0.60),
        ),
      EnemyKind.feralHound => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/feral_hound.png',
          mode: SpriteAnimMode.quadruped,
          width: 71,
          height: 44,
          attackOrigin: Offset(0.94, 0.42),
        ),
      EnemyKind.scrapper => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/scrapper_body.png',
          mode: SpriteAnimMode.wholeBody,
          width: 37,
          height: 66,
          triggerHandAnchor: Offset(0.43, 0.46),
          forwardHandAnchor: Offset(0.86, 0.33),
          allowModularWeapon: true,
          walkSplit: _scrapperWalkSplit,
        ),
      EnemyKind.securityDrone => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/security_drone.png',
          mode: SpriteAnimMode.floating,
          width: 42,
          height: 44,
          attackOrigin: Offset(0.76, 0.90),
        ),
      EnemyKind.feralGhoul => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/feral_ghoul.png',
          mode: SpriteAnimMode.wholeBody,
          width: 67,
          height: 58,
          attackOrigin: Offset(0.94, 0.34),
        ),
      EnemyKind.featherlessTurkey => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/featherless_turkey.png',
          mode: SpriteAnimMode.wholeBody,
          width: 62,
          height: 72,
          attackOrigin: Offset(0.92, 0.48),
        ),
      EnemyKind.battlemech => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/battlemech.png',
          mode: SpriteAnimMode.heavy,
          width: 73,
          height: 76,
          attackOrigin: Offset(0.97, 0.48),
        ),
      EnemyKind.behemoth => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/behemoth.png',
          mode: SpriteAnimMode.heavy,
          width: 76,
          height: 74,
          attackOrigin: Offset(0.92, 0.46),
        ),
      EnemyKind.raiderEnforcer => const UnitSpriteSpec(
          assetPath: 'assets/images/enemies/raider_body.png',
          mode: SpriteAnimMode.wholeBody,
          width: 42,
          height: 66,
          triggerHandAnchor: Offset(0.46, 0.43),
          forwardHandAnchor: Offset(0.90, 0.39),
          allowModularWeapon: true,
          walkSplit: _raiderWalkSplit,
        ),
    };
  }
}
