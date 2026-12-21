import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'sprite_catalog.dart';
import 'weapon_catalog.dart';

/// Immutable frame snapshot computed by [SpriteMotionEngine].
/// Keeps timing, wind-up/cleave curves, gun recoil, and death collapse math
/// pure and unit-testable outside widget build methods.
class SpritePose {
  final double offsetX;
  final double offsetY;
  final double bodyAngle;
  final double scaleX;
  final double scaleY;
  final double weaponRecoilX;
  final double weaponAngleDelta;
  final double auraAlpha;
  final double vfxAlpha;
  final bool showAttackVfx;
  final double backLegAngle;
  final double frontLegAngle;
  final double backLegLiftY;
  final double frontLegLiftY;

  const SpritePose({
    this.offsetX = 0.0,
    this.offsetY = 0.0,
    this.bodyAngle = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.weaponRecoilX = 0.0,
    this.weaponAngleDelta = 0.0,
    this.auraAlpha = 0.0,
    this.vfxAlpha = 0.0,
    this.showAttackVfx = false,
    this.backLegAngle = 0.0,
    this.frontLegAngle = 0.0,
    this.backLegLiftY = 0.0,
    this.frontLegLiftY = 0.0,
  });

  Matrix4 toMatrix() => Matrix4.identity()
    ..translateByDouble(offsetX, offsetY, 0.0, 1.0)
    ..rotateZ(bodyAngle)
    ..scaleByDouble(scaleX, scaleY, 1.0, 1.0);
}

/// Pure motion engine computing per-frame poses for every [SpriteAnimMode].
///
/// Key attack feel:
/// - **Melee:** brief wind-up pullback (`0.0..0.28`), fast cleave strike
///   (`0.28..0.58`), crisp follow-through settle (`0.58..1.0`).
/// - **Ranged:** instant kickback snap (`0.0..0.20`), bright muzzle flash,
///   controlled barrel recovery (`0.20..1.0`).
class SpriteMotionEngine {
  SpriteMotionEngine._();

  /// Computes a normalized attack envelope in `[-0.35..1.0]` where negative
  /// values represent melee wind-up anticipation and positive values represent
  /// the strike/recoil peak.
  static double attackEnvelope({
    required double progress,
    required bool isRanged,
  }) {
    final t = progress.clamp(0.0, 1.0);
    if (t <= 0.0 || t >= 1.0) return 0.0;

    if (isRanged) {
      if (t < 0.18) {
        return Curves.easeOut.transform(t / 0.18);
      }
      return 1.0 - Curves.easeInOut.transform((t - 0.18) / 0.82);
    }

    // Melee: wind-up -> rapid cleave -> follow-through recover
    if (t < 0.28) {
      return -0.35 * sin((t / 0.28) * (pi / 2));
    }
    if (t < 0.56) {
      final k = (t - 0.28) / 0.28;
      return -0.35 + 1.35 * Curves.easeOutCubic.transform(k);
    }
    final recover = (t - 0.56) / 0.44;
    return 1.0 - Curves.easeInOut.transform(recover);
  }

