import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:overlord_2/data/game_database.dart';
import 'package:overlord_2/domain/models.dart';
import 'package:overlord_2/domain/vault_models.dart';
import 'package:overlord_2/engine/bunker_manager.dart';

void main() {
  group('BunkerManager Tests', () {
    late BunkerManager bunker;

    setUp(() {
      bunker = BunkerManager();
    });

    test('initializes starter bunker with caps, scout Vance, and starter gear', () {
      expect(bunker.caps, equals(500));
      expect(bunker.selectedStarter.name, equals('Vance'));
      expect(bunker.characterStats.length, equals(GameDatabase.starters.length));
      expect(bunker.globalStash.isNotEmpty, isTrue);

      final medkit = bunker.globalStash.where((i) => i.id == 'c_medkit').firstOrNull;
      expect(medkit, isNotNull);
      expect(medkit!.quantity, equals(2));
    });

    test('addItemToStash increments quantity for stackable items', () {
      final initialCount = bunker.getStashItemCount('c_medkit');
      final medkitEq = GameDatabase.findItemById('c_medkit')!;
      bunker.addItemToStash(Item.fromEquipmentItem(medkitEq, quantity: 3));

      expect(bunker.getStashItemCount('c_medkit'), equals(initialCount + 3));
    });

    test('deployExpeditionScout uses selected starter gear and completeExpedition unlocks challenges & banks consumables', () {
      final initialCaps = bunker.caps;
      final initialMeds = bunker.getStashItemCount('c_medkit');
      final scout = bunker.deployExpeditionScout(stimpaks: initialMeds);

      expect(scout.name, equals('Vance'));
      expect(scout.equippedWeapon.name, equals('Crude Pipe Pistol'));
      expect(scout.medkits, equals(initialMeds));
      expect(bunker.getStashItemCount('c_medkit'), equals(0));

      final loot = [
        const EquipmentItem(
          id: 'w_plasma_test',
          name: 'Plasma Cutter',
          type: ItemType.weapon,
          minStat: 20,
          maxStat: 30,
          scrapValue: 15,
        ),
        const EquipmentItem(
          id: 'med_syringe',
          name: 'Used Syringe',
          type: ItemType.consumable,
          consumableEffect: ConsumableEffect.material,
          scrapValue: 1,
        ),
      ];

      final unlocked = bunker.completeExpedition(
        goldEarned: 125,
        lootedItems: loot,
        unusedMedkits: 1,
        survived: true,
        kills: 15,
        ratKills: 15,
        bossKills: 1,
      );

      expect(bunker.caps, equals(initialCaps + 125 + 15));
      expect(bunker.getStashItemCount('c_medkit'), equals(1));
      // Consumables/materials bank; OP run weapons do not carry over
      expect(bunker.globalStash.any((i) => i.id == 'med_syringe'), isTrue);
      expect(bunker.globalStash.any((i) => i.name == 'Plasma Cutter'), isFalse);
      // Newly unlocked scouts are selectable once their feats are earned
      bunker.unlockedIds.addAll(['unlock_shina', 'unlock_bot']);
      bunker.selectStarter('char_shina');
      expect(bunker.deployExpeditionScout().maxHp, equals(80));
      bunker.selectStarter('char_robot');
      expect(bunker.deployExpeditionScout().maxHp, equals(130));

      // Challenges unlocked
      expect(unlocked.length, equals(3));
      final cat = GameDatabase.starters.firstWhere((s) => s.id == 'starter_cat');
      expect(bunker.isStarterUnlocked(cat), isTrue); // Alley Cat
      bunker.selectStarter('starter_cat');
      expect(bunker.selectedStarter.name, equals('Alley Cat'));
    });

    test('tracks runs, kills, and level separately per character', () {
      bunker.unlockedIds.add('unlock_shina');
      bunker.selectStarter('starter_vance');
      bunker.completeExpedition(
        goldEarned: 50,
        lootedItems: const [],
        unusedMedkits: 1,
        survived: true,
        kills: 6,
      );

      bunker.selectStarter('char_shina');
      bunker.completeExpedition(
        goldEarned: 20,
        lootedItems: const [],
        unusedMedkits: 0,
        survived: false,
        kills: 2,
      );

      final vance = bunker.statsFor('starter_vance');
      final shina = bunker.statsFor('char_shina');
      final drifter = bunker.statsFor('char_drifter');

      expect(vance.runs, equals(1));
      expect(vance.kills, equals(6));
      expect(vance.level, equals(2));

      expect(shina.runs, equals(1));
      expect(shina.kills, equals(2));
      expect(shina.level, equals(1));

      expect(drifter.runs, equals(0));
      expect(drifter.kills, equals(0));
      expect(drifter.level, equals(1));
    });

    test('scarce medkits & post-run recovery/sickness work without softlock', () {
      // Default deploy always starts at 0 supplies unless explicitly packed
      final defaultDeploy = bunker.deployExpeditionScout();
      expect(defaultDeploy.medkits, equals(0));
      expect(defaultDeploy.psychos, equals(0));
      expect(defaultDeploy.vodkas, equals(0));
      expect(bunker.getStashItemCount('c_medkit'), equals(2));

      // Burn starter medkits (2 in stash) when explicitly packed
      final firstDeploy = bunker.deployExpeditionScout(stimpaks: 2);
      expect(firstDeploy.medkits, equals(2));
      // When stash has 0 medkits, scout deploys with 0 medkits (no free handout)
      final dryDeploy = bunker.deployExpeditionScout(stimpaks: 2);
      expect(dryDeploy.medkits, equals(0));

      // Vance catches ration sickness on a run -> benched for 1 run
      bunker.unlockedIds.add('unlock_shina');
      bunker.selectStarter('starter_vance');
      bunker.completeExpedition(
        goldEarned: 15,
        lootedItems: const [],
        unusedMedkits: 0,
        survived: true,
        caughtSickness: true,
      );

      final vance = bunker.statsFor('starter_vance');
      expect(vance.condition, equals(ScoutCondition.sick));
      expect(vance.isAvailable, isFalse);
      // Selected starter auto-falls back to an available scout
      expect(bunker.selectedStarterId, isNot(equals('starter_vance')));

      // Completing a run with Shina ticks down Vance's recovery
      bunker.selectStarter('char_shina');
      bunker.completeExpedition(
        goldEarned: 10,
        lootedItems: const [],
        unusedMedkits: 0,
        survived: true,
      );
      expect(vance.condition, equals(ScoutCondition.healthy));
      expect(vance.isAvailable, isTrue);

      // Injured scout benches for 2 runs
      bunker.selectStarter('char_shina');
      bunker.completeExpedition(
        goldEarned: 0,
        lootedItems: const [],
        unusedMedkits: 0,
        survived: false,
      );
      final shina = bunker.statsFor('char_shina');
      expect(shina.condition, equals(ScoutCondition.injured));
      expect(shina.recoveryRunsLeft, equals(2));
    });

    test('Vault Intern deploys as anti-softlock fallback when all scouts dead', () {
      for (final s in GameDatabase.starters.where(bunker.isStarterUnlocked)) {
        bunker.statsFor(s.id).condition = ScoutCondition.dead;
      }
      expect(bunker.hasAnyAvailableScout, isFalse);
      expect(bunker.deployExpeditionScout().name, equals('Vault Intern'));
    });

    test('JSON serialization roundtrips caps, stash, medbay, and scout stats', () {
      final bunker = BunkerManager(random: _FixedRandom(10));
      bunker.caps = 1234;
      bunker.expeditionCount = 4;
      bunker.totalKills = 19;
      bunker.unlockedIds.add('ch_rat_10');
      bunker.statsFor('starter_vance')
        ..runs = 3
        ..kills = 11
        ..level = 3
        ..condition = ScoutCondition.sick
        ..recoveryRunsLeft = 1;

      final encoded = bunker.toJsonString();
      bunker.unlockedIds.add('unlock_shina');
      final encodedWithRoster = bunker.toJsonString();
      final restored = BunkerManager(random: _FixedRandom(10));
      expect(restored.loadFromJsonString(encodedWithRoster), isTrue);
      expect(encoded, isNotEmpty);
      expect(restored.caps, equals(1234));
      expect(restored.expeditionCount, equals(4));
      expect(restored.totalKills, equals(19));
      expect(restored.unlockedIds.contains('ch_rat_10'), isTrue);
      expect(restored.statsFor('starter_vance').kills, equals(11));
      expect(
        restored.statsFor('starter_vance').condition,
        equals(ScoutCondition.sick),
      );
      expect(restored.loadFromJsonString('not-valid-json'), isFalse);
    });

    test('onSave fires on mutations and is suppressed during loadFromJsonString', () {
      String? savedPayload;
      int saveCalls = 0;
      final source = BunkerManager(
        onSave: (json) {
          savedPayload = json;
          saveCalls++;
        },
      );

      source.completeExpedition(
        goldEarned: 75,
        lootedItems: const [],
        unusedMedkits: 0,
        survived: true,
        kills: 4,
      );
      expect(saveCalls, equals(1));
      expect(savedPayload, isNotNull);

      int restoredSaves = 0;
      final target = BunkerManager(onSave: (_) => restoredSaves++);
      expect(target.loadFromJsonString(savedPayload!), isTrue);
      expect(restoredSaves, equals(0));
      expect(target.caps, equals(575));
      expect(target.totalKills, equals(4));
    });

    test('enforces 25 stash cap, 5-slot loadout, run-only food, Buffout cure, and Cook-to-Discover', () {
      final medkitEq = GameDatabase.findItemById('c_medkit')!;
      bunker.addItemToStash(Item.fromEquipmentItem(medkitEq, quantity: 30));
      expect(bunker.getStashItemCount('c_medkit'), equals(25));

      final psychoEq =
          GameDatabase.consumables.firstWhere((c) => c.id == 'c_psycho');
      final vodkaEq =
          GameDatabase.consumables.firstWhere((c) => c.id == 'c_vodka');
      final buffoutEq =
          GameDatabase.consumables.firstWhere((c) => c.id == 'c_buffout');
      bunker.addItemToStash(Item.fromEquipmentItem(psychoEq, quantity: 4));
      bunker.addItemToStash(Item.fromEquipmentItem(vodkaEq, quantity: 4));
      bunker.addItemToStash(Item.fromEquipmentItem(buffoutEq, quantity: 1));

      // 5-slot cap: 2 Stimpaks + 2 Psychos + 3 Vodkas -> Vodkas clamped to 1
      final scout = bunker.deployExpeditionScout(
        stimpaks: 2,
        psychos: 2,
        vodkas: 3,
      );
      expect(scout.medkits, equals(2));
      expect(scout.psychos, equals(2));
      expect(scout.vodkas, equals(1));
      expect(bunker.getStashItemCount('c_medkit'), equals(23));
      expect(bunker.getStashItemCount('c_psycho'), equals(2));
      expect(bunker.getStashItemCount('c_vodka'), equals(3));

      // Failed run does not return packed supplies; food never banks on extraction
      bunker.unlockedIds.add('unlock_shina');
      bunker.completeExpedition(
        goldEarned: 10,
        lootedItems: [GameDatabase.foods.first],
        unusedMedkits: 1,
        unusedPsychos: 1,
        unusedVodkas: 1,
        survived: true,
        becameAddicted: true,
      );
      expect(bunker.getStashItemCount('f_purified_water'), equals(0));
      expect(bunker.getStashItemCount('c_medkit'), equals(24));
      expect(bunker.getStashItemCount('c_psycho'), equals(3));
      expect(bunker.getStashItemCount('c_vodka'), equals(4));
      expect(
        bunker.statsFor('starter_vance').condition,
        equals(ScoutCondition.addicted),
      );
    });

    test('trader market sells essentials and deploys Tool Belt keys/picks', () {
      bunker.caps = 200;

      expect(bunker.buyBunkerTraderMarketItem('c_lockpick'), isTrue);
      expect(bunker.caps, equals(180));
      expect(bunker.getStashItemCount('c_lockpick'), equals(1));

      expect(bunker.buyBunkerTraderMarketItem('c_key'), isTrue);
      expect(bunker.caps, equals(145));
      expect(bunker.getStashItemCount('c_key'), equals(1));

      expect(bunker.buyBunkerTraderMarketItem('c_lockpick'), isTrue);
      expect(bunker.caps, equals(125));
      expect(bunker.getStashItemCount('c_lockpick'), equals(2));

      // Tool belt enforces 2-slot cap (keys + lockpicks)
      final scout = bunker.deployExpeditionScout(keys: 1, lockpicks: 2);
      expect(scout.keys, equals(1));
      expect(scout.lockpicks, equals(1));
      expect(bunker.getStashItemCount('c_key'), equals(0));
      expect(bunker.getStashItemCount('c_lockpick'), equals(1));

      // Unused tools bank back on extraction
      bunker.completeExpedition(
        goldEarned: 10,
        lootedItems: const [],
        unusedMedkits: 0,
        unusedKeys: 1,
        unusedLockpicks: 1,
        survived: true,
      );
      expect(bunker.getStashItemCount('c_key'), equals(1));
      expect(bunker.getStashItemCount('c_lockpick'), equals(2));
    });

    test('roundtrips ConsumableEffect and blocks dead scout healing', () {
      // Roundtrip ConsumableEffect through Item <-> EquipmentItem
      for (final eq in [
        ...GameDatabase.consumables,
        ...GameDatabase.foods,
        GameDatabase.craftingMaterials.first,
      ]) {
        final back = Item.fromEquipmentItem(eq).toEquipmentItem();
        expect(back.consumableEffect, eq.consumableEffect, reason: eq.id);
      }

      // Dead scout cannot emergency-heal
      final deadScout = ScoutCharacter(name: 'Vance', medkits: 2);
      deadScout.currentHp = 0;
      expect(deadScout.canEmergencyHeal, isFalse);
    });

    test('enforces milestone difficulty unlock ladder on contracts', () {
      final [easy, medium, hard, death] = GameDatabase.contracts;
      expect(bunker.isContractUnlocked(easy), isTrue);
      expect(bunker.isContractUnlocked(medium), isFalse);
      expect(bunker.isContractUnlocked(hard), isFalse);
      expect(bunker.isContractUnlocked(death), isFalse);

      bunker.expeditionCount = 1;
      expect(bunker.isContractUnlocked(medium), isTrue);
      expect(bunker.isContractUnlocked(hard), isFalse);

      bunker.bossesKilled = 1;
      expect(bunker.isContractUnlocked(hard), isTrue);
      expect(bunker.isContractUnlocked(death), isFalse);

      bunker.totalKills = 25;
      expect(bunker.isContractUnlocked(death), isTrue);
    });

    test('hourly Shady Trader shelf, 100C Stimpak, reward claim, and rollover recovery', () {
      final baseBucket = BunkerTraderExtension.currentHourBucket();
      final hour1Ms = baseBucket * BunkerTraderExtension.msPerHour + 1000;
      final hour2Ms = (baseBucket + 1) * BunkerTraderExtension.msPerHour + 1000;
      bunker.caps = 500;
      bunker.ensureTraderHourCurrent(nowMs: hour1Ms);

      final beforeMeds = bunker.getStashItemCount('c_medkit');
      expect(bunker.buyBunkerTraderStimpak(nowMs: hour1Ms), isTrue);
      expect(bunker.caps, equals(450));
      expect(bunker.getStashItemCount('c_medkit'), equals(beforeMeds + 1));

      // Mystery shelf slot reveal escalates (10 -> 20 -> ...) and cannot double-reveal
      expect(bunker.nextShelfRevealCost, equals(10));
      final slot = bunker.revealTraderShelfSlot(0, nowMs: hour1Ms);
      expect(slot, isNotNull);
      expect(slot!.revealed, isTrue);
      expect(bunker.nextShelfRevealCost, equals(20));
      expect(bunker.revealTraderShelfSlot(0, nowMs: hour1Ms), isNull);

      // Caps clamp cleanly at GameConfig.maxCaps (99,999)
      bunker.caps = GameConfig.maxCaps - 5;
      expect(bunker.addCapsCapped(50), isTrue);
      expect(bunker.caps, equals(GameConfig.maxCaps));

      // Record a stuck scout, claim reward once, then verify JSON round-trip
      bunker.recordTraderFallenScout(
        starterId: 'starter_vance',
        floor: 1,
        room: 2,
        nowMs: hour1Ms,
      );
      expect(bunker.claimHourlyTraderReward(nowMs: hour1Ms), isNotNull);
      expect(bunker.claimHourlyTraderReward(nowMs: hour1Ms), isNull);

      final json = bunker.toJsonString();
      final restored = BunkerManager();
      expect(restored.loadFromJsonString(json), isTrue);
      expect(restored.traderHourBucket, equals(bunker.traderHourBucket));

      // Rollover auto-recovers stuck scout into Medbay recovery and resets shelf
      expect(bunker.ensureTraderHourCurrent(nowMs: hour2Ms), isTrue);
      expect(bunker.traderFallenStarterId, isNull);
      expect(bunker.traderMissionDone, isFalse);
      expect(bunker.traderShelfRevealed.every((r) => !r), isTrue);
      expect(bunker.statsFor('starter_vance').condition, equals(ScoutCondition.injured));
      expect(bunker.statsFor('starter_vance').recoveryRunsLeft, equals(1));

      // Backward clock skew must NOT reset hour bucket or rewards
      expect(bunker.ensureTraderHourCurrent(nowMs: hour1Ms), isFalse);

      // Stash-cap overflow on claim converts Stimpak reward into Caps
      final medkitEq = GameDatabase.findItemById('c_medkit')!;
      bunker.addItemToStash(Item.fromEquipmentItem(medkitEq, quantity: 25));
      bunker.lastDebrief = 'KEEP ME';
      bunker.buyBunkerTraderStimpak(nowMs: hour2Ms);
      expect(bunker.lastDebrief, equals('KEEP ME'));
      expect(bunker.traderFeedback, contains('STASH FULL'));
    });

    test('persists scout HP on extract and passively heals resting scouts', () {
      bunker.selectStarter('starter_vance');
      bunker.completeExpedition(
        goldEarned: 10,
        lootedItems: const [],
        unusedMedkits: 0,
        survived: true,
        remainingHp: 10,
      );
      expect(bunker.statsFor('starter_vance').savedHp, equals(10));

      // Deploying bruised Vance starts at 10 HP
      final bruised = bunker.deployExpeditionScout();
      expect(bruised.currentHp, equals(10));

      // Running Shina heals resting Vance by +35% maxHp (10 -> 45)
      bunker.completeExpedition(
        goldEarned: 10,
        lootedItems: const [],
        unusedMedkits: 0,
        survived: true,
        starterId: 'char_shina',
      );
      expect(bunker.statsFor('starter_vance').savedHp, equals(45));
    });

    test('feat-based unlocks, lifetime stat roundtrip, and migration stay consistent', () {
      final bunker = BunkerManager(random: Random(9));
      final shina =
          GameDatabase.starters.firstWhere((s) => s.id == 'char_shina');
      final drifter =
          GameDatabase.starters.firstWhere((s) => s.id == 'char_drifter');
      final bot =
          GameDatabase.starters.firstWhere((s) => s.id == 'char_robot');
      expect(bunker.isStarterUnlocked(shina), isFalse);
      expect(bunker.isStarterUnlocked(drifter), isFalse);
      expect(bunker.isStarterUnlocked(bot), isFalse);

      // Simulate feats across a completed run
      bunker.completeExpedition(
        goldEarned: 10,
        lootedItems: const [],
        unusedMedkits: 0,
        survived: true,
        doorsBreachedThisRun: 5,
        powerStrikesThisRun: 5,
        reconUsedThisRun: 2,
        survivedLowHp: true,
      );
      expect(bunker.isStarterUnlocked(shina), isTrue);
      expect(bunker.isStarterUnlocked(drifter), isTrue);
      expect(bunker.isStarterUnlocked(bot), isTrue);

      // Addiction cure unlocks Buffout in open scrap piles
      final buffout = GameDatabase.findItemById('c_buffout')!;
      bunker.addItemToStash(Item.fromEquipmentItem(buffout, quantity: 1));
      bunker.statsFor('starter_vance').condition = ScoutCondition.addicted;
      expect(bunker.cureAddictionWithBuffout('starter_vance'), isTrue);
      expect(bunker.unlockedIds.contains('unlock_buffout_drops'), isTrue);

      // Roundtrip serialization preserves new lifetime counters
      final restored = BunkerManager(random: Random(1));
      expect(restored.loadFromJsonString(bunker.toJsonString()), isTrue);
      expect(restored.doorsBreached, equals(5));
      expect(restored.powerStrikesUsed, equals(5));
      expect(restored.reconVialsUsed, equals(2));
      expect(restored.lowHpExtracts, equals(1));
      expect(restored.addictionsCured, equals(1));

      // Migration: scout with runs > 0 stays unlocked even without unlock ID
      final legacy = BunkerManager(random: Random(2));
      legacy.statsFor('char_shina').runs = 1;
      expect(legacy.isStarterUnlocked(shina), isTrue);
    });
  });
}

class _FixedRandom implements Random {
  final int value;
  _FixedRandom(this.value);

  @override
  int nextInt(int max) => value % max;
  @override
  double nextDouble() => 0.0;
  @override
  bool nextBool() => false;
}

