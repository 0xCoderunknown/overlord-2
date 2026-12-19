import '../domain/models.dart';

/// Bestiary definitions (Tier 1 to Tier 4 Apex Bosses).
class EnemiesData {
  EnemiesData._();

  static List<Enemy> getTier1Enemies() => [
        Enemy(
          name: 'Mutated Rat',
          kind: EnemyKind.mutatedRat,
          maxHp: 22,
          minDamage: 5,
          maxDamage: 9,
          bountyGold: 8,
          description: 'Ankle-biters the size of a bulldog. Ravenous and quick.',
        ),
        Enemy(
          name: 'Feral Hound',
          kind: EnemyKind.feralHound,
          maxHp: 28,
          minDamage: 7,
          maxDamage: 11,
          bountyGold: 12,
          description: 'Fast, erratic, and snaps straight for unarmored limbs.',
        ),
      ];

  static List<Enemy> getTier2Enemies() => [
        Enemy(
          name: 'Desperate Scrapper',
          kind: EnemyKind.scrapper,
          maxHp: 36,
          minDamage: 9,
          maxDamage: 14,
          bountyGold: 16,
          description: 'Swinging heavy lead pipes. Desperation makes them reckless.',
        ),
        Enemy(
          name: 'Raider Enforcer',
          kind: EnemyKind.raiderEnforcer,
          maxHp: 44,
          minDamage: 11,
          maxDamage: 16,
          bountyGold: 22,
          description: 'Carries a crude shotgun. Heavy armor recommended.',
        ),
      ];

  static List<Enemy> getTier3Enemies() => [
        Enemy(
          name: 'Security Drone',
          kind: EnemyKind.securityDrone,
          maxHp: 52,
          minDamage: 13,
          maxDamage: 19,
          bountyGold: 30,
          description: 'Pre-war automated patrol drone. Cold and laser-accurate.',
        ),
        Enemy(
          name: 'Feral Ghoul Pack',
          kind: EnemyKind.feralGhoul,
          maxHp: 48,
          minDamage: 12,
          maxDamage: 17,
          bountyGold: 26,
          description: 'Irradiated human remnants attacking in manic bursts.',
        ),
      ];

  static List<Enemy> getApexBosses() => [
        Enemy(
          name: 'Featherless Turkey',
          kind: EnemyKind.featherlessTurkey,
          maxHp: 75,
          minDamage: 15,
          maxDamage: 22,
          bountyGold: 75,
          isBoss: true,
          description:
              'Apex wasteland predator. It knows martial arts. May God have mercy.',
        ),
        Enemy(
          name: 'Pre-War Battlemech',
          kind: EnemyKind.battlemech,
          maxHp: 85,
          minDamage: 16,
          maxDamage: 24,
          bountyGold: 100,
          isBoss: true,
          description:
              'Heavy military security titan with malfunctioning target arrays.',
        ),
        Enemy(
          name: 'Irradiated Behemoth',
          kind: EnemyKind.behemoth,
          maxHp: 80,
          minDamage: 15,
          maxDamage: 23,
          bountyGold: 90,
          isBoss: true,
          description:
              'A hulking mass of irradiated muscle and rusted scrap plates.',
        ),
      ];
}
