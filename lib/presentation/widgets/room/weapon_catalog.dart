import 'package:material_ui/material_ui.dart';
import '../../../domain/models.dart';
import '../../../domain/weapon_visual.dart';

/// Motion & recoil profile for modular held weapons.
enum WeaponMotionProfile {
  quickPop,
  pistolSnap,
  heavyBlast,
  burstRifle,
  beamPulse,
  heavySlam,
  wideSweep,
  thrustPoke,
}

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
  final bool isThrust;
  final Color? flashColor;
  final WeaponMotionProfile motionProfile;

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
    this.isThrust = false,
    this.flashColor,
    this.motionProfile = WeaponMotionProfile.pistolSnap,
  });
}

/// Maps equipped weapons and enemy loadouts to their ranged/melee behavior
/// and modular side-view held sprite overlay (`assets/images/weapons/`),
/// backed by [WeaponVisualResolver] and [EnemyKind].
class WeaponCatalog {
  WeaponCatalog._();

  static const HeldWeaponSpec stapleGun = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/staple_gun.png',
    width: 17,
    height: 12.5,
    gripAnchor: Offset(0.35, 0.56),
    muzzleAnchor: Offset(0.98, 0.58),
    isRanged: true,
    motionProfile: WeaponMotionProfile.quickPop,
  );

  static const HeldWeaponSpec pipePistol = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/pipe_pistol.png',
    width: 23,
    height: 12.5,
    gripAnchor: Offset(0.18, 0.65),
    muzzleAnchor: Offset(0.98, 0.36),
    isRanged: true,
    motionProfile: WeaponMotionProfile.pistolSnap,
  );

  static const HeldWeaponSpec nailgun = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/nailgun.png',
    width: 26,
    height: 15.5,
    gripAnchor: Offset(0.23, 0.62),
    muzzleAnchor: Offset(0.98, 0.30),
    isRanged: true,
    isTwoHanded: true,
    motionProfile: WeaponMotionProfile.burstRifle,
  );

  static const HeldWeaponSpec plasmaTorch = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/plasma_torch.png',
    width: 29,
    height: 13.5,
    gripAnchor: Offset(0.24, 0.68),
    muzzleAnchor: Offset(0.98, 0.38),
    isRanged: true,
    isTwoHanded: true,
    motionProfile: WeaponMotionProfile.beamPulse,
  );

  static const HeldWeaponSpec shotgun = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/shotgun.png',
    width: 34,
    height: 8.5,
    gripAnchor: Offset(0.31, 0.62),
    muzzleAnchor: Offset(0.99, 0.32),
    isRanged: true,
    isTwoHanded: true,
    motionProfile: WeaponMotionProfile.heavyBlast,
  );

  static const HeldWeaponSpec serviceRifle = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/service_rifle.png',
    width: 37,
    height: 13.5,
    gripAnchor: Offset(0.28, 0.66),
    muzzleAnchor: Offset(0.99, 0.37),
    isRanged: true,
    isTwoHanded: true,
    motionProfile: WeaponMotionProfile.burstRifle,
  );

  static const HeldWeaponSpec rebarClub = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/rebar_club.png',
    width: 30,
    height: 32,
    gripAnchor: Offset(0.20, 0.78),
    muzzleAnchor: Offset(0.86, 0.22),
    isRanged: false,
    motionProfile: WeaponMotionProfile.wideSweep,
  );

  // Temporary distinct-tint fallbacks until dedicated melee sprites finish
  static const HeldWeaponSpec leadPipe = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/lead_pipe.png',
    width: 33.5,
    height: 32,
    gripAnchor: Offset(0.20, 0.78),
    muzzleAnchor: Offset(0.82, 0.22),
    isRanged: false,
    motionProfile: WeaponMotionProfile.heavySlam,
  );

  static const HeldWeaponSpec nailBat = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/nail_bat.png',
    width: 31.5,
    height: 32,
    gripAnchor: Offset(0.20, 0.78),
    muzzleAnchor: Offset(0.84, 0.20),
    isRanged: false,
    motionProfile: WeaponMotionProfile.heavySlam,
  );

  static const HeldWeaponSpec batteryArc = HeldWeaponSpec(
    assetPath: 'assets/images/weapons/battery_arc.png',
    width: 29.5,
    height: 32,
    gripAnchor: Offset(0.20, 0.78),
    muzzleAnchor: Offset(0.86, 0.14),
    isRanged: false,
    isThrust: true,
    flashColor: Color(0xFF00E5FF),
  );

  /// Returns `true` when [weapon] should animate with gun recoil + muzzle flash,
  /// and `false` for melee swing + red slash arc.
  static bool isRangedWeapon(EquipmentItem? weapon) =>
      WeaponVisualResolver.isRanged(weapon);

  /// Resolves the modular held weapon overlay for a scout's equipped weapon.
  /// Returns `null` for natural/unarmed weapons (like Alley Cat's Razor Claws).
  static HeldWeaponSpec? forEquipment(EquipmentItem? weapon) {
    return switch (WeaponVisualResolver.fromEquipment(weapon)) {
      WeaponVisual.none => null,
      WeaponVisual.stapleGun => stapleGun,
      WeaponVisual.pipePistol => pipePistol,
      WeaponVisual.nailgun => nailgun,
      WeaponVisual.plasmaTorch => plasmaTorch,
      WeaponVisual.shotgun => shotgun,
      WeaponVisual.serviceRifle => serviceRifle,
      WeaponVisual.rebarClub => rebarClub,
      WeaponVisual.leadPipe => leadPipe,
      WeaponVisual.nailBat => nailBat,
      WeaponVisual.battery => batteryArc,
    };
  }

  /// Resolves the held weapon overlay for humanoid enemies that use modular bodies.
  static HeldWeaponSpec? forEnemy(Enemy enemy) {
    return switch (enemy.kind) {
      EnemyKind.scrapper => enemy.isBoss ? shotgun : leadPipe,
      EnemyKind.raiderEnforcer => shotgun,
      _ => null,
    };
  }

  /// Returns `true` for enemies equipped with ranged firearms/lasers.
  static bool isRangedForEnemy(Enemy enemy) {
    return switch (enemy.kind) {
      EnemyKind.scrapper => enemy.isBoss,
      EnemyKind.securityDrone ||
      EnemyKind.battlemech ||
      EnemyKind.raiderEnforcer => true,
      EnemyKind.mutatedRat ||
      EnemyKind.feralHound ||
      EnemyKind.feralGhoul ||
      EnemyKind.featherlessTurkey ||
      EnemyKind.behemoth => false,
    };
  }
}
