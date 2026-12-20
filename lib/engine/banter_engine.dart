import '../data/banter_database.dart';
import '../domain/models.dart';

enum EnemySpeakerKind {
  animal,
  ghoul,
  human,
  robot,
  boss,
}

enum ScoutSpeakerKind {
  human,
  robot,
  cat,
}

class BanterExchange {
  final String enemyLine;
  final String heroLine;

  const BanterExchange({
    required this.enemyLine,
    required this.heroLine,
  });

  factory BanterExchange.fromPair(BanterPair pair) {
    return BanterExchange(enemyLine: pair.enemy, heroLine: pair.hero);
  }

  String get formatted => '$enemyLine — $heroLine';
}

class BanterEngine {
  BanterEngine._();

  static EnemySpeakerKind classify(Enemy enemy) {
    return switch (enemy.kind) {
      EnemyKind.securityDrone || EnemyKind.battlemech => EnemySpeakerKind.robot,
      EnemyKind.featherlessTurkey ||
      EnemyKind.mutatedRat ||
      EnemyKind.feralHound => EnemySpeakerKind.animal,
      EnemyKind.feralGhoul => EnemySpeakerKind.ghoul,
      EnemyKind.behemoth => EnemySpeakerKind.boss,
      EnemyKind.scrapper || EnemyKind.raiderEnforcer =>
        enemy.isBoss ? EnemySpeakerKind.boss : EnemySpeakerKind.human,
    };
  }

  static ScoutSpeakerKind classifyScout(String scoutName) {
    final key = scoutName.trim().toLowerCase();
    if (key.contains('sentry') || key.contains('bot')) {
      return ScoutSpeakerKind.robot;
    }
    if (key.contains('cat')) {
      return ScoutSpeakerKind.cat;
    }
    return ScoutSpeakerKind.human;
  }

  static BanterExchange buildExchange({
    required Enemy enemy,
    required int round,
    required bool isLowHp,
    int seed = 0,
    String scoutName = '',
  }) {
    final kind = classify(enemy);
    final scoutKind = classifyScout(scoutName);

    if (kind == EnemySpeakerKind.robot && scoutKind == ScoutSpeakerKind.robot) {
      return _resolveRobotVsRobot(round, isLowHp, seed);
    }

    final raw = switch (kind) {
      EnemySpeakerKind.animal => _resolveAnimal(enemy, round, isLowHp, seed),
      EnemySpeakerKind.ghoul => _resolveGhoul(round, isLowHp, seed),
      EnemySpeakerKind.robot => _resolveRobot(round, isLowHp, seed),
      EnemySpeakerKind.boss => _resolveBoss(round, isLowHp, seed),
      EnemySpeakerKind.human => _resolveHuman(round, isLowHp, seed),
    };

    if (scoutKind == ScoutSpeakerKind.human) return raw;

    return BanterExchange(
      enemyLine: raw.enemyLine,
      heroLine: _heroOverrideFor(scoutKind, enemy, kind, round, isLowHp, seed),
    );
  }

  static String _heroOverrideFor(
    ScoutSpeakerKind scoutKind,
    Enemy enemy,
    EnemySpeakerKind enemyKind,
    int round,
    bool isLowHp,
    int seed,
  ) {
    if (scoutKind == ScoutSpeakerKind.robot) {
      if (isLowHp) return BanterDatabase.sentryBotLowHp;
      if (enemy.kind == EnemyKind.featherlessTurkey) {
        return BanterDatabase.sentryBotVsTurkey;
      }
      final pool = switch (enemyKind) {
        EnemySpeakerKind.human => BanterDatabase.sentryBotVsHuman,
        EnemySpeakerKind.animal => BanterDatabase.sentryBotVsAnimal,
        EnemySpeakerKind.ghoul => BanterDatabase.sentryBotVsGhoul,
        EnemySpeakerKind.boss => BanterDatabase.sentryBotVsBoss,
        EnemySpeakerKind.robot => BanterDatabase.sentryBotReplies,
      };
      return pool[(seed + round) % pool.length];
    }
    if (isLowHp) return BanterDatabase.alleyCatLowHp;
    final pool = BanterDatabase.alleyCatReplies;
    return pool[(seed + round) % pool.length];
  }

