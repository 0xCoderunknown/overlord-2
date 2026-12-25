import 'models.dart';

/// Canonical visual/behavior archetype for weapons so room overlays, ranged
/// animations, and Backpack/Armory cards resolve from one source of truth
/// instead of duplicating name-substring checks across layers.
enum WeaponVisual {
  none,
  stapleGun,
  pipePistol,
  nailgun,
  plasmaTorch,
  shotgun,
  serviceRifle,
  rebarClub,
  leadPipe,
  nailBat,
  battery,
}

class WeaponVisualResolver {
  WeaponVisualResolver._();

  static const Map<String, WeaponVisual> _byId = {
    'wpn_claws': WeaponVisual.none,
    'w_stapler': WeaponVisual.stapleGun,
    'wpn_pipe_pistol': WeaponVisual.pipePistol,
    'w_pipe_pistol': WeaponVisual.pipePistol,
    'w_nailgun': WeaponVisual.nailgun,
    'w_plasma_torch': WeaponVisual.plasmaTorch,
    'w_shotgun': WeaponVisual.shotgun,
    'w_service_rifle': WeaponVisual.serviceRifle,
    'w_rebar': WeaponVisual.rebarClub,
    'w_nail_bat': WeaponVisual.nailBat,
    'wpn_battery': WeaponVisual.battery,
  };

  static final RegExp _rangedWords = RegExp(
    r'\b(pistol|stapler|staple|nailgun|rifle|shotgun|plasma|torch|gun|laser|cannon|smg)\b',
  );
  static final RegExp _meleeWords = RegExp(r'\b(rebar|pipe|club|bat)\b');

  static WeaponVisual fromEquipment(EquipmentItem? weapon) {
    if (weapon == null) return WeaponVisual.none;
    final exact = _byId[weapon.id];
    if (exact != null) return exact;

    // Fallback for imported vault archive / custom weapons not in _byId.
    final key = '${weapon.id} ${weapon.name}'.toLowerCase();
    if (RegExp(r'\bclaw(s)?\b').hasMatch(key)) return WeaponVisual.none;
    if (RegExp(r'\bstaple(r)?\b').hasMatch(key)) return WeaponVisual.stapleGun;
    if (RegExp(r'\bnailgun\b').hasMatch(key)) return WeaponVisual.nailgun;
    if (RegExp(r'\b(plasma|torch)\b').hasMatch(key)) {
      return WeaponVisual.plasmaTorch;
    }
    if (RegExp(r'\bshotgun\b').hasMatch(key)) return WeaponVisual.shotgun;
    if (RegExp(r'\brifle\b').hasMatch(key)) return WeaponVisual.serviceRifle;
    if (RegExp(r'\bpistol\b').hasMatch(key)) return WeaponVisual.pipePistol;
    if (RegExp(r'\bbattery\b').hasMatch(key)) return WeaponVisual.battery;
    if (RegExp(r'\bbat\b').hasMatch(key)) return WeaponVisual.nailBat;
    if (RegExp(r'\bpipe\b').hasMatch(key)) return WeaponVisual.leadPipe;
    if (_meleeWords.hasMatch(key)) return WeaponVisual.rebarClub;
    return _rangedWords.hasMatch(key)
        ? WeaponVisual.pipePistol
        : WeaponVisual.rebarClub;
  }

  static bool isRanged(EquipmentItem? weapon) {
    if (weapon == null) return false;
    return switch (fromEquipment(weapon)) {
      WeaponVisual.stapleGun ||
      WeaponVisual.pipePistol ||
      WeaponVisual.nailgun ||
      WeaponVisual.plasmaTorch ||
      WeaponVisual.shotgun ||
      WeaponVisual.serviceRifle => true,
      WeaponVisual.none ||
      WeaponVisual.rebarClub ||
      WeaponVisual.leadPipe ||
      WeaponVisual.nailBat ||
      WeaponVisual.battery => false,
    };
  }

  /// Resolves the UI card sprite path for weapon items in Backpack/Armory.
  static String assetPathFor(EquipmentItem eq) {
    return switch (fromEquipment(eq)) {
      WeaponVisual.stapleGun => 'assets/images/weapons/staple_gun.png',
      WeaponVisual.pipePistol => 'assets/images/weapons/pipe_pistol.png',
      WeaponVisual.nailgun => 'assets/images/weapons/nailgun.png',
      WeaponVisual.plasmaTorch => 'assets/images/weapons/plasma_torch.png',
      WeaponVisual.shotgun => 'assets/images/weapons/shotgun.png',
      WeaponVisual.serviceRifle => 'assets/images/weapons/service_rifle.png',
      WeaponVisual.rebarClub => 'assets/images/weapons/rebar_club.png',
      WeaponVisual.leadPipe => 'assets/images/weapons/lead_pipe.png',
      WeaponVisual.nailBat => 'assets/images/weapons/nail_bat.png',
      WeaponVisual.battery => 'assets/images/weapons/battery_arc.png',
      WeaponVisual.none => eq.id == 'wpn_claws'
          ? 'assets/images/char/alley_cat_sprite.png'
          : (eq.maxStat >= 16
              ? 'assets/images/items/weapon.png'
              : 'assets/images/items/pistol.png'),
    };
  }
}
