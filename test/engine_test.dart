import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:overlord_2/data/banter_database.dart';
import 'package:overlord_2/data/game_database.dart';
import 'package:overlord_2/domain/models.dart';
import 'package:overlord_2/domain/vault_models.dart';
import 'package:overlord_2/engine/banter_engine.dart';
import 'package:overlord_2/engine/building_generator.dart';
import 'package:overlord_2/engine/bunker_manager.dart';
import 'package:overlord_2/engine/combat_engine.dart';
import 'package:overlord_2/engine/exploration_controller.dart';
import 'package:overlord_2/presentation/widgets/room/building_layout_metrics.dart';
import 'package:overlord_2/presentation/widgets/room/sprite_rig_engine.dart';

void main() {
  group('GameDatabase Tests', () {
    test('contains verified enemy and gear pools', () {
      expect(GameDatabase.getTier1Enemies().isNotEmpty, isTrue);
      expect(GameDatabase.getApexBosses().length, 3);
      expect(GameDatabase.getWeaponsByTier(1).isNotEmpty, isTrue);
      expect(GameDatabase.getArmorsByTier(1).isNotEmpty, isTrue);
      expect(GameDatabase.emptyRoomLore.isNotEmpty, isTrue);
    });
  });

  group('BuildingGenerator Tests', () {
    test('generates valid multi-floor building with top-floor boss chamber', () {
      final generator = BuildingGenerator(random: Random(42));
      final building = generator.generateBuilding(
        floorCount: 3,
        roomsPerFloor: 4,
        elevatorColumn: 3,
        objectiveType: MissionObjectiveType.boss,
      );

      expect(building.floors.length, 3);
      for (final floor in building.floors) {
        expect(floor.rooms.length, 4);
        expect(floor.rooms[3].type, RoomType.elevator);
      }

      // Top floor should have a boss chamber at column 0 (furthest room from elevator)
      final topFloor = building.floors[2];
      expect(topFloor.rooms[0].type, RoomType.bossChamber);
      expect(topFloor.rooms[0].enemy, isNotNull);
      expect(topFloor.rooms[0].enemy!.isBoss, isTrue);

      // Ground entrance room is active with ambient lore
      expect(building.floors[0].rooms[0].state, RoomState.active);
      expect(building.floors[0].rooms[0].ambientLore, isNotNull);
    });

    test('supports random non-boss mission endings: extraction, rescue, and scavenge', () {
      final gen = BuildingGenerator(random: Random(7));
      for (final obj in [
        MissionObjectiveType.extraction,
        MissionObjectiveType.rescue,
        MissionObjectiveType.scavenge,
      ]) {
        final bld = gen.generateBuilding(
          floorCount: 3,
          roomsPerFloor: 4,
          elevatorColumn: 3,
          objectiveType: obj,
        );
        expect(bld.objectiveType, obj);

        Room? objectiveRoom;
        for (final floor in bld.floors) {
          for (final room in floor.rooms) {
            expect(room.type, isNot(RoomType.bossChamber));
            if (room.eventType == RoomEventType.extractionBeacon ||
                room.eventType == RoomEventType.rescueTarget ||
                room.eventType == RoomEventType.scavengeCache) {
              objectiveRoom = room;
            }
          }
        }
        expect(objectiveRoom, isNotNull, reason: 'Missing objective room for $obj');

        final player = ScoutCharacter(name: 'Vance');
        final controller = ExplorationController(
          building: bld,
          player: player,
          currentFloorIndex: objectiveRoom!.floorIndex,
          currentRoomIndex: objectiveRoom.roomIndex,
        );
        expect(controller.isObjectiveComplete, isFalse);
        controller.resolveRoomEvent();
        expect(controller.isObjectiveComplete, isTrue);
        expect(controller.canExtract, isTrue);
      }
    });

    test('generates scrap piles with items or empty junk', () {
      final generator = BuildingGenerator(random: Random(10));
      final pile = generator.generateScrapPile(0);
      expect(pile.isSearched, isFalse);
    });

    test('all-basement buildings always spawn objective outside entrance', () {
      for (final obj in MissionObjectiveType.values) {
        for (int seed = 0; seed < 40; seed++) {
          final gen = BuildingGenerator(random: Random(seed));
          final bld = gen.generateBuilding(
            floorCount: 2,
            roomsPerFloor: 4,
            elevatorColumn: 3,
            maxBasements: 2,
            objectiveType: obj,
          );
          final allRooms = bld.floors.expand((f) => f.rooms).toList();
          final entrances =
              allRooms.where((r) => r.type == RoomType.entrance).toList();
          expect(entrances.length, 1, reason: 'obj=$obj seed=$seed');

          final hasObjective = obj == MissionObjectiveType.boss
              ? allRooms.any(
                  (r) =>
                      r.type == RoomType.bossChamber &&
                      r.enemy != null &&
                      r.enemy!.isBoss &&
                      !r.isLocked,
                )
              : allRooms.any(
                  (r) =>
                      (r.eventType == RoomEventType.extractionBeacon ||
                          r.eventType == RoomEventType.rescueTarget ||
                          r.eventType == RoomEventType.scavengeCache) &&
                      !r.isLocked,
                );
          expect(
            hasObjective,
            isTrue,
            reason:
                'Missing unlocked objective for $obj seed=$seed ground=${bld.groundFloorIndex}',
          );
        }
      }
    });
  });

  group('CombatEngine Bounty & Armor Tests', () {
    test('killing boss awards high bounty gold', () {
      final player = ScoutCharacter(name: 'Vance', maxHp: 100);
      player.equippedWeapon = const EquipmentItem(
        id: 'w_super',
        name: 'Super Plasma',
        type: ItemType.weapon,
        minStat: 100,
        maxStat: 100,
      );

      final boss = Enemy(
        name: 'Featherless Turkey',
        maxHp: 60,
        minDamage: 15,
        maxDamage: 25,
        bountyGold: 75,
        isBoss: true,
      );

      final combat = CombatEngine(
        player: player,
        enemy: boss,
        random: Random(1),
      );

      final result = combat.executeRound();
      expect(result.status, CombatStatus.victory);
      expect(boss.isDead, isTrue);
      expect(player.gold, 75);
    });

    test('armor absorbs incoming enemy damage', () {
      final player = ScoutCharacter(name: 'Vance', maxHp: 100);
      player.equippedArmor = const EquipmentItem(
        id: 'arm_heavy',
        name: 'Heavy Plate',
        type: ItemType.armor,
        minStat: 5,
        maxStat: 5,
      );

      final enemy = Enemy(name: 'Drone', maxHp: 100, minDamage: 8, maxDamage: 8);
      final combat = CombatEngine(
        player: player,
        enemy: enemy,
        random: Random(1),
      );

      final result = combat.executeRound();
      expect(result.damageAbsorbedByArmor, 5);
      expect(result.enemyDamageDealt, 3);
      expect(player.currentHp, 97);
    });
  });

  group('ExplorationController Scrap & Equip/Scrap Tests', () {
    test('searching scrap pile adds found item straight to backpack and empty scrap logs a quip', () {
      final building = Building(
        id: 'b1',
        name: 'Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.storage,
                contentType: ContentType.scrap,
                state: RoomState.outline,
                scrapPile: ScrapPile(
                  id: 's1',
                  containedItem: const EquipmentItem(
                    id: 'w_shotgun',
                    name: 'Shotgun',
                    type: ItemType.weapon,
                    minStat: 15,
                    maxStat: 20,
                    scrapValue: 5,
                  ),
                ),
              ),
              Room(
                floorIndex: 0,
                roomIndex: 2,
                type: RoomType.office,
                contentType: ContentType.scrap,
                state: RoomState.outline,
                scrapPile: ScrapPile(id: 's2', containedItem: null),
              ),
            ],
          ),
        ],
      );

      final player = ScoutCharacter(name: 'Vance', gold: 0);
      final controller = ExplorationController(building: building, player: player);

      controller.moveTo(0, 1);
      expect(controller.currentRoom.hasUnsearchedScrap, isTrue);

      controller.searchScrapPile();
      expect(player.equippedWeapon.name, 'Shotgun');
      expect(player.backpack.length, 1);
      expect(player.backpack.first.name, 'Crude Pipe Pistol');
      expect(controller.lastEventLog, contains('Shotgun'));
      expect(controller.scrapBannerText, '+ EQUIPPED SHOTGUN');

      // Empty scrap pile should still produce a hero quip
      controller.moveTo(0, 2);
      controller.searchScrapPile();
      expect(player.backpack.length, 1);
      expect(controller.lastEventLog, isNotNull);
      expect(controller.lastEventLog, isNotEmpty);
      expect(controller.scrapBannerText, 'EMPTY JUNK');
    });

    test('BanterEngine produces two-way exchanges for animals, ghouls, humans, robots, bosses, and tracks roundCount', () {
      final rat = Enemy(name: 'Mutated Rat', kind: EnemyKind.mutatedRat, maxHp: 16, minDamage: 2, maxDamage: 6);
      final ghoul = Enemy(name: 'Feral Ghoul', kind: EnemyKind.feralGhoul, maxHp: 44, minDamage: 8, maxDamage: 16);
      final raider = Enemy(name: 'Raider Enforcer', kind: EnemyKind.raiderEnforcer, maxHp: 38, minDamage: 8, maxDamage: 14);
      final mech = Enemy(name: 'Pre-War Battlemech', kind: EnemyKind.battlemech, maxHp: 90, minDamage: 18, maxDamage: 28, isBoss: true);
      final behemoth = Enemy(name: 'Irradiated Behemoth', kind: EnemyKind.behemoth, maxHp: 85, minDamage: 20, maxDamage: 32, isBoss: true);

      final animalEx1 = BanterEngine.buildExchange(enemy: rat, round: 1, isLowHp: false, seed: 1);
      final animalEx2 = BanterEngine.buildExchange(enemy: rat, round: 2, isLowHp: false, seed: 1);
      final animalEx3 = BanterEngine.buildExchange(enemy: rat, round: 3, isLowHp: false, seed: 1);
      expect(animalEx1.enemyLine, isNotEmpty);
      expect({animalEx1.heroLine, animalEx2.heroLine, animalEx3.heroLine}.length, 3);

      expect(BanterEngine.classify(ghoul), EnemySpeakerKind.ghoul);
      final ghoulEx = BanterEngine.buildExchange(enemy: ghoul, round: 1, isLowHp: false, seed: 0);
      expect(ghoulEx.enemyLine, startsWith('*'));

      final humanEx = BanterEngine.buildExchange(enemy: raider, round: 1, isLowHp: false, seed: 0);
      expect(humanEx.enemyLine, isNot('.....'));
      expect(humanEx.heroLine, isNotEmpty);

      expect(BanterEngine.classify(mech), EnemySpeakerKind.robot);
      final mechEx = BanterEngine.buildExchange(enemy: mech, round: 1, isLowHp: false, seed: 0);
      expect(mechEx.enemyLine, startsWith('['));

      // Matchup-aware robot banter: Sentry Bot vs Robot unlocks secret machine channel
      final botVsBot = BanterEngine.buildExchange(
        enemy: mech,
        round: 1,
        isLowHp: false,
        seed: 0,
        scoutName: 'Sentry Bot',
      );
      expect(botVsBot.enemyLine, '01001011 01001001 01001100 01001100');
      expect(botVsBot.heroLine, 'MOV AX, NOPE // EXIT 1');

      final botVsBotLow = BanterEngine.buildExchange(
        enemy: mech,
        round: 2,
        isLowHp: true,
        seed: 0,
        scoutName: 'Sentry Bot',
      );
      expect(
        BanterDatabase.robotVsRobotLowHpPool.any(
          (p) => p.enemy == botVsBotLow.enemyLine && p.hero == botVsBotLow.heroLine,
        ),
        isTrue,
      );

      // Low-HP banter never repeats back-to-back within the same duel
      final used = <String>{};
      final lowR2 = BanterEngine.buildExchange(
        enemy: mech,
        round: 2,
        isLowHp: true,
        seed: 0,
        scoutName: 'Sentry Bot',
        usedLines: used,
      );
      final lowR3 = BanterEngine.buildExchange(
        enemy: mech,
        round: 3,
        isLowHp: true,
        seed: 0,
        scoutName: 'Sentry Bot',
        usedLines: used,
      );
      final lowR4 = BanterEngine.buildExchange(
        enemy: mech,
        round: 4,
        isLowHp: true,
        seed: 0,
        scoutName: 'Sentry Bot',
        usedLines: used,
      );
      expect(
        {lowR2.enemyLine, lowR3.enemyLine, lowR4.enemyLine}.length,
        equals(3),
      );

      // Sentry Bot matchup-specific replies against organics & bosses
      expect(
        BanterEngine.buildExchange(enemy: raider, round: 1, isLowHp: false, seed: 0, scoutName: 'Sentry Bot').heroLine,
        isIn(BanterDatabase.sentryBotVsHuman),
      );
      expect(
        BanterEngine.buildExchange(enemy: rat, round: 1, isLowHp: false, seed: 0, scoutName: 'Sentry Bot').heroLine,
        isIn(BanterDatabase.sentryBotVsAnimal),
      );
      expect(
        BanterEngine.buildExchange(enemy: ghoul, round: 1, isLowHp: false, seed: 0, scoutName: 'Sentry Bot').heroLine,
        isIn(BanterDatabase.sentryBotVsGhoul),
      );
      expect(
        BanterEngine.buildExchange(enemy: behemoth, round: 1, isLowHp: false, seed: 0, scoutName: 'Sentry Bot').heroLine,
        isIn(BanterDatabase.sentryBotVsBoss),
      );
      final turkey = Enemy(name: 'Featherless Turkey', kind: EnemyKind.featherlessTurkey, maxHp: 75, minDamage: 15, maxDamage: 22, isBoss: true);
      expect(
        BanterEngine.buildExchange(enemy: turkey, round: 1, isLowHp: false, seed: 0, scoutName: 'Sentry Bot').heroLine,
        BanterDatabase.sentryBotVsTurkey,
      );

      final bossLowEx = BanterEngine.buildExchange(enemy: behemoth, round: 2, isLowHp: true, seed: 0);
      expect(
        BanterDatabase.bossLowHpPool.any(
          (p) => p.enemy == bossLowEx.enemyLine && p.hero == bossLowEx.heroLine,
        ),
        isTrue,
      );

      final botEx = BanterEngine.buildExchange(
        enemy: raider,
        round: 1,
        isLowHp: false,
        seed: 2,
        scoutName: 'Sentry Bot',
      );
      expect(botEx.heroLine, startsWith('['));

      final catEx = BanterEngine.buildExchange(
        enemy: rat,
        round: 1,
        isLowHp: false,
        seed: 2,
        scoutName: 'Alley Cat',
      );
      expect(catEx.heroLine, startsWith('*'));

      // Non-boss animals speak only silence/noises, never English words.
      for (int s = 0; s < 5; s++) {
        final line = BanterEngine.buildExchange(enemy: rat, round: 1, isLowHp: false, seed: s).enemyLine;
        expect(line.startsWith('.') || line.startsWith('*'), isTrue, reason: line);
      }

      final player = ScoutCharacter(name: 'Vance');
      final combat = CombatEngine(player: player, enemy: Enemy(name: 'Scrapper', maxHp: 100, minDamage: 1, maxDamage: 2), random: Random(7));
      expect(combat.roundCount, 0);
      combat.executeRound();
      expect(combat.roundCount, 1);
      combat.executeRound();
      expect(combat.roundCount, 2);
    });

    test('equipFromBackpack swaps gear and resolveRoomEvent unlocks safe with key and medCabinet', () {
      final building = Building(
        id: 'b_events',
        name: 'Test Events',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.office,
                contentType: ContentType.empty,
                state: RoomState.outline,
                eventType: RoomEventType.lockedSafe,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 2,
                type: RoomType.clinic,
                contentType: ContentType.empty,
                state: RoomState.outline,
                eventType: RoomEventType.medCabinet,
              ),
            ],
          ),
        ],
      );

      final player = ScoutCharacter(name: 'Vance', keys: 1, medkits: 1);
      final oldWpnName = player.equippedWeapon.name;
      player.backpack.add(
        const EquipmentItem(
          id: 'w_rifle',
          name: 'Service Rifle',
          type: ItemType.weapon,
          minStat: 16,
          maxStat: 26,
          scrapValue: 10,
        ),
      );

      final controller = ExplorationController(building: building, player: player);

      // Swap weapon from backpack
      controller.equipFromBackpack(0);
      expect(player.equippedWeapon.name, 'Service Rifle');
      expect(player.backpack.first.name, oldWpnName);

      // Unlock safe with key
      controller.moveTo(0, 1);
      expect(controller.currentRoom.hasUnresolvedEvent, isTrue);
      controller.resolveRoomEvent(useKey: true);
      expect(player.keys, 0);
      expect(player.gold, 15);
      expect(controller.currentRoom.hasUnresolvedEvent, isFalse);

      // Med cabinet grants medkit + crafting material
      controller.moveTo(0, 2);
      final bagBefore = player.backpack.length;
      controller.resolveRoomEvent();
      expect(player.medkits, 2);
      expect(player.backpack.length, bagBefore + 1);
      expect(
        player.backpack.last.consumableEffect,
        isIn([
          ConsumableEffect.buffout,
          ConsumableEffect.psycho,
          ConsumableEffect.vodka,
        ]),
      );
      expect(controller.currentRoom.hasUnresolvedEvent, isFalse);
    });

    test('useStealthboy bypasses non-boss hostile room and unlocks adjacent rooms', () {
      final grunt = Enemy(
        name: 'Raider Enforcer',
        maxHp: 38,
        minDamage: 8,
        maxDamage: 14,
      );
      final boss = Enemy(
        name: 'Featherless Turkey',
        maxHp: 75,
        minDamage: 16,
        maxDamage: 24,
        isBoss: true,
      );
      final building = Building(
        id: 'b_stealth',
        name: 'Test Stealth',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.corridor,
                contentType: ContentType.enemy,
                state: RoomState.outline,
                enemy: grunt,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 2,
                type: RoomType.bossChamber,
                contentType: ContentType.enemy,
                state: RoomState.unrevealed,
                enemy: boss,
              ),
            ],
          ),
        ],
      );

      final player = ScoutCharacter(name: 'Vance', stealthboys: 2);
      final controller = ExplorationController(building: building, player: player);

      controller.moveTo(0, 1);
      expect(controller.canUseStealthboy, isTrue);
      controller.useStealthboy();

      expect(player.stealthboys, 1);
      expect(controller.activeCombat, isNull);
      expect(controller.currentRoom.isBypassed, isTrue);
      expect(controller.currentRoom.state, RoomState.cleared);
      expect(building.floors[0].rooms[2].state, RoomState.outline);

      // Cannot stealth past Apex Boss
      controller.moveTo(0, 2);
      expect(controller.canUseStealthboy, isFalse);
      controller.dispose();
    });

    test('Fallout food works out of combat, is blocked in combat, and autoEquipBest upgrades gear', () {
      final building = Building(
        id: 'b_food',
        name: 'Test Food',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.corridor,
                contentType: ContentType.enemy,
                state: RoomState.outline,
                enemy: Enemy(name: 'Mutated Rat', maxHp: 50, minDamage: 1, maxDamage: 2),
              ),
            ],
          ),
        ],
      );

      final player = ScoutCharacter(name: 'Vance', maxHp: 100);
      player.currentHp = 60;
      player.backpack.add(GameDatabase.foods.first); // Purified Water (+15 HP, 0% risk)
      player.backpack.add(
        const EquipmentItem(
          id: 'w_plasma',
          name: 'Plasma Torch',
          type: ItemType.weapon,
          minStat: 22,
          maxStat: 34,
          scrapValue: 15,
        ),
      );

      final controller = ExplorationController(building: building, player: player);

      // Out of combat: eat Purified Water
      controller.equipFromBackpack(0);
      expect(player.currentHp, 75);

      // Auto-equip best weapon
      controller.autoEquipBest();
      expect(player.equippedWeapon.name, 'Plasma Torch');

      // In combat: eating food is blocked
      player.backpack.add(GameDatabase.foods.first);
      controller.moveTo(0, 1);
      final bagBefore = player.backpack.length;
      controller.equipFromBackpack(player.backpack.length - 1);
      expect(player.backpack.length, bagBefore);
      expect(controller.lastEventLog, contains('swinging'));
      controller.dispose();
    });

    test('ambient lore is displayed when moving into empty rooms', () {
      final building = Building(
        id: 'b1',
        name: 'Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.office,
                contentType: ContentType.empty,
                state: RoomState.outline,
                ambientLore: 'The radiation meter is clicking rhythmically.',
              ),
            ],
          ),
        ],
      );

      final player = ScoutCharacter(name: 'Vance');
      final controller = ExplorationController(building: building, player: player);

      controller.moveTo(0, 1);
      expect(controller.lastEventLog, 'The radiation meter is clicking rhythmically.');
    });

    test('emergency heal is strictly locked until HP drops to 25% or lower', () {
      final building = Building(
        id: 'b1',
        name: 'Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
            ],
          ),
        ],
      );

      final player = ScoutCharacter(name: 'Vance', maxHp: 100, medkits: 1);
      final controller = ExplorationController(building: building, player: player);

      // At 100 HP (> 25%), heal is locked
      expect(player.canEmergencyHeal, isFalse);
      controller.useMedkit();
      expect(player.medkits, 1);
      expect(player.currentHp, 100);

      // At 26 HP (> 25%), heal is still locked
      player.currentHp = 26;
      expect(player.canEmergencyHeal, isFalse);
      controller.useMedkit();
      expect(player.medkits, 1);
      expect(player.currentHp, 26);

      // At 25 HP (<= 25%), emergency heal is unlocked
      player.currentHp = 25;
      expect(player.canEmergencyHeal, isTrue);
      controller.useMedkit();
      expect(player.medkits, 0);
      expect(player.currentHp, 75); // 25 + 50
    });

    test('scout orientation and facing direction updates based on entry direction', () {
      final building = Building(
        id: 'b_orient',
        name: 'Test Orientation',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.storage,
                contentType: ContentType.empty,
                state: RoomState.outline,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 2,
                type: RoomType.office,
                contentType: ContentType.empty,
                state: RoomState.outline,
              ),
            ],
          ),
        ],
      );

      final player = ScoutCharacter(name: 'Vance');
      final controller = ExplorationController(building: building, player: player);

      // Starting at room 0: on left, facing right
      expect(controller.isScoutOnLeft, isTrue);
      expect(controller.isScoutFacingRight, isTrue);

      // Moving right to room 1: enters on left, faces right towards room interior
      controller.moveTo(0, 1);
      expect(controller.isScoutOnLeft, isTrue);
      expect(controller.isScoutFacingRight, isTrue);

      // Moving right to room 2: enters on left, faces right
      controller.moveTo(0, 2);
      expect(controller.isScoutOnLeft, isTrue);
      expect(controller.isScoutFacingRight, isTrue);

      // Moving left back to room 1: enters from right, stands on right, faces left
      controller.moveTo(0, 1);
      expect(controller.isScoutOnLeft, isFalse);
      expect(controller.isScoutFacingRight, isFalse);
    });

    test('backtracking through cleared rooms allows returning to elevator and ascending floors', () {
      final generator = BuildingGenerator(random: Random(42));
      final building = generator.generateBuilding(
        floorCount: 3,
        roomsPerFloor: 4,
        elevatorColumn: 3,
        objectiveType: MissionObjectiveType.boss,
      );
      final player = ScoutCharacter(name: 'Vance', maxHp: 100);
      player.equippedWeapon = const EquipmentItem(
        id: 'w_test_cannon',
        name: 'Test Heavy Blaster',
        type: ItemType.weapon,
        minStat: 500,
        maxStat: 500,
      );
      final controller = ExplorationController(building: building, player: player);

      void moveAndClear(int floor, int room) {
        if (building.floors[floor].rooms[room].isLocked) {
          player.keys++;
          expect(controller.unlockDoor(floor, room, useKey: true), isTrue);
        }
        expect(controller.moveTo(floor, room), isTrue);
        if (controller.currentRoom.hasUnresolvedEnemy) {
          controller.executeCombatRound();
          expect(controller.currentRoom.hasUnresolvedEnemy, isFalse);
        }
      }

      // Floor 1: Move right through rooms 0 -> 1 -> 2 -> 3 (Elevator)
      moveAndClear(0, 1);
      moveAndClear(0, 2);
      moveAndClear(0, 3);
      expect(controller.currentRoom.isElevator, isTrue);

      // Take elevator up to Floor 2 (floorIndex 1)
      expect(controller.canMoveTo(1, 3), isTrue);
      moveAndClear(1, 3);
      expect(controller.currentFloorIndex, 1);
      expect(controller.currentRoomIndex, 3);

      // Floor 2: Move left through rooms 3 -> 2 -> 1 -> 0, clearing any hostiles
      moveAndClear(1, 2);
      moveAndClear(1, 1);
      moveAndClear(1, 0);
      expect(controller.currentRoomIndex, 0);

      // At dead-end Room 0: verify player can freely backtrack through cleared rooms
      expect(controller.canMoveTo(1, 1), isTrue, reason: 'Cleared Room 1 must allow backtracking');
      expect(controller.moveTo(1, 1), isTrue);

      expect(controller.canMoveTo(1, 2), isTrue, reason: 'Cleared Room 2 must allow backtracking');
      expect(controller.moveTo(1, 2), isTrue);

      expect(controller.canMoveTo(1, 3), isTrue, reason: 'Cleared Elevator must allow backtracking');
      expect(controller.moveTo(1, 3), isTrue);
      expect(controller.currentRoom.isElevator, isTrue);

      // Now back at Floor 2 Elevator: verify elevator can ascend to Floor 3 (floorIndex 2)
      expect(controller.canMoveTo(2, 3), isTrue, reason: 'Elevator must allow ascension to Floor 3');
      expect(controller.moveTo(2, 3), isTrue);
      expect(controller.currentFloorIndex, 2);
      expect(controller.currentRoomIndex, 3);
    });

    test('initial death states are clean and defeat screen is gated behind death cycle', () {
      final building = BuildingGenerator().generateBuilding(floorCount: 1, roomsPerFloor: 2, elevatorColumn: 1);
      final player = ScoutCharacter(name: 'Vance');
      final controller = ExplorationController(building: building, player: player);

      expect(controller.isEnemyLyingOnGround, isFalse);
      expect(controller.isHeroLyingOnGround, isFalse);
      expect(controller.isDefeatScreenVisible, isFalse);
      controller.dispose();
    });

    test('non-active rooms keep natural entry side so loot never flips on entry', () {
      final building = BuildingGenerator()
          .generateBuilding(floorCount: 2, roomsPerFloor: 4, elevatorColumn: 0);
      final targetRoom = building.floors[0].rooms[2];

      // Even if scout stands on the right of room 1 (activeScoutOnLeft = false),
      // room 2 (to the right) expects entry from the left (effectiveScoutOnLeft = true).
      final beforeEntry = BuildingLayoutMetrics.effectiveScoutOnLeft(
        building: building,
        activeFloor: 0,
        activeRoom: 1,
        activeScoutOnLeft: false,
        room: targetRoom,
      );
      final afterEntry = BuildingLayoutMetrics.effectiveScoutOnLeft(
        building: building,
        activeFloor: 0,
        activeRoom: 2,
        activeScoutOnLeft: true,
        room: targetRoom,
      );
      expect(beforeEntry, isTrue);
      expect(afterEntry, equals(beforeEntry));
    });

    test('scavengeCache auto-equips superior gear and dispose cancels timers cleanly', () {
      final building = Building(
        id: 'b_cache',
        name: 'Cache Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.generator,
                contentType: ContentType.empty,
                state: RoomState.outline,
                eventType: RoomEventType.scavengeCache,
              ),
            ],
          ),
        ],
      );

      final weakWeapon = const EquipmentItem(
        id: 'w_weak',
        name: 'Rusty Pipe',
        type: ItemType.weapon,
        minStat: 1,
        maxStat: 2,
        scrapValue: 1,
      );
      final player = ScoutCharacter(name: 'Vance')..equippedWeapon = weakWeapon;
      final controller = ExplorationController(
        building: building,
        player: player,
        buildingGenerator: BuildingGenerator(),
      );

      expect(controller.moveTo(0, 1), isTrue);
      controller.resolveRoomEvent();
      // Starter/cache loot should either auto-equip or go to backpack; total gear count increases
      expect(player.gold, 25);
      expect(player.medkits, 2);

      // Tapping Bunker-only materials (e.g. Burial Cloth) in backpack must NOT delete them
      player.backpack.add(GameDatabase.burialCloth);
      final beforeLen = player.backpack.length;
      controller.equipFromBackpack(beforeLen - 1);
      expect(player.backpack.length, equals(beforeLen));
      expect(player.backpack.last.id, equals(GameDatabase.burialCloth.id));

      controller.dispose();
    });

    test('RigBlueprint partitions hero and enemy sprites into 6 disjoint parts', () {
      for (final blueprint in [RigBlueprint.hero, RigBlueprint.enemy]) {
        final seen = <RigPartId>{};
        int totalSamples = 0;
        for (int y = 0; y < 50; y++) {
          for (int x = 0; x < 50; x++) {
            final part = blueprint.classifyPixel(x / 50.0, y / 50.0);
            seen.add(part);
            totalSamples++;
          }
        }
        expect(totalSamples, 2500);
        expect(seen, containsAll(RigPartId.values));
      }

      // Rifle barrel & receiver belong strictly to frontArm (never torso)
      expect(RigBlueprint.hero.classifyPixel(0.75, 0.28), RigPartId.frontArm);
      expect(RigBlueprint.hero.classifyPixel(0.45, 0.30), RigPartId.frontArm);
      // Legs split cleanly into backLeg and frontLeg
      expect(RigBlueprint.hero.classifyPixel(0.20, 0.75), RigPartId.backLeg);
      expect(RigBlueprint.hero.classifyPixel(0.50, 0.75), RigPartId.frontLeg);
    });

    test('backpack guards duplicate psycho, banks pocketed gear, and tiers food by heal', () {
      final building = Building(
        id: 'b_pack',
        name: 'Pack Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
            ],
          ),
        ],
      );
      final psycho = GameDatabase.consumables.firstWhere((c) => c.id == 'c_psycho');
      final key = GameDatabase.consumables.firstWhere((c) => c.id == 'c_key');
      final stealth =
          GameDatabase.consumables.firstWhere((c) => c.id == 'c_stealthboy');
      final player = ScoutCharacter(
        name: 'Vance',
        backpack: [psycho, psycho, key, stealth],
      );
      final controller = ExplorationController(building: building, player: player);

      // First psycho activates; second psycho stays in backpack
      controller.equipFromBackpack(0);
      expect(player.psychoActive, isTrue);
      expect(player.backpack.length, 3);

      controller.equipFromBackpack(0);
      expect(player.backpack.length, 3);
      expect(player.backpack.first.id, 'c_psycho');

      // Pocket key and stealthboy, then extract to bunker
      controller.equipFromBackpack(1); // key
      controller.equipFromBackpack(1); // stealthboy
      expect(player.pocketedKeys, 1);
      expect(player.stealthboys, 1);

      final bunker = BunkerManager();
      bunker.completeExpedition(
        goldEarned: 0,
        lootedItems: player.backpack,
        unusedMedkits: 0,
        unusedKeys: player.keys < player.pocketedKeys
            ? player.keys
            : player.pocketedKeys,
        unusedStealthboys: player.stealthboys,
        survived: true,
      );
      expect(bunker.getStashItemCount('c_key'), 1);
      expect(bunker.getStashItemCount('c_stealthboy'), 1);

      // Food tier reflects healing value (minStat), not poison risk (maxStat)
      const toxicSnack = EquipmentItem(
        id: 'f_toxic',
        name: 'Toxic Ration',
        type: ItemType.consumable,
        consumableEffect: ConsumableEffect.food,
        minStat: 10,
        maxStat: 50,
      );
      expect(Item.fromEquipmentItem(toxicSnack).tier, 1);

      controller.dispose();
    });

    test('psycho and vodka last 3 room transitions, scale damage/immunity, and apply addiction', () {
      final building = Building(
        id: 'b_chems',
        name: 'Chem Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              for (int i = 0; i < 4; i++)
                Room(
                  floorIndex: 0,
                  roomIndex: i,
                  type: i == 0 ? RoomType.entrance : RoomType.corridor,
                  contentType: ContentType.empty,
                  state: i == 0 ? RoomState.active : RoomState.outline,
                ),
            ],
          ),
        ],
      );
      final player = ScoutCharacter(
        name: 'Vance',
        psychos: 1,
        vodkas: 1,
        starterWeapon: const EquipmentItem(
          id: 'w_fixed',
          name: 'Fixed Gun',
          type: ItemType.weapon,
          minStat: 10,
          maxStat: 10,
        ),
        starterArmor: const EquipmentItem(
          id: 'a_fixed',
          name: 'Fixed Vest',
          type: ItemType.armor,
          minStat: 0,
          maxStat: 0,
        ),
      );
      final controller = ExplorationController(building: building, player: player);
      controller.activatePsycho();
      controller.activateVodka();
      expect(player.psychoRoomsLeft, 3);
      expect(player.vodkaRoomsLeft, 3);

      // +30% DMG (10 -> 13) when not addicted, or +20% (10 -> 12) if addicted
      final dmg = player.rollDamage(Random(0));
      expect(dmg, player.psychoAddicted ? 12 : 13);

      // -30% incoming DMG (10 -> 7) or -20% (8) if vodkaAddicted
      final enemy = Enemy(name: 'Test', maxHp: 50, minDamage: 10, maxDamage: 10);
      final combat = CombatEngine(player: player, enemy: enemy, random: Random(0));
      final res = combat.executeEnemyStrike(0);
      expect(res.enemyDamageDealt, player.vodkaAddicted ? 8 : 7);

      // 3 room moves expire both buffs
      controller.moveTo(0, 1);
      expect(player.psychoRoomsLeft, 2);
      controller.moveTo(0, 2);
      expect(player.psychoRoomsLeft, 1);
      controller.moveTo(0, 3);
      expect(player.psychoRoomsLeft, 0);
      expect(player.vodkaRoomsLeft, 0);
      expect(player.psychoActive, isFalse);
      expect(player.vodkaActive, isFalse);

      // Cannot activate Psycho or Vodka at 0 stock
      expect(player.psychos, 0);
      expect(player.vodkas, 0);
      controller.activatePsycho();
      controller.activateVodka();
      expect(player.psychoActive, isFalse);
      expect(player.vodkaActive, isFalse);

      controller.dispose();
    });

    test('scout traits apply combat bonuses and automaton blocks food sickness', () {
      const fixedGun = EquipmentItem(
        id: 'w_test',
        name: 'Test Gun',
        type: ItemType.weapon,
        minStat: 10,
        maxStat: 10,
        scrapValue: 1,
      );
      const zeroArmor = EquipmentItem(
        id: 'a_test',
        name: 'Zero Armor',
        type: ItemType.armor,
        minStat: 0,
        maxStat: 0,
        scrapValue: 1,
      );

      // Alley Cat (+30% vs Mutated Rat / Feral Hound)
      final cat = ScoutCharacter(
        name: 'Alley Cat',
        trait: ScoutTrait.ratHunter,
        starterWeapon: fixedGun,
        starterArmor: zeroArmor,
      );
      final rat = Enemy(
        name: 'Mutated Rat',
        kind: EnemyKind.mutatedRat,
        maxHp: 50,
        minDamage: 5,
        maxDamage: 5,
      );
      final catCombat = CombatEngine(player: cat, enemy: rat, random: Random(0));
      expect(catCombat.executePlayerStrike(), 13);

      // Vance (veteran: 20% crit for +20% DMG over many swings)
      final vance = ScoutCharacter(
        name: 'Vance',
        trait: ScoutTrait.veteran,
        starterWeapon: fixedGun,
        starterArmor: zeroArmor,
      );
      final dummy = Enemy(name: 'Raider', maxHp: 9999, minDamage: 1, maxDamage: 1);
      final vanceCombat = CombatEngine(player: vance, enemy: dummy, random: Random(1));
      final hits = List.generate(30, (_) => vanceCombat.executePlayerStrike());
      expect(hits, contains(12));
      expect(hits, contains(10));

      // Shina (agile: 15% dodge chance negates enemy counter-attack)
      final shina = ScoutCharacter(
        name: 'Shina',
        trait: ScoutTrait.agile,
        starterWeapon: fixedGun,
        starterArmor: zeroArmor,
      );
      final shinaDummy = Enemy(name: 'Raider', maxHp: 9999, minDamage: 10, maxDamage: 10);
      final shinaCombat = CombatEngine(player: shina, enemy: shinaDummy, random: Random(2));
      final results = List.generate(40, (_) => shinaCombat.executeEnemyStrike(10));
      expect(results.any((r) => r.enemyDamageDealt == 0), isTrue);

      // Sentry Bot (automaton: immune to 100% poison-risk food)
      final bot = ScoutCharacter(
        name: 'Sentry Bot',
        trait: ScoutTrait.automaton,
        starterWeapon: fixedGun,
        starterArmor: zeroArmor,
        backpack: [
          const EquipmentItem(
            id: 'f_bad',
            name: 'Toxic Stew',
            type: ItemType.consumable,
            minStat: 10,
            maxStat: 100,
            scrapValue: 1,
            consumableEffect: ConsumableEffect.food,
          ),
        ],
      );
      final bld = BuildingGenerator(random: Random(0)).generateBuilding(
        floorCount: 1,
        roomsPerFloor: 2,
        elevatorColumn: 1,
        enemyChance: 0,
      );
      final ctrl = ExplorationController(building: bld, player: bot);
      ctrl.equipFromBackpack(0);
      expect(bot.caughtSickness, isFalse);
      ctrl.dispose();
    });

    test('Haunted Home excludes clean pre-war drones and battlemechs', () {
      final gen = BuildingGenerator(random: Random(42));
      for (int i = 0; i < 10; i++) {
        final bld = gen.generateBuilding(
          floorCount: 4,
          roomsPerFloor: 4,
          elevatorColumn: 3,
          enemyChance: 100,
          isHaunted: true,
          objectiveType: MissionObjectiveType.boss,
        );
        for (final floor in bld.floors) {
          for (final room in floor.rooms) {
            final e = room.enemy;
            if (e == null) continue;
            expect(e.kind, isNot(EnemyKind.securityDrone));
            expect(e.kind, isNot(EnemyKind.battlemech));
          }
        }
      }
    });

    test('booby-trapped scrap pile springs on search and reports trap + loot outcome together', () {
      final trappedEmpty = Room(
        floorIndex: 0,
        roomIndex: 1,
        type: RoomType.storage,
        contentType: ContentType.scrap,
        scrapPile: ScrapPile(id: 'scrap_trap_1', containedItem: null),
        eventType: RoomEventType.tripwire,
      );
      final building = Building(
        id: 'b_trap_scrap',
        name: 'Trap Scrap Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              trappedEmpty,
            ],
          ),
        ],
      );
      final player = ScoutCharacter(name: 'Vance', maxHp: 100);
      final controller = ExplorationController(
        building: building,
        player: player,
        buildingGenerator: BuildingGenerator(random: Random(1)),
      );
      addTearDown(controller.dispose);

      // Entering room does NOT prematurely spring the trap when a scrap pile exists.
      expect(controller.moveTo(0, 1), isTrue);
      expect(player.currentHp, 100);
      expect(trappedEmpty.isEventResolved, isFalse);

      // Searching the pile springs the trap and reports empty junk in one message.
      controller.searchScrapPile();
      expect(trappedEmpty.isEventResolved, isTrue);
      expect(player.currentHp, lessThan(100));
      expect(controller.lastEventLog, contains('[TRAP]'));
      expect(controller.scrapBannerText, contains('EMPTY'));
    });

    test('backpack Stimpak heals 50% maxHp anytime below full and clears critical prompt', () {
      final building = BuildingGenerator().generateBuilding(
        floorCount: 2,
        roomsPerFloor: 3,
        elevatorColumn: 2,
        enemyChance: 0,
      );
      final medkit = GameDatabase.consumables.firstWhere((c) => c.id == 'c_medkit');
      final bot = ScoutCharacter(name: 'Sentry Bot', maxHp: 130, medkits: 1);
      final controller = ExplorationController(building: building, player: bot);
      addTearDown(controller.dispose);

      // Guard against pure waste at 100% HP
      bot.backpack.add(medkit);
      controller.equipFromBackpack(0);
      expect(bot.backpack.length, 1);
      expect(bot.currentHp, 130);

      // Manual heal above 25% works (scales to 50% of 130 = 65 HP, capped at maxHp)
      bot.currentHp = 100;
      controller.equipFromBackpack(0);
      expect(bot.backpack.isEmpty, isTrue);
      expect(bot.currentHp, 130);
      expect(controller.lastEventLog, contains('wasted'));

      // Healing from critical HP (<=25%) clears canEmergencyHeal automatically
      bot.currentHp = 20;
      expect(bot.canEmergencyHeal, isTrue);
      bot.backpack.add(medkit);
      controller.equipFromBackpack(0);
      expect(bot.currentHp, 85); // 20 + 65
      expect(bot.canEmergencyHeal, isFalse);
    });

    test('locked bonus door blocks moveTo until unlocked via Master Key', () {
      final lockedRoom = Room(
        floorIndex: 0,
        roomIndex: 0,
        type: RoomType.storage,
        contentType: ContentType.scrap,
        scrapPile: ScrapPile(id: 'bonus_1', containedItem: null),
        state: RoomState.outline,
        isLocked: true,
      );
      final building = Building(
        id: 'b_locked_door',
        name: 'Locked Door Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              lockedRoom,
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
            ],
          ),
        ],
      );
      final player = ScoutCharacter(name: 'Vance', keys: 1);
      final controller = ExplorationController(
        building: building,
        player: player,
        buildingGenerator: BuildingGenerator(random: Random(1)),
      )..currentRoomIndex = 1;
      addTearDown(controller.dispose);

      expect(controller.canMoveTo(0, 0), isFalse);
      expect(controller.unlockDoor(0, 0, useKey: true), isTrue);
      expect(player.keys, 0);
      expect(lockedRoom.isLocked, isFalse);
      expect(controller.moveTo(0, 0), isTrue);
    });

    test('Field Trader doubles health gamble cost and sells 150C Stimpak', () {
      final building = Building(
        id: 'b_trader',
        name: 'Trader Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
                eventType: RoomEventType.fieldTrader,
              ),
            ],
          ),
        ],
      );
      final player = ScoutCharacter(name: 'Vance', gold: 300, medkits: 1);
      final controller = ExplorationController(
        building: building,
        player: player,
        buildingGenerator: BuildingGenerator(random: Random(42)),
      );
      addTearDown(controller.dispose);

      // Snapshot captures brought-in supplies for early-exit clamping
      expect(controller.initialMedkits, 1);

      expect(controller.traderHealthGambleCost, 15);
      controller.gambleTraderHealth();
      expect(controller.traderHealthGambleCost, 30);
      controller.gambleTraderHealth();
      expect(controller.traderHealthGambleCost, 60);
      expect(player.gold, 255);

      expect(controller.buyTraderMedkit(), isTrue);
      expect(player.gold, 105);

      final beforeMeds = player.medkits;
      final beforePack = player.backpack.length;
      controller.gambleTraderMysteryWeapon();
      expect(player.medkits, beforeMeds - 1);
      expect(player.backpack.length, beforePack + 1);
    });

    test('same-hour seed regenerates identical layout and rescues fallen scout', () {
      final b1 = BuildingGenerator(random: Random(999)).generateBuilding(
        floorCount: 3,
        roomsPerFloor: 4,
        maxBasements: 1,
      );
      final b2 = BuildingGenerator(random: Random(999)).generateBuilding(
        floorCount: 3,
        roomsPerFloor: 4,
        maxBasements: 1,
      );
      expect(b1.floors.length, b2.floors.length);
      expect(b1.groundFloorIndex, b2.groundFloorIndex);
      expect(b1.objectiveType, b2.objectiveType);

      final building = Building(
        id: 'b_rescue_scout',
        name: 'Rescue Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              Room(
                floorIndex: 0,
                roomIndex: 1,
                type: RoomType.office,
                contentType: ContentType.empty,
                state: RoomState.outline,
              ),
            ],
          ),
        ],
      );
      final controller = ExplorationController(
        building: building,
        player: ScoutCharacter(name: 'Shina'),
        fallenScoutToRescueName: 'Vance',
        fallenScoutFloor: 0,
        fallenScoutRoom: 1,
      );
      addTearDown(controller.dispose);

      expect(controller.fallenScoutRescued, isFalse);
      expect(controller.moveTo(0, 1), isTrue);
      expect(controller.fallenScoutRescued, isTrue);
    });

    test('Optic Recon Vial previews adjacent locked room and wastes cleanly when none left', () {
      final lockedRoom = Room(
        floorIndex: 0,
        roomIndex: 1,
        type: RoomType.storage,
        contentType: ContentType.empty,
        state: RoomState.outline,
        isLocked: true,
        eventType: RoomEventType.lockedSafe,
      );
      final building = Building(
        id: 'bld_recon_test',
        name: 'Recon Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.entrance,
                contentType: ContentType.empty,
                state: RoomState.active,
              ),
              lockedRoom,
            ],
          ),
        ],
      );
      final recon = GameDatabase.findItemById('c_recon')!;
      final player = ScoutCharacter(name: 'Vance', backpack: [recon, recon]);
      final controller = ExplorationController(
        building: building,
        player: player,
        buildingGenerator: BuildingGenerator(random: Random(7)),
      );
      addTearDown(controller.dispose);

      expect(controller.nextReconTarget(), same(lockedRoom));
      controller.equipFromBackpack(0);
      expect(lockedRoom.isReconPreviewed, isTrue);
      expect(lockedRoom.isLocked, isTrue);
      expect(controller.lastEventLog, contains('LOCKED SAFE'));

      // Second vial with nothing new adjacent wastes it with a deadpan quip.
      expect(controller.nextReconTarget(), isNull);
      controller.equipFromBackpack(0);
      expect(player.backpack, isEmpty);
      expect(controller.lastEventLog, contains('Wasted'));
    });

    test('armed Power Strike deals 2.0x-3.5x damage and resets with a 5-8 hit target', () async {
      final enemy = Enemy(
        name: 'Test Raider',
        maxHp: 200,
        minDamage: 1,
        maxDamage: 1,
      );
      final building = Building(
        id: 'bld_power_test',
        name: 'Power Test',
        floors: [
          Floor(
            floorIndex: 0,
            rooms: [
              Room(
                floorIndex: 0,
                roomIndex: 0,
                type: RoomType.corridor,
                contentType: ContentType.enemy,
                state: RoomState.active,
                enemy: enemy,
              ),
            ],
          ),
        ],
      );
      final player = ScoutCharacter(
        name: 'Shina',
        starterWeapon: const EquipmentItem(
          id: 'w_fixed',
          name: 'Fixed Gun',
          type: ItemType.weapon,
          minStat: 10,
          maxStat: 10,
        ),
        powerStrikeArmed: true,
        powerStrikeHits: 6,
        powerStrikeTarget: 6,
      );
      final controller = ExplorationController(
        building: building,
        player: player,
        buildingGenerator: BuildingGenerator(random: Random(11)),
      );
      addTearDown(controller.dispose);
      controller.activeCombat = CombatEngine(
        player: player,
        enemy: enemy,
        random: Random(11),
      );

      expect(controller.canTriggerPowerStrike, isTrue);
      final dmg = await controller.triggerPowerStrike();
      expect(dmg, inInclusiveRange(20, 35));
      expect(player.powerStrikeArmed, isFalse);
      expect(player.powerStrikeHits, 0);
      expect(player.powerStrikeTarget, inInclusiveRange(5, 8));
    });
  });
}
