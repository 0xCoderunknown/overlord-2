import 'package:material_ui/material_ui.dart';
import '../../../domain/models.dart';

/// Visual specification for a modular side-view held weapon overlay.
/// All anchors are normalized `(0..1)` coordinates inside the weapon sprite.
class HeldWeaponSpec {
  final String assetPath;
  final double width;
  final double height;
  final Offset gripAnchor;
  final Offset muzzleAnchor;
  final bool isRanged;
  final bool isTwoHanded;
  final double restAngle;
  final Color? tintColor;

  const HeldWeaponSpec({
    required this.assetPath,
    required this.width,
    required this.height,
    required this.gripAnchor,
    required this.muzzleAnchor,
    required this.isRanged,
    this.isTwoHanded = false,
    this.restAngle = 0.0,
    this.tintColor,
  });
}

/// Maps equipped weapons and enemy loadouts to their ranged/melee behavior
/// and modular side-view held sprite overlay (`assets/images/weapons/`).
class WeaponCatalog {
  WeaponCatalog._();

  static const _rangedKeywords = [
    'pistol',
    'stapler',
    'staple',
    'nailgun',
    'rifle',
    'shotgun',
    'plasma',
    'torch',
    'gun',
    'laser',
    'cannon',
    'smg',
  ];

  static const HeldWeaponSpec stapleGun = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/staple_gun.png',
    width: 17,
    height: 12.5,
    gripAnchor: Offset(0.35, 0.56),
    muzzleAnchor: Offset(0.98, 0.58),
    isRanged: true,
  );

  static const HeldWeaponSpec pipePistol = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/pipe_pistol.png',
    width: 23,
    height: 12.5,
    gripAnchor: Offset(0.18, 0.65),
    muzzleAnchor: Offset(0.98, 0.36),
    isRanged: true,
  );

  static const HeldWeaponSpec nailgun = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/nailgun.png',
    width: 26,
    height: 15.5,
    gripAnchor: Offset(0.23, 0.62),
    muzzleAnchor: Offset(0.98, 0.30),
    isRanged: true,
    isTwoHanded: true,
  );

  static const HeldWeaponSpec plasmaTorch = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/plasma_torch.png',
    width: 29,
    height: 13.5,
    gripAnchor: Offset(0.24, 0.68),
    muzzleAnchor: Offset(0.98, 0.38),
    isRanged: true,
    isTwoHanded: true,
  );

  static const HeldWeaponSpec shotgun = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/shotgun.png',
    width: 34,
    height: 8.5,
    gripAnchor: Offset(0.31, 0.62),
    muzzleAnchor: Offset(0.99, 0.32),
    isRanged: true,
    isTwoHanded: true,
  );

  static const HeldWeaponSpec serviceRifle = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/service_rifle.png',
    width: 37,
    height: 13.5,
    gripAnchor: Offset(0.28, 0.66),
    muzzleAnchor: Offset(0.99, 0.37),
    isRanged: true,
    isTwoHanded: true,
  );

  static const HeldWeaponSpec rebarClub = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/rebar_club.png',
    width: 30,
    height: 32,
    gripAnchor: Offset(0.20, 0.78),
    muzzleAnchor: Offset(0.86, 0.22),
    isRanged: false,
  );

  // Temporary distinct-tint fallbacks until dedicated melee sprites finish
  // after image quota reset (`nail_bat`, `lead_pipe`, `battery_arc`).
  static const HeldWeaponSpec nailBatFallback = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/rebar_club.png',
    width: 30,
    height: 32,
    gripAnchor: Offset(0.20, 0.78),
    muzzleAnchor: Offset(0.86, 0.22),
    isRanged: false,
    tintColor: Color(0xFFD7B899),
  );

  static const HeldWeaponSpec batteryFallback = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/rebar_club.png',
    width: 28,
    height: 30,
    gripAnchor: Offset(0.20, 0.78),
    muzzleAnchor: Offset(0.86, 0.22),
    isRanged: false,
    tintColor: Color(0xFF9BE7FF),
  );

  /// Returns `true` when [weapon] should animate with gun recoil + muzzle flash,
  /// and `false` for melee swing + red slash arc.
  static bool isRangedWeapon(EquipmentItem? weapon) {
    if (weapon == null) return false;
    final haystack = '${weapon.id} ${weapon.name}'.toLowerCase();
    for (final kw in _rangedKeywords) {
      if (haystack.contains(kw)) return true;
    }
    return false;
  }

  /// Resolves the modular held weapon overlay for a scout's equipped weapon.
  /// Returns `null` for natural/unarmed weapons (like Alley Cat's Razor Claws).
  static HeldWeaponSpec? forEquipment(EquipmentItem? weapon) {
    if (weapon == null) return null;
    final key = '${weapon.id} ${weapon.name}'.toLowerCase();
    if (key.contains('claw')) return null;
    if (key.contains('stapler') || key.contains('staple')) return stapleGun;
    if (key.contains('nailgun')) return nailgun;
    if (key.contains('plasma') || key.contains('torch')) return plasmaTorch;
    if (key.contains('shotgun')) return shotgun;
    if (key.contains('rifle')) return serviceRifle;
    if (key.contains('pistol')) return pipePistol;
    if (key.contains('battery')) return batteryFallback;
    if (key.contains('bat')) return nailBatFallback;
    if (key.contains('rebar') || key.contains('pipe') || key.contains('club')) {
      return rebarClub;
    }
    return isRangedWeapon(weapon) ? pipePistol : rebarClub;
  }

  /// Resolves the held weapon overlay for humanoid enemies that use modular bodies.
  static HeldWeaponSpec? forEnemy(Enemy enemy) {
    final key = enemy.name.trim().toLowerCase();
    if (key.contains('scrapper')) {
      return enemy.isBoss ? shotgun : rebarClub;
    }
    return null;
  }

  /// Returns `true` for enemies equipped with ranged firearms/lasers.
  static bool isRangedForEnemy(Enemy enemy) {
    final key = enemy.name.trim().toLowerCase();
    if (key.contains('scrapper')) return enemy.isBoss;
    return key.contains('drone') ||
        key.contains('battlemech') ||
        key.contains('mech') ||
        key.contains('raider') ||
        key.contains('enforcer');
  }
}