  /// Evaluates the full pose for a unit at the given normalized controller values.
  static SpritePose evaluate({
    required SpriteAnimMode mode,
    required double spriteHeight,
    required double idleValue,
    required double walkValue,
    required double attackProgress,
    required double deathValue,
    required bool isWalking,
    required bool isShaking,
    required bool isLyingOnGround,
    required bool isRanged,
    required bool hasAura,
    bool hasSplitLegs = false,
    bool isThrust = false,
    WeaponMotionProfile? motionProfile,
    bool isUnarmedLunge = false,
  }) {
    final walkPhase = walkValue * 2 * pi;
    final breath = isLyingOnGround ? 0.0 : sin(idleValue * 2 * pi);
    final stride = (isWalking && !isLyingOnGround) ? sin(walkPhase) : 0.0;
    final cosStride = (isWalking && !isLyingOnGround) ? cos(walkPhase) : 0.0;
    final deathP =
        isLyingOnGround ? Curves.easeOut.transform(deathValue.clamp(0.0, 1.0)) : 0.0;
    final activeAttack = isLyingOnGround ? 0.0 : attackProgress.clamp(0.0, 1.0);
    final env = attackEnvelope(progress: activeAttack, isRanged: isRanged);
    final hitTilt = isShaking ? -0.10 : 0.0;

    final auraAlpha = (hasAura && deathP == 0.0)
        ? 0.20 + ((breath + 1.0) * 0.5) * 0.18
        : 0.0;

    // Show muzzle flash right on recoil kick; show red slash arc on cleave
    final bool showVfx;
    final double vfxAlpha;
    if (isRanged) {
      showVfx = activeAttack > 0.0 && activeAttack < 0.45;
      vfxAlpha = showVfx ? (1.0 - activeAttack / 0.45).clamp(0.0, 1.0) : 0.0;
    } else {
      showVfx = activeAttack >= 0.26 && activeAttack < 0.72;
      vfxAlpha = showVfx
          ? (1.0 - ((activeAttack - 0.26) / 0.46)).clamp(0.0, 1.0)
          : 0.0;
    }

    final profile = motionProfile ??
        (isThrust
            ? WeaponMotionProfile.thrustPoke
            : (isRanged
                ? WeaponMotionProfile.pistolSnap
                : WeaponMotionProfile.wideSweep));

    final (weaponRecoilX, weaponAngleDelta) = switch (profile) {
      WeaponMotionProfile.quickPop => (-env * 1.8, -env * 0.10),
      WeaponMotionProfile.pistolSnap => (-env * 3.0, -env * 0.18),
      WeaponMotionProfile.heavyBlast => (-env * 5.8, -env * 0.34),
      WeaponMotionProfile.burstRifle => (-env * 3.6, -env * 0.14),
      WeaponMotionProfile.beamPulse => (-env * 2.0, -env * 0.06),
      WeaponMotionProfile.heavySlam => (env * 2.4, env * 1.65),
      WeaponMotionProfile.wideSweep => (env * 3.2, env * 1.25),
      WeaponMotionProfile.thrustPoke => (env * 8.5, env * 0.14),
    };

    final strideAmp = mode == SpriteAnimMode.heavy ? 0.20 : 0.28;
    final liftAmp = mode == SpriteAnimMode.heavy ? 1.4 : 2.2;
    final canArticulate = hasSplitLegs && isWalking && !isLyingOnGround;
    final backLegAngle = canArticulate ? -stride * strideAmp : 0.0;
    final frontLegAngle = canArticulate ? stride * strideAmp : 0.0;
    final backLegLiftY = canArticulate ? -max(0.0, cosStride) * liftAmp : 0.0;
    final frontLegLiftY = canArticulate ? -max(0.0, -cosStride) * liftAmp : 0.0;

    // Slight short-circuit jitter for heavy robots/bosses during collapse
    final deathJitter = (deathP > 0.55 && deathP < 0.92)
        ? sin(deathP * 42.0) * 1.2
        : 0.0;
    // Small bounce settle when floating drone hits the concrete rail
    final droneDropY = deathP < 0.72
        ? (deathP / 0.72) * 30.0
        : 30.0 - sin(((deathP - 0.72) / 0.28) * pi) * 4.5;

    final lungeReach = isUnarmedLunge ? (mode == SpriteAnimMode.quadruped ? 18.0 : 14.0) : 0.0;

    final (offsetX, offsetY, bodyAngle, scaleX, scaleY) = switch (mode) {
      SpriteAnimMode.floating => (
          env * (isRanged ? -2.2 : (isUnarmedLunge ? lungeReach : 5.5)),
          -18.0 + breath * 3.5 + droneDropY,
          (isShaking ? -0.14 : 0.0) + env * 0.10 - deathP * 1.35,
          1.0,
          1.0 - deathP * 0.20,
        ),
      SpriteAnimMode.quadruped => (
          env * (isUnarmedLunge ? lungeReach : 7.5) - deathP * 6.0,
          (isWalking ? -stride.abs() * 3.2 : 0.0) +
              (isUnarmedLunge && env > 0 ? -env * 4.0 : 0.0) +
              deathP * spriteHeight * 0.22,
          hitTilt +
              (isWalking ? stride * 0.05 : 0.0) +
              env * (isUnarmedLunge ? 0.16 : 0.07) -
              deathP * 0.28,
          1.0 + breath * 0.015 + deathP * 0.10,
          1.0 - breath * 0.025 - deathP * 0.54,
        ),
      SpriteAnimMode.heavy => (
          env * (isRanged ? -1.8 : (isUnarmedLunge ? lungeReach : 5.0)) +
              deathJitter,
          (isWalking ? -stride.abs() * (hasSplitLegs ? 1.1 : 1.8) : 0.0) +
              deathP * spriteHeight * 0.24,
          (isShaking ? -0.05 : 0.0) +
              (isWalking
                  ? (hasSplitLegs ? 0.02 + stride * 0.015 : stride * 0.03)
                  : 0.0) +
              env * 0.06 -
              deathP * 1.32,
          1.0,
          1.0 + breath * 0.016 - deathP * 0.10,
        ),
      _ => (
          env * (isRanged ? -1.8 : (isUnarmedLunge ? lungeReach : 6.0)) -
              deathP * 5.0,
          (isWalking ? -stride.abs() * (hasSplitLegs ? 1.4 : 2.6) : 0.0) +
              deathP * spriteHeight * 0.24,
          hitTilt +
              (isWalking
                  ? (hasSplitLegs ? 0.035 + stride * 0.02 : 0.05 + stride * 0.04)
                  : 0.0) +
              env * (isRanged ? -0.04 : (isUnarmedLunge ? 0.18 : 0.11)) -
              deathP * 1.35,
          1.0,
          1.0 + breath * 0.022,
        ),
    };

    return SpritePose(
      offsetX: offsetX,
      offsetY: offsetY,
      bodyAngle: bodyAngle,
      scaleX: scaleX,
      scaleY: scaleY,
      weaponRecoilX: weaponRecoilX,
      weaponAngleDelta: weaponAngleDelta,
      auraAlpha: auraAlpha,
      vfxAlpha: vfxAlpha,
      showAttackVfx: showVfx,
      backLegAngle: backLegAngle,
      frontLegAngle: frontLegAngle,
      backLegLiftY: backLegLiftY,
      frontLegLiftY: frontLegLiftY,
    );
  }
}
