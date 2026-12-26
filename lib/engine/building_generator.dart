import 'dart:math';
import '../data/game_database.dart';
import '../domain/models.dart';

class BuildingGenerator {
  final Random rng;
  final Random lootRng;

  BuildingGenerator({Random? random, Random? lootRandom})
      : rng = random ?? Random(),
        lootRng = lootRandom ?? random ?? Random();

  Building generateBuilding({
    String id = 'bld_sector_01',
    String name = 'Vault Sector Facility 42',
    int floorCount = 3,
    int? minFloors,
    int? maxFloors,
    int roomsPerFloor = 4,
    int elevatorColumn = 3,
    int enemyChance = 45,
    int scrapChance = 25,
    int bountyMultiplier = 1,
    int? maxLootTier,
    int maxBasements = 0,
    Set<String> unlockedIds = const {},
    bool isHaunted = false,
    MissionObjectiveType? objectiveType,
  }) {
    final floors = <Floor>[];
    final actualObjective = objectiveType ??
        MissionObjectiveType.values[rng.nextInt(MissionObjectiveType.values.length)];
    final actualFloors =
        (minFloors != null && maxFloors != null && maxFloors >= minFloors)
        ? minFloors + rng.nextInt(maxFloors - minFloors + 1)
        : floorCount;
    final basementCount =
        (maxBasements > 0 && actualFloors > 1)
        ? rng.nextInt(min(maxBasements, actualFloors - 1) + 1)
        : 0;
    final groundFloorIndex = basementCount;
    final int objectiveFloor;
    if (actualFloors <= 1) {
      objectiveFloor = 0;
    } else if (actualObjective == MissionObjectiveType.boss ||
        actualObjective == MissionObjectiveType.extraction) {
      // Never collide with the Entrance at (groundFloorIndex, col 0):
      // when G0 is the top floor (all lower floors are basements),
      // place the objective on a basement floor instead.
      objectiveFloor = (actualFloors - 1 != groundFloorIndex)
          ? actualFloors - 1
          : 0;
    } else {
      final nonGroundFloors = [
        for (int i = 0; i < actualFloors; i++)
          if (i != groundFloorIndex) i,
      ];
      objectiveFloor = nonGroundFloors[rng.nextInt(nonGroundFloors.length)];
    }

    final roomPool = [
      RoomType.office,
      RoomType.clinic,
      RoomType.generator,
      RoomType.storage,
      RoomType.corridor,
    ];

    for (int f = 0; f < actualFloors; f++) {
      final rooms = <Room>[];
      final isTopFloor = f == actualFloors - 1;

      for (int r = 0; r < roomsPerFloor; r++) {
        // Elevator Shaft
        if (r == elevatorColumn) {
          rooms.add(Room(
            floorIndex: f,
            roomIndex: r,
            type: RoomType.elevator,
            contentType: ContentType.elevator,
            state: RoomState.unrevealed,
          ));
          continue;
        }

        // Entrance Room: Ground Floor (G0), Room 0
        if (f == groundFloorIndex && r == 0) {
          rooms.add(Room(
            floorIndex: f,
            roomIndex: r,
            type: RoomType.entrance,
            contentType: ContentType.empty,
            state: RoomState.active,
            ambientLore: 'Bunker airlock seals behind you. Mission initiated.',
          ));
          continue;
        }

        // Primary Mission Objective on target floor furthest from the elevator
        // (and never on the Entrance slot if a building only has 1 floor).
        final objCol = (objectiveFloor == groundFloorIndex && roomsPerFloor > 1)
            ? (elevatorColumn == roomsPerFloor - 1
                ? roomsPerFloor - 2
                : roomsPerFloor - 1)
            : (elevatorColumn == 0 ? roomsPerFloor - 1 : 0);
        if (f == objectiveFloor && r == objCol) {
          if (actualObjective == MissionObjectiveType.boss) {
            final bossHpScale = (maxLootTier != null && maxLootTier <= 1)
                ? 0.85
                : (maxLootTier != null && maxLootTier >= 4
                    ? 1.15
                    : (maxLootTier != null && maxLootTier >= 3 ? 1.08 : 1.0));
            final bossDmgScale = (maxLootTier != null && maxLootTier <= 1)
                ? 0.85
                : (maxLootTier != null && maxLootTier >= 4
                    ? 1.15
                    : (maxLootTier != null && maxLootTier >= 3 ? 1.08 : 1.0));
            final boss = _rollBoss(
              bountyMultiplier: bountyMultiplier,
              isHaunted: isHaunted,
              hpScale: bossHpScale,
              dmgScale: bossDmgScale,
            );
            rooms.add(Room(
              floorIndex: f,
              roomIndex: r,
              type: RoomType.bossChamber,
              contentType: ContentType.enemy,
              state: RoomState.unrevealed,
              enemy: boss,
              ambientLore: 'Heavy structural tremors. An apex threat guards the sector.',
            ));
          } else {
            final (objRoomType, objEvent, objLore) = switch (actualObjective) {
              MissionObjectiveType.extraction => (
                  RoomType.corridor,
                  RoomEventType.extractionBeacon,
                  '"There\'s the roof extraction beacon! Time to pop the flare."',
                ),
              MissionObjectiveType.rescue => (
                  RoomType.office,
                  RoomEventType.rescueTarget,
                  '"Wait—someone\'s tied up in here! Hold on, I\'ve got you."',
                ),
              MissionObjectiveType.scavenge => (
                  RoomType.storage,
                  RoomEventType.scavengeCache,
                  '"Jackpot—that\'s the main pre-war supply cache!"',
                ),
              MissionObjectiveType.boss => (
                  RoomType.bossChamber,
                  RoomEventType.none,
                  '',
                ),
            };
            rooms.add(Room(
              floorIndex: f,
              roomIndex: r,
              type: objRoomType,
              contentType: ContentType.empty,
              state: RoomState.unrevealed,
              eventType: objEvent,
              ambientLore: objLore,
            ));
          }
          continue;
        }
        if (isTopFloor && f != objectiveFloor) {
          // Keep non-boss top floor rooms regular
        }

        final type = roomPool[rng.nextInt(roomPool.length)];
        final roll = rng.nextInt(100);
        ContentType contentType;
        Enemy? enemy;
        ScrapPile? scrapPile;
        String? ambient;
        RoomEventType eventType = RoomEventType.none;

        if (roll < enemyChance) {
          final hpScale = (maxLootTier != null && maxLootTier <= 1)
              ? 0.75
              : (maxLootTier != null && maxLootTier >= 4
                  ? 1.20
                  : (maxLootTier != null && maxLootTier >= 3 ? 1.10 : 1.0));
          final dmgScale = (maxLootTier != null && maxLootTier <= 1)
              ? 0.80
              : (maxLootTier != null && maxLootTier >= 4
                  ? 1.20
                  : (maxLootTier != null && maxLootTier >= 3 ? 1.10 : 1.0));
          contentType = ContentType.enemy;
          enemy = _rollEnemyForFloor(
            (f - groundFloorIndex).abs(),
            bountyMultiplier: bountyMultiplier,
            isHaunted: isHaunted,
            maxTier: maxLootTier,
            hpScale: hpScale,
            dmgScale: dmgScale,
          );
        } else if (roll < enemyChance + scrapChance) {
          contentType = ContentType.scrap;
          scrapPile = generateScrapPile(
            (f - groundFloorIndex).abs(),
            unlockedIds: unlockedIds,
            isHaunted: isHaunted,
            maxLootTier: maxLootTier,
          );
          // Only world-spawned scrap piles (not enemy drops/boss caches) can be booby-trapped.
          if (rng.nextInt(100) < 17) {
            eventType = RoomEventType.tripwire;
          }
        } else {
          contentType = ContentType.empty;
          ambient = _pickIndoorLore(type, rng, isHaunted: isHaunted);
          final evRoll = rng.nextInt(100);
          if (type == RoomType.clinic && evRoll < 40) {
            eventType = RoomEventType.medCabinet;
          } else if (evRoll < 25) {
            eventType = RoomEventType.lockedSafe;
          }
        }

        rooms.add(Room(
          floorIndex: f,
          roomIndex: r,
          type: type,
          contentType: contentType,
          state: RoomState.unrevealed,
          enemy: enemy,
          scrapPile: scrapPile,
          ambientLore: ambient,
          eventType: eventType,
        ));
      }
      floors.add(Floor(floorIndex: f, rooms: rooms));
    }

    // Reveal entrance neighbor on G0
    if (groundFloorIndex < floors.length &&
        floors[groundFloorIndex].rooms.length > 1) {
      floors[groundFloorIndex].rooms[1].state = RoomState.outline;
    }

    // Guarantee minimum sustain/loot per mission so runs are never starved by bad RNG.
    final tierBonus = (maxLootTier != null && maxLootTier >= 4)
        ? 10
        : ((maxLootTier != null && maxLootTier >= 3) ? 5 : 0);
    final hasMedOrSafe = floors.any(
      (fl) => fl.rooms.any(
        (rm) =>
            rm.eventType == RoomEventType.medCabinet ||
            rm.eventType == RoomEventType.lockedSafe,
      ),
    );
    final hasWorldScrap = floors.any(
      (fl) => fl.rooms.any((rm) => rm.hasUnsearchedScrap),
    );
    if (!hasMedOrSafe || !hasWorldScrap) {
      final eligible = floors
          .expand((fl) => fl.rooms)
          .where(
            (rm) =>
                !rm.isElevator &&
                rm.type != RoomType.entrance &&
                rm.type != RoomType.bossChamber &&
                rm.contentType == ContentType.empty &&
                rm.eventType == RoomEventType.none,
          )
          .toList();
      if (eligible.isNotEmpty) {
        final pick = eligible[rng.nextInt(eligible.length)];
        if ((maxLootTier ?? 1) >= 2 && !hasMedOrSafe) {
          pick.eventType = rng.nextBool()
              ? RoomEventType.medCabinet
              : RoomEventType.lockedSafe;
        } else if (!hasWorldScrap) {
          pick.scrapPile = generateScrapPile(
            (pick.floorIndex - groundFloorIndex).abs(),
            unlockedIds: unlockedIds,
            isHaunted: isHaunted,
            maxLootTier: maxLootTier,
            bonusLootChance: tierBonus,
          );
        }
      }
    }

    // Rare Field Trader encounter (25% of buildings) in an empty non-objective room.
    if (rng.nextInt(100) < 25) {
      final traderSpots = floors
          .expand((fl) => fl.rooms)
          .where(
            (rm) =>
                !rm.isElevator &&
                rm.type != RoomType.entrance &&
                rm.type != RoomType.bossChamber &&
                rm.contentType == ContentType.empty &&
                rm.eventType == RoomEventType.none,
          )
          .toList();
      if (traderSpots.isNotEmpty) {
        traderSpots[rng.nextInt(traderSpots.length)].eventType =
            RoomEventType.fieldTrader;
      }
    }

    // Phase 2: Rare locked bonus doors strictly on optional dead-end room 0
    // (non-ground, non-elevator, non-boss, non-objective, non-trader) — always
    // guarantee a high-value payoff (lockedSafe or medCabinet) behind the door.
    // Cap EASY difficulty to at most 1 locked bonus door per building.
    int lockedDoorsAdded = 0;
    final maxLockedDoors = (maxLootTier != null && maxLootTier <= 1) ? 1 : 99;
    for (int f = 0; f < floors.length; f++) {
      if (f == groundFloorIndex) continue;
      if (lockedDoorsAdded >= maxLockedDoors) break;
      final first = floors[f].rooms.first;
      final isObjective = first.type == RoomType.bossChamber ||
          first.eventType == RoomEventType.extractionBeacon ||
          first.eventType == RoomEventType.rescueTarget ||
          first.eventType == RoomEventType.scavengeCache ||
          first.eventType == RoomEventType.fieldTrader;
      final hasReward = first.hasUnsearchedScrap ||
          first.hasUnresolvedEvent ||
          first.hasUnresolvedEnemy;
      if (!first.isElevator && !isObjective && hasReward && rng.nextInt(100) < 30) {
        first.isLocked = true;
        lockedDoorsAdded++;
        if (first.eventType == RoomEventType.none ||
            first.eventType == RoomEventType.tripwire) {
          first.eventType = rng.nextBool()
              ? RoomEventType.lockedSafe
              : RoomEventType.medCabinet;
        }
      }
    }

    return Building(
      id: id,
      name: name,
      floors: floors,
      groundFloorIndex: groundFloorIndex,
      objectiveType: actualObjective,
      unlockedIds: unlockedIds,
      isHaunted: isHaunted,
      maxLootTier: maxLootTier,
    );
  }

