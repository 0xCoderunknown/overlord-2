import 'dart:math';
import '../domain/models.dart';

enum CombatStatus {
  inProgress,
  victory,
  defeat,
}

class CombatRoundResult {
  final int playerDamageDealt;
  final int enemyDamageDealt;
  final int damageAbsorbedByArmor;
  final String narrative;
  final CombatStatus status;
  final bool heroCrit;
  final bool heroDodged;
  final bool pestBonus;

  const CombatRoundResult({
    required this.playerDamageDealt,
    required this.enemyDamageDealt,
    required this.damageAbsorbedByArmor,
    required this.narrative,
    required this.status,
    this.heroCrit = false,
    this.heroDodged = false,
    this.pestBonus = false,
  });
}

class CombatEngine {
  final ScoutCharacter player;
  final Enemy enemy;
  final Random rng;
  int roundCount = 0;
  bool lastPlayerStrikeCrit = false;
  bool lastPlayerStrikePest = false;

  CombatEngine({
    required this.player,
    required this.enemy,
    Random? random,
  }) : rng = random ?? Random();

  CombatStatus get status {
    if (player.isDead) return CombatStatus.defeat;
    if (enemy.isDead) return CombatStatus.victory;
    return CombatStatus.inProgress;
  }

  /// Executes a single exchange: Player attacks, then Enemy counter-attacks if alive.
  CombatRoundResult executeRound() {
    if (status != CombatStatus.inProgress) {
      return CombatRoundResult(
        playerDamageDealt: 0,
        enemyDamageDealt: 0,
        damageAbsorbedByArmor: 0,
        narrative: 'Combat already resolved.',
        status: status,
      );
    }
    final pDmg = executePlayerStrike();
    return executeEnemyStrike(pDmg);
  }

  /// 1. Player strikes the enemy
  int executePlayerStrike({double damageMultiplier = 1.0}) {
    if (status != CombatStatus.inProgress) return 0;
    roundCount++;
    lastPlayerStrikeCrit = false;
    lastPlayerStrikePest = false;
    int pDmg = player.rollDamage(rng);
    if (player.trait == ScoutTrait.ratHunter &&
        (enemy.kind == EnemyKind.mutatedRat ||
            enemy.kind == EnemyKind.feralHound)) {
      pDmg = max(1, (pDmg * 1.30).round());
      lastPlayerStrikePest = true;
    } else if (player.trait == ScoutTrait.veteran && rng.nextInt(100) < 20) {
      pDmg = max(1, (pDmg * 1.20).round());
      lastPlayerStrikeCrit = true;
    }
    if (damageMultiplier != 1.0) {
      pDmg = max(1, (pDmg * damageMultiplier).round());
    }
    enemy.currentHp = max(0, enemy.currentHp - pDmg);

    if (enemy.isDead) {
      player.gold += enemy.bountyGold;
    }
    return pDmg;
  }

  /// 2. Enemy retaliates if alive
  CombatRoundResult executeEnemyStrike(int pDmg) {
    if (enemy.isDead) {
      return CombatRoundResult(
        playerDamageDealt: pDmg,
        enemyDamageDealt: 0,
        damageAbsorbedByArmor: 0,
        narrative:
            '${player.name} struck ${enemy.name} for $pDmg DMG! Target eliminated! Bounty +${enemy.bountyGold} Gold awarded.',
        status: CombatStatus.victory,
        heroCrit: lastPlayerStrikeCrit,
        pestBonus: lastPlayerStrikePest,
      );
    }

    if (player.trait == ScoutTrait.agile && rng.nextInt(100) < 15) {
      return CombatRoundResult(
        playerDamageDealt: pDmg,
        enemyDamageDealt: 0,
        damageAbsorbedByArmor: 0,
        narrative:
            '${player.name} hit for $pDmg DMG and dodged ${enemy.name}\'s counter!',
        status: CombatStatus.inProgress,
        heroCrit: lastPlayerStrikeCrit,
        heroDodged: true,
        pestBonus: lastPlayerStrikePest,
      );
    }

    final rawEnemyDmg = enemy.rollDamage(rng);
    final armorDR = player.rollArmorReduction(rng);
    int netDmg = max(0, rawEnemyDmg - armorDR);
    if (netDmg > 0) {
      double mult = 1.0;
      if (player.vodkaActive) mult -= 0.30;
      if (player.vodkaAddicted) mult += 0.10;
      netDmg = max(1, (netDmg * mult).round());
    }
    player.currentHp = max(0, player.currentHp - netDmg);

    if (player.isDead) {
      return CombatRoundResult(
        playerDamageDealt: pDmg,
        enemyDamageDealt: netDmg,
        damageAbsorbedByArmor: armorDR,
        narrative:
            '${player.name} dealt $pDmg DMG. ${enemy.name} struck back for $rawEnemyDmg DMG (Armor blocked $armorDR). ${player.name} flatlined!',
        status: CombatStatus.defeat,
      );
    }

    return CombatRoundResult(
      playerDamageDealt: pDmg,
      enemyDamageDealt: netDmg,
      damageAbsorbedByArmor: armorDR,
      narrative:
          '${player.name} hit for $pDmg DMG. ${enemy.name} retaliated for $netDmg DMG ($armorDR absorbed).',
      status: CombatStatus.inProgress,
    );
  }

  bool useMedkit() {
    if (!player.canEmergencyHeal) {
      return false;
    }
    player.medkits--;
    player.heal(player.medkitHealAmount);
    return true;
  }

  bool usePsycho() {
    if (player.psychoActive) return false;
    player.psychoActive = true;
    return true;
  }
}
