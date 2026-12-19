import 'package:material_ui/material_ui.dart';
import '../../../domain/models.dart';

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

  const UnitSpriteSpec({
    required this.assetPath,
    required this.mode,
    required this.width,
    required this.height,
    this.tintColor,
    this.triggerHandAnchor,
    this.forwardHandAnchor,
    this.allowModularWeapon = false,
  });
}

/// Maps playable scouts and bestiary enemies to their in-room pixel-art sprite
/// and animation archetype (keeping bunker OL-1 portraits separate).
class SpriteCatalog {
  SpriteCatalog._();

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
        ),
      'drifter' => const UnitSpriteSpec(
          assetPath: 'assets/images/char/drifter_body.png',
          mode: SpriteAnimMode.wholeBody,
          width: 38,
          height: 64,
          triggerHandAnchor: Offset(0.45, 0.42),
          forwardHandAnchor: Offset(0.89, 0.39),
          allowModularWeapon: true,
        ),
      'sentry bot' => const UnitSpriteSpec(
          assetPath: 'assets/images/char/sentry_bot_body.png',
          mode: SpriteAnimMode.heavy,
          width: 38,
          height: 66,
          triggerHandAnchor: Offset(0.50, 0.56),
          forwardHandAnchor: Offset(0.88, 0.52),
          allowModularWeapon: true,
        ),
      'alley cat' => const UnitSpriteSpec(
          assetPath: 'assets/images/char/alley_cat_sprite.png',
          mode: SpriteAnimMode.wholeBody,
          width: 53,
          height: 56,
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
        ),
      _ => const UnitSpriteSpec(
          assetPath: 'assets/images/char/vance_body.png',
          mode: SpriteAnimMode.wholeBody,
          width: 37,
          height: 62,
          triggerHandAnchor: Offset(0.48, 0.43),
          forwardHandAnchor: Offset(0.90, 0.42),
          allowModularWeapon: true,
        ),
    };
  }

  static UnitSpriteSpec forEnemy(Enemy enemy) {
    final key = enemy.name.trim().toLowerCase();
    if (key.contains('rat')) {
      return const UnitSpriteSpec(
        assetPath: 'assets/images/enemies/mutated_rat.png',
        mode: SpriteAnimMode.quadruped,
        width: 69,
        height: 36,
      );
    }
    if (key.contains('hound')) {
      return const UnitSpriteSpec(
        assetPath: 'assets/images/enemies/feral_hound.png',
        mode: SpriteAnimMode.quadruped,
        width: 71,
        height: 44,
      );
    }
    if (key.contains('scrapper')) {
      return const UnitSpriteSpec(
        assetPath: 'assets/images/enemies/scrapper_body.png',
        mode: SpriteAnimMode.wholeBody,
        width: 37,
        height: 66,
        triggerHandAnchor: Offset(0.43, 0.46),
        forwardHandAnchor: Offset(0.86, 0.33),
        allowModularWeapon: true,
      );
    }
    if (key.contains('drone')) {
      return const UnitSpriteSpec(
        assetPath: 'assets/images/enemies/security_drone.png',
        mode: SpriteAnimMode.floating,
        width: 52,
        height: 54,
      );
    }
    if (key.contains('ghoul')) {
      return const UnitSpriteSpec(
        assetPath: 'assets/images/enemies/feral_ghoul.png',
        mode: SpriteAnimMode.wholeBody,
        width: 67,
        height: 58,
      );
    }
    if (key.contains('turkey')) {
      return const UnitSpriteSpec(
        assetPath: 'assets/images/enemies/featherless_turkey.png',
        mode: SpriteAnimMode.wholeBody,
        width: 62,
        height: 72,
      );
    }
    if (key.contains('battlemech') || key.contains('mech')) {
      return const UnitSpriteSpec(
        assetPath: 'assets/images/enemies/battlemech.png',
        mode: SpriteAnimMode.heavy,
        width: 73,
        height: 76,
      );
    }
    if (key.contains('behemoth')) {
      return const UnitSpriteSpec(
        assetPath: 'assets/images/enemies/behemoth.png',
        mode: SpriteAnimMode.heavy,
        width: 76,
        height: 74,
      );
    }
    return const UnitSpriteSpec(
      assetPath: 'assets/images/enemy.png',
      mode: SpriteAnimMode.humanoid,
      width: 62,
      height: 66,
    );
  }
}