  String _pickIndoorLore(RoomType type, Random rng, {bool isHaunted = false}) {
    final pool = GameDatabase.getIndoorLorePool(type, isHaunted: isHaunted);
    return '"${pool[rng.nextInt(pool.length)]}"';
  }

  Enemy _rollEnemyForFloor(
    int floorDepth, {
    int bountyMultiplier = 1,
    bool isHaunted = false,
    int? maxTier,
    double hpScale = 1.0,
    double dmgScale = 1.0,
  }) {
    final List<Enemy> pool;
    if (isHaunted) {
      // Haunted Home favors eerie beasts & ghouls (no clean pre-war drones).
      // Ramp Ghoul chance smoothly with distance from G0.
      final roll = rng.nextInt(100);
      final useGhoul = (floorDepth == 1 && roll < 15) ||
          (floorDepth >= 2 && roll < 45);
      pool = useGhoul
          ? GameDatabase.getTier3Enemies()
              .where((e) => e.kind == EnemyKind.feralGhoul)
              .toList()
          : GameDatabase.getTier1Enemies();
    } else {
      // Internal-only rarity weights: higher-tier enemies are rare on low
      // floors/tiers and spawn more often deeper or on harder contracts.
      final roll = rng.nextInt(100);
      final int tier;
      if (maxTier != null && maxTier <= 1) {
        // EASY: mostly T1, rare T2 surprise on deeper floors, never T3.
        tier = (floorDepth >= 1 && roll < 15) ? 2 : 1;
      } else if (floorDepth == 0) {
        tier = roll < 85 ? 1 : (roll < 97 ? 2 : 3);
      } else if (floorDepth == 1) {
        tier = roll < 25 ? 1 : (roll < 85 ? 2 : 3);
      } else {
        tier = roll < 10 ? 1 : (roll < 45 ? 2 : 3);
      }
      pool = switch (tier) {
        1 => GameDatabase.getTier1Enemies(),
        2 => GameDatabase.getTier2Enemies(),
        _ => GameDatabase.getTier3Enemies(),
      };
    }

    final template = pool[rng.nextInt(pool.length)];
    final scaledMin = max(1, (template.minDamage * dmgScale).round());
    final scaledMax = max(scaledMin, (template.maxDamage * dmgScale).round());
    return Enemy(
      name: template.name,
      kind: template.kind,
      maxHp: max(1, (template.maxHp * hpScale).round()),
      minDamage: scaledMin,
      maxDamage: scaledMax,
      bountyGold: template.bountyGold * bountyMultiplier,
      isBoss: template.isBoss,
      description: template.description,
    );
  }

