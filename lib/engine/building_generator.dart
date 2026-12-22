import 'dart:math';
import '../data/game_database.dart';
import '../domain/models.dart';

class BuildingGenerator {
  final Random rng;

  BuildingGenerator({Random? random}) : rng = random ?? Random();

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
            final boss = _rollBoss(
              bountyMultiplier: bountyMultiplier,
              isHaunted: isHaunted,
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
          contentType = ContentType.enemy;
          enemy = _rollEnemyForFloor(
            (f - groundFloorIndex).abs(),
            bountyMultiplier: bountyMultiplier,
            isHaunted: isHaunted,
            hpScale: (maxLootTier != null && maxLootTier <= 1) ? 0.75 : 1.0,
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
    int floorIndex, {
    int bountyMultiplier = 1,
    bool isHaunted = false,
    double hpScale = 1.0,
  }) {
    final List<Enemy> pool;
    if (isHaunted) {
      // Haunted Home favors eerie beasts & ghouls (no clean pre-war drones).
      final hauntedAll = [
        ...GameDatabase.getTier1Enemies(),
        ...GameDatabase.getTier3Enemies()
            .where((e) => e.kind == EnemyKind.feralGhoul),
      ];
      pool = floorIndex == 0
          ? GameDatabase.getTier1Enemies()
          : hauntedAll;
    } else if (floorIndex == 0) {
      pool = GameDatabase.getTier1Enemies();
    } else if (floorIndex == 1) {
      pool = GameDatabase.getTier2Enemies();
    } else {
      pool = GameDatabase.getTier3Enemies();
    }

    final template = pool[rng.nextInt(pool.length)];
    return Enemy(
      name: template.name,
      kind: template.kind,
      maxHp: max(1, (template.maxHp * hpScale).round()),
      minDamage: template.minDamage,
      maxDamage: template.maxDamage,
      bountyGold: template.bountyGold * bountyMultiplier,
      isBoss: template.isBoss,
      description: template.description,
    );
  }

  Enemy _rollBoss({int bountyMultiplier = 1, bool isHaunted = false}) {
    final allBosses = GameDatabase.getApexBosses();
    final bosses = isHaunted
        ? allBosses.where((b) => b.kind != EnemyKind.battlemech).toList()
        : allBosses;
    final template = bosses[rng.nextInt(bosses.length)];
    return Enemy(
      name: template.name,
      kind: template.kind,
      maxHp: template.maxHp,
      minDamage: template.minDamage,
      maxDamage: template.maxDamage,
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
    // 30% base (+10% Haunted Home, +5% HARD, +10% DEATH) + scout trait
    final tierBonus = (maxLootTier != null && maxLootTier >= 4)
        ? 10
        : ((maxLootTier != null && maxLootTier >= 3) ? 5 : 0);
    final hasLoot = rng.nextInt(100) <
        (isHaunted ? 40 : 30) + tierBonus + bonusLootChance;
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
      id: 'scrap_${rng.nextInt(999999)}',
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

  EquipmentItem rollCraftingMaterial() {
    final mats = GameDatabase.craftingMaterials;
    return mats[rng.nextInt(mats.length)];
  }

  EquipmentItem _rollScrapItem(
    int floorIndex, {
    Set<String> unlockedIds = const {},
    bool isHaunted = false,
    int? maxLootTier,
  }) {
    if (isHaunted && rng.nextInt(100) < 35) {
      return GameDatabase.burialCloth;
    }
    final roll = rng.nextInt(100);
    final rawTier = min(3, floorIndex + 1);
    final tier = maxLootTier != null ? min(rawTier, maxLootTier) : rawTier;

    // 28% Weapon, 17% Armor, 18% Fallout Food, 25% Utility Consumable, 12% Medbay Material
    if (roll < 28) {
      final weapons = GameDatabase.getWeaponsByTier(
        tier,
        unlockedIds: unlockedIds,
      );
      return weapons[rng.nextInt(weapons.length)];
    } else if (roll < 45) {
      final armors = GameDatabase.getArmorsByTier(tier);
      return armors[rng.nextInt(armors.length)];
    } else if (roll < 63) {
      final foods = GameDatabase.foods;
      return foods[rng.nextInt(foods.length)];
    } else if (roll < 88) {
      final consumables = GameDatabase.consumables;
      return consumables[rng.nextInt(consumables.length)];
    } else {
      return rollCraftingMaterial();
    }
  }
}