  static BanterExchange _resolveRobotVsRobot(int round, bool isLowHp, int seed) {
    if (isLowHp) return BanterExchange.fromPair(BanterDatabase.robotVsRobotLowHp);
    if (round <= 1) {
      final pool = BanterDatabase.robotVsRobotRound1;
      return BanterExchange.fromPair(pool[seed % pool.length]);
    }
    final later = [
      ...BanterDatabase.robotVsRobotRound2,
      ...BanterDatabase.robotVsRobotRound1,
    ];
    return BanterExchange.fromPair(later[(seed + round) % later.length]);
  }

  static BanterExchange _resolveGhoul(int round, bool isLowHp, int seed) {
    if (round <= 1) {
      final pool = BanterDatabase.ghoulRound1;
      return BanterExchange.fromPair(pool[seed % pool.length]);
    }
    if (isLowHp) return BanterExchange.fromPair(BanterDatabase.ghoulLowHp);
    final later = [...BanterDatabase.ghoulRound2, ...BanterDatabase.ghoulRound3];
    return BanterExchange.fromPair(later[(seed + round) % later.length]);
  }

  static BanterExchange _resolveAnimal(
    Enemy enemy,
    int round,
    bool isLowHp,
    int seed,
  ) {
    if (round <= 1) {
      if (enemy.kind == EnemyKind.featherlessTurkey) {
        final pool = BanterDatabase.turkeyOpening;
        return BanterExchange.fromPair(pool[seed % pool.length]);
      }
      final pool = BanterDatabase.animalRound1;
      return BanterExchange.fromPair(pool[seed % pool.length]);
    }
    if (isLowHp && round == 2) {
      return BanterExchange.fromPair(BanterDatabase.animalLowHp);
    }
    if (round == 2) {
      final pool = BanterDatabase.animalRound2;
      return BanterExchange.fromPair(pool[seed % pool.length]);
    }
    final pool = [
      ...BanterDatabase.animalRound3,
      ...BanterDatabase.animalRound2,
      BanterDatabase.animalLowHp,
    ];
    return BanterExchange.fromPair(pool[(seed + round) % pool.length]);
  }

  static BanterExchange _resolveHuman(int round, bool isLowHp, int seed) {
    if (round <= 1) {
      final pool = BanterDatabase.humanRound1;
      return BanterExchange.fromPair(pool[seed % pool.length]);
    }
    if (isLowHp && round == 2) {
      return BanterExchange.fromPair(BanterDatabase.humanLowHp);
    }
    if (round == 2) {
      final pool = BanterDatabase.humanRound2;
      return BanterExchange.fromPair(pool[seed % pool.length]);
    }
    final pool = [
      ...BanterDatabase.humanRound3,
      ...BanterDatabase.humanRound2,
      BanterDatabase.humanLowHp,
    ];
    return BanterExchange.fromPair(pool[(seed + round) % pool.length]);
  }

  static BanterExchange _resolveRobot(int round, bool isLowHp, int seed) {
    if (round <= 1) {
      final pool = BanterDatabase.robotRound1;
      return BanterExchange.fromPair(pool[seed % pool.length]);
    }
    if (isLowHp) return BanterExchange.fromPair(BanterDatabase.robotLowHp);
    final pool = [
      ...BanterDatabase.robotRound2,
      ...BanterDatabase.robotRound3,
    ];
    return BanterExchange.fromPair(pool[(seed + round) % pool.length]);
  }

  static BanterExchange _resolveBoss(int round, bool isLowHp, int seed) {
    if (round <= 1) {
      final pool = BanterDatabase.bossRound1;
      return BanterExchange.fromPair(pool[seed % pool.length]);
    }
    if (isLowHp) return BanterExchange.fromPair(BanterDatabase.bossLowHp);
    final pool = [
      ...BanterDatabase.bossRound2,
      ...BanterDatabase.bossRound3,
    ];
    return BanterExchange.fromPair(pool[(seed + round) % pool.length]);
  }

  static String emptyScrapQuip(int seed) {
    final pool = BanterDatabase.emptyScrapQuips;
    return pool[seed % pool.length];
  }
}