  Enemy _rollBoss({
    int bountyMultiplier = 1,
    bool isHaunted = false,
    double hpScale = 1.0,
    double dmgScale = 1.0,
  }) {
    final allBosses = GameDatabase.getApexBosses();
    final bosses = isHaunted
        ? allBosses.where((b) => b.kind != EnemyKind.battlemech).toList()
        : allBosses;
    final template = bosses[rng.nextInt(bosses.length)];
    final scaledMin = max(1, (template.minDamage * dmgScale).round());
    final scaledMax = max(scaledMin, (template.maxDamage * dmgScale).round());
    return Enemy(
      name: template.name,
      kind: template.kind,
      maxHp: max(1, (template.maxHp * hpScale).round()),
      minDamage: scaledMin,
      maxDamage: scaledMax,
      bountyGold: template.bountyGold * bountyMultiplier,
      isBoss: true,
      description: template.description,
    );
  }

  ScrapPile generateScrapPile(
    int floorIndex, {
    Set<String> unlockedIds = const {},
    bool isHaunted = false,
    int? maxLootTier,
    int bonusLootChance = 0,
  }) {
    // 22% base (+6% Haunted Home, +4% HARD, +8% DEATH) + scout trait
    final tierBonus = (maxLootTier != null && maxLootTier >= 4)
        ? 8
        : ((maxLootTier != null && maxLootTier >= 3) ? 4 : 0);
    final hasLoot = lootRng.nextInt(100) <
        (isHaunted ? 28 : 22) + tierBonus + bonusLootChance;
    EquipmentItem? item;

    if (hasLoot) {
      item = _rollScrapItem(
        floorIndex,
        unlockedIds: unlockedIds,
        isHaunted: isHaunted,
        maxLootTier: maxLootTier,
      );
    }

    return ScrapPile(
      id: 'scrap_${lootRng.nextInt(999999)}',
      containedItem: item,
    );
  }

