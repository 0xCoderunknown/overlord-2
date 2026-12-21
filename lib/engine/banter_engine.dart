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

  static String _pickLine(
    List<String> pool,
    int index,
    Set<String>? usedLines,
  ) {
    if (usedLines != null) {
      for (int offset = 0; offset < pool.length; offset++) {
        final candidate = pool[(index + offset) % pool.length];
        if (!usedLines.contains(candidate)) {
          usedLines.add(candidate);
          return candidate;
        }
      }
    }
    return pool[index % pool.length];
  }

  static BanterPair _pickPair(
    List<BanterPair> pool,
    int index,
    Set<String>? usedLines,
  ) {
    if (usedLines != null) {
      for (int offset = 0; offset < pool.length; offset++) {
        final candidate = pool[(index + offset) % pool.length];
        final key = '${candidate.enemy}|${candidate.hero}';
        if (!usedLines.contains(key)) {
          usedLines.add(key);
          return candidate;
        }
      }
    }
    return pool[index % pool.length];
  }

  static BanterExchange buildExchange({
    required Enemy enemy,
    required int round,
    required bool isLowHp,
    int seed = 0,
    String scoutName = '',
    Set<String>? usedLines,
  }) {
    final kind = classify(enemy);
    final scoutKind = classifyScout(scoutName);

    if (kind == EnemySpeakerKind.robot && scoutKind == ScoutSpeakerKind.robot) {
      return _resolveRobotVsRobot(round, isLowHp, seed, usedLines);
    }

    final raw = switch (kind) {
      EnemySpeakerKind.animal =>
        _resolveAnimal(enemy, round, isLowHp, seed, usedLines),
      EnemySpeakerKind.ghoul => _resolveGhoul(round, isLowHp, seed, usedLines),
      EnemySpeakerKind.robot => _resolveRobot(round, isLowHp, seed, usedLines),
      EnemySpeakerKind.boss => _resolveBoss(round, isLowHp, seed, usedLines),
      EnemySpeakerKind.human => _resolveHuman(round, isLowHp, seed, usedLines),
    };

    if (scoutKind == ScoutSpeakerKind.human) return raw;

    return BanterExchange(
      enemyLine: raw.enemyLine,
      heroLine: _heroOverrideFor(
        scoutKind,
        enemy,
        kind,
        round,
        isLowHp,
        seed,
        usedLines,
      ),
    );
  }

  static String _heroOverrideFor(
    ScoutSpeakerKind scoutKind,
    Enemy enemy,
    EnemySpeakerKind enemyKind,
    int round,
    bool isLowHp,
    int seed,
    Set<String>? usedLines,
  ) {
    if (scoutKind == ScoutSpeakerKind.robot) {
      if (isLowHp) {
        return _pickLine(
          BanterDatabase.sentryBotLowHpPool,
          seed + round,
          usedLines,
        );
      }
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
      return _pickLine(pool, seed + round, usedLines);
    }
    if (isLowHp) {
      return _pickLine(
        BanterDatabase.alleyCatLowHpPool,
        seed + round,
        usedLines,
      );
    }
    return _pickLine(BanterDatabase.alleyCatReplies, seed + round, usedLines);
  }

  static BanterExchange _resolveRobotVsRobot(
    int round,
    bool isLowHp,
    int seed,
    Set<String>? usedLines,
  ) {
    if (isLowHp) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.robotVsRobotLowHpPool, seed + round, usedLines),
      );
    }
    if (round <= 1) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.robotVsRobotRound1, seed, usedLines),
      );
    }
    final later = [
      ...BanterDatabase.robotVsRobotRound2,
      ...BanterDatabase.robotVsRobotRound1,
    ];
    return BanterExchange.fromPair(_pickPair(later, seed + round, usedLines));
  }

  static BanterExchange _resolveGhoul(
    int round,
    bool isLowHp,
    int seed,
    Set<String>? usedLines,
  ) {
    if (round <= 1) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.ghoulRound1, seed, usedLines),
      );
    }
    if (isLowHp) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.ghoulLowHpPool, seed + round, usedLines),
      );
    }
    final later = [...BanterDatabase.ghoulRound2, ...BanterDatabase.ghoulRound3];
    return BanterExchange.fromPair(_pickPair(later, seed + round, usedLines));
  }

  static BanterExchange _resolveAnimal(
    Enemy enemy,
    int round,
    bool isLowHp,
    int seed,
    Set<String>? usedLines,
  ) {
    if (round <= 1) {
      if (enemy.kind == EnemyKind.featherlessTurkey) {
        return BanterExchange.fromPair(
          _pickPair(BanterDatabase.turkeyOpening, seed, usedLines),
        );
      }
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.animalRound1, seed, usedLines),
      );
    }
    if (isLowHp) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.animalLowHpPool, seed + round, usedLines),
      );
    }
    if (round == 2) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.animalRound2, seed, usedLines),
      );
    }
    final pool = [
      ...BanterDatabase.animalRound3,
      ...BanterDatabase.animalRound2,
    ];
    return BanterExchange.fromPair(_pickPair(pool, seed + round, usedLines));
  }

  static BanterExchange _resolveHuman(
    int round,
    bool isLowHp,
    int seed,
    Set<String>? usedLines,
  ) {
    if (round <= 1) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.humanRound1, seed, usedLines),
      );
    }
    if (isLowHp) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.humanLowHpPool, seed + round, usedLines),
      );
    }
    if (round == 2) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.humanRound2, seed, usedLines),
      );
    }
    final pool = [
      ...BanterDatabase.humanRound3,
      ...BanterDatabase.humanRound2,
    ];
    return BanterExchange.fromPair(_pickPair(pool, seed + round, usedLines));
  }

  static BanterExchange _resolveRobot(
    int round,
    bool isLowHp,
    int seed,
    Set<String>? usedLines,
  ) {
    if (round <= 1) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.robotRound1, seed, usedLines),
      );
    }
    if (isLowHp) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.robotLowHpPool, seed + round, usedLines),
      );
    }
    final pool = [
      ...BanterDatabase.robotRound2,
      ...BanterDatabase.robotRound3,
    ];
    return BanterExchange.fromPair(_pickPair(pool, seed + round, usedLines));
  }

  static BanterExchange _resolveBoss(
    int round,
    bool isLowHp,
    int seed,
    Set<String>? usedLines,
  ) {
    if (round <= 1) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.bossRound1, seed, usedLines),
      );
    }
    if (isLowHp) {
      return BanterExchange.fromPair(
        _pickPair(BanterDatabase.bossLowHpPool, seed + round, usedLines),
      );
    }
    final pool = [
      ...BanterDatabase.bossRound2,
      ...BanterDatabase.bossRound3,
    ];
    return BanterExchange.fromPair(_pickPair(pool, seed + round, usedLines));
  }

  static String emptyScrapQuip(int seed) {
    final pool = BanterDatabase.emptyScrapQuips;
    return pool[seed % pool.length];
  }
}