  EquipmentItem rollSafeLoot(
    int floorIndex, {
    Set<String> unlockedIds = const {},
    bool isHaunted = false,
    int? maxLootTier,
  }) {
    return _rollScrapItem(
      min(2, floorIndex + 1),
      unlockedIds: unlockedIds,
      isHaunted: isHaunted,
      maxLootTier: maxLootTier,
    );
  }

  EquipmentItem rollMedCabinetBonus() {
    const ids = ['c_buffout', 'c_psycho', 'c_vodka'];
    final id = ids[lootRng.nextInt(ids.length)];
    return GameDatabase.consumables.firstWhere((c) => c.id == id);
  }

  EquipmentItem _rollScrapItem(
    int floorIndex, {
    Set<String> unlockedIds = const {},
    bool isHaunted = false,
    int? maxLootTier,
  }) {
    final roll = lootRng.nextInt(100);
    final rawTier = min(3, floorIndex + 1);
    final tier = maxLootTier != null ? min(rawTier, maxLootTier) : rawTier;

    // 20% Weapon, 12% Armor, 30% Fallout Food, 38% Utility Consumable
    if (roll < 20) {
      final weapons = GameDatabase.getWeaponsByTier(
        tier,
        unlockedIds: unlockedIds,
      );
      return weapons[lootRng.nextInt(weapons.length)];
    } else if (roll < 32) {
      final armors = GameDatabase.getArmorsByTier(tier);
      return armors[lootRng.nextInt(armors.length)];
    } else if (roll < 62) {
      final foods = GameDatabase.foods;
      return foods[lootRng.nextInt(foods.length)];
    } else {
      // Difficulty-gated utility consumables: rare chems (Stimpak, Vodka,
      // Psycho, Recon, and unlock-gated Buffout) stay scarce on EASY so higher
      // contracts feel meaningfully more rewarding.
      final rareChance = (maxLootTier != null && maxLootTier <= 1)
          ? 12
          : ((maxLootTier != null && maxLootTier == 2) ? 35 : 55);
      final isRare = lootRng.nextInt(100) < rareChance;
      final buffoutUnlocked = unlockedIds.contains('unlock_buffout_drops');
      final pool = isRare
          ? GameDatabase.consumables.where((c) {
              if (c.id == 'c_buffout') return buffoutUnlocked;
              return c.id == 'c_medkit' ||
                  c.id == 'c_vodka' ||
                  c.id == 'c_psycho' ||
                  c.id == 'c_recon';
            }).toList()
          : GameDatabase.consumables
              .where(
                (c) =>
                    c.id == 'c_key' ||
                    c.id == 'c_lockpick' ||
                    c.id == 'c_stealthboy',
              )
              .toList();
      return pool[lootRng.nextInt(pool.length)];
    }
  }
}
