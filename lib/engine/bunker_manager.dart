import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../data/game_database.dart';
import '../domain/models.dart';
import '../domain/vault_models.dart';

part 'bunker_trader.dart';

class BunkerManager extends ChangeNotifier {
  static const int maxMedbayBeds = 3;
  final Random _rng;
  void Function(String json)? onSave;
  bool _isLoading = false;
  int caps = 500;
  List<Item> globalStash = [];
  String? lastDebrief;
  int expeditionCount = 0;

  // Megabonk-style lifetime stats & unlocks
  int totalKills = 0;
  int ratsKilled = 0;
  int bossesKilled = 0;
  int doorsBreached = 0;
  int powerStrikesUsed = 0;
  int addictionsCured = 0;
  int reconVialsUsed = 0;
  int lowHpExtracts = 0;
  final Set<String> unlockedIds = {};
  String selectedStarterId = 'starter_vance';
  final Map<String, CharacterStats> characterStats = {};
  final Map<String, Set<MysteryShotOutcome>> discoveredMixOutcomes = {};

  // Bunker Shady Trader hourly state
  int traderHourBucket = 0;
  bool traderMissionDone = false;
  List<bool> traderShelfRevealed = List<bool>.filled(5, false);
  String? traderFallenStarterId;
  int? traderFallenFloor;
  int? traderFallenRoom;
  String? traderFeedback;

  BunkerManager({Random? random, this.onSave}) : _rng = random ?? Random() {
    _initStarterBunker();
  }

  void _initStarterBunker() {
    // Populate initial starter stash from canonical GameDatabase
    for (final eq in GameDatabase.getWeaponsByTier(1).take(2)) {
      globalStash.add(Item.fromEquipmentItem(eq));
    }
    for (final eq in GameDatabase.getArmorsByTier(1).take(1)) {
      globalStash.add(Item.fromEquipmentItem(eq));
    }
    // Starting medkits
    final medkitEq = GameDatabase.findItemById('c_medkit');
    if (medkitEq != null) {
      globalStash.add(Item.fromEquipmentItem(medkitEq, quantity: 2));
    }

    for (final starter in GameDatabase.starters) {
      characterStats[starter.id] = CharacterStats();
    }
  }

  /// Returns persistent runs/level/kills/recovery stats for a specific scout starter.
  CharacterStats statsFor(String starterId) =>
      characterStats.putIfAbsent(starterId, () => CharacterStats());

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (!_isLoading) {
      onSave?.call(toJsonString());
    }
  }

  void addItemToStash(Item item) {
    if (item.isStackable) {
      final existingIndex = globalStash.indexWhere((i) => i.id == item.id);
      if (existingIndex != -1) {
        globalStash[existingIndex].quantity = min(
          GameConfig.maxStashQuantity,
          globalStash[existingIndex].quantity + item.quantity,
        );
        notifyListeners();
        return;
      }
      item.quantity = min(GameConfig.maxStashQuantity, item.quantity);
    }
    globalStash.add(item);
    notifyListeners();
  }

  int getStashItemCount(String itemId) {
    final item = globalStash.where((i) => i.id == itemId).firstOrNull;
    return item?.quantity ?? 0;
  }

  void _consumeStashItem(String itemId, int qty) {
    final idx = globalStash.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      globalStash[idx].quantity -= qty;
      if (globalStash[idx].quantity <= 0) {
        globalStash.removeAt(idx);
      }
    }
  }

  ScoutStarter get selectedStarter {
    return GameDatabase.starters.firstWhere(
      (s) => s.id == selectedStarterId,
      orElse: () => GameDatabase.starters.first,
    );
  }

  bool isStarterUnlocked(ScoutStarter starter) {
    if (starter.unlockChallengeId == null) return true;
    if (unlockedIds.contains(starter.unlockChallengeId)) return true;
    // Backwards-friendly migration: keep scouts already used on older saves.
    return statsFor(starter.id).runs > 0;
  }

  /// Milestone-based difficulty unlock ladder so new players don't walk
  /// straight into `HARD`/`DEATH` contracts before gearing up.
  bool isContractUnlocked(ExpeditionContract contract) =>
      switch (contract.hazardLevel) {
        <= 1 => true,
        2 => expeditionCount >= 1 || totalKills >= 5,
        3 => bossesKilled >= 1 || expeditionCount >= 3,
        _ => totalKills >= 25 || unlockedIds.length >= 2,
      };

  String contractLockReason(ExpeditionContract contract) =>
      switch (contract.hazardLevel) {
        <= 1 => '',
        2 => 'COMPLETE 1 RUN (OR 5 KILLS)',
        3 => 'DEFEAT 1 APEX BOSS (OR 3 RUNS)',
        _ => '25 KILLS (OR 2 CHALLENGES)',
      };

  void selectStarter(String starterId) {
    final starter = GameDatabase.starters.firstWhere(
      (s) => s.id == starterId,
      orElse: () => GameDatabase.starters.first,
    );
    if (!isStarterUnlocked(starter) || !statsFor(starter.id).isAvailable) {
      return;
    }
    selectedStarterId = starter.id;
    notifyListeners();
  }

  int getChallengeProgress(ChallengeDef challenge) {
    switch (challenge.statKey) {
      case 'rats':
        return ratsKilled;
      case 'bosses':
        return bossesKilled;
      case 'doors':
        return doorsBreached;
      case 'power_strikes':
        return powerStrikesUsed;
      case 'addictions_cured':
        return addictionsCured;
      case 'recon':
        return reconVialsUsed;
      case 'low_hp_extract':
        return lowHpExtracts;
      case 'kills':
      default:
        return totalKills;
    }
  }

  bool isChallengeCompleted(ChallengeDef challenge) {
    return unlockedIds.contains(challenge.id) ||
        getChallengeProgress(challenge) >= challenge.targetCount;
  }

  bool get hasAnyAvailableScout => GameDatabase.starters.any(
    (s) => isStarterUnlocked(s) && statsFor(s.id).isAvailable,
  );

  /// Injects 1 Stimpak to instantly restore a bruised, injured, or sick scout to 100% HP.
  bool treatScoutInMedbay(String starterId) {
    final stats = statsFor(starterId);
    final isBruised =
        stats.condition == ScoutCondition.healthy && stats.savedHp != null;
    if (stats.condition != ScoutCondition.injured &&
        stats.condition != ScoutCondition.sick &&
        !isBruised) {
      return false;
    }
    if (getStashItemCount('c_medkit') <= 0) return false;
    _consumeStashItem('c_medkit', 1);
    stats.condition = ScoutCondition.healthy;
    stats.recoveryRunsLeft = 0;
    stats.savedHp = null;
    notifyListeners();
    return true;
  }

  /// Administers 1 De-Addiction Kit (Buffout) to cure an addicted scout.
  bool cureAddictionWithBuffout(String starterId) {
    final stats = statsFor(starterId);
    if (stats.condition != ScoutCondition.addicted) return false;
    if (getStashItemCount('c_buffout') <= 0) return false;
    _consumeStashItem('c_buffout', 1);
    addictionsCured++;
    stats.condition = ScoutCondition.healthy;
    stats.recoveryRunsLeft = 0;
    for (final c in GameDatabase.challenges) {
      if (!unlockedIds.contains(c.id) &&
          getChallengeProgress(c) >= c.targetCount) {
        unlockedIds.add(c.id);
      }
    }
    notifyListeners();
    return true;
  }

  /// Deploys the selected starter (or an expendable Vault Intern if all scouts are down/dead).
  /// Deducts up to [GameConfig.maxLoadoutSlots] packed supplies and
  /// [GameConfig.maxToolSlots] breaching tools (`KEY`, `PICK`) from Vault stock on launch.
  ScoutCharacter deployExpeditionScout({
    int stimpaks = 0,
    int psychos = 0,
    int vodkas = 0,
    int keys = 0,
    int lockpicks = 0,
  }) {
    final availableMeds = getStashItemCount('c_medkit');
    final availablePsycho = getStashItemCount('c_psycho');
    final availableVodka = getStashItemCount('c_vodka');
    final availableKeys = getStashItemCount('c_key');
    final availablePicks = getStashItemCount('c_lockpick');

    int remaining = GameConfig.maxLoadoutSlots;
    final deployMeds = max(0, min(stimpaks, min(availableMeds, remaining)));
    remaining -= deployMeds;

    final deployPsychos = max(0, min(psychos, min(availablePsycho, remaining)));
    remaining -= deployPsychos;

    final deployVodkas = max(0, min(vodkas, min(availableVodka, remaining)));

    int toolRemaining = GameConfig.maxToolSlots;
    final deployKeys = max(0, min(keys, min(availableKeys, toolRemaining)));
    toolRemaining -= deployKeys;
    final deployPicks =
        max(0, min(lockpicks, min(availablePicks, toolRemaining)));

    if (deployMeds > 0) _consumeStashItem('c_medkit', deployMeds);
    if (deployPsychos > 0) _consumeStashItem('c_psycho', deployPsychos);
    if (deployVodkas > 0) _consumeStashItem('c_vodka', deployVodkas);
    if (deployKeys > 0) _consumeStashItem('c_key', deployKeys);
    if (deployPicks > 0) _consumeStashItem('c_lockpick', deployPicks);

    if (!hasAnyAvailableScout) {
      return ScoutCharacter(
        name: 'Vault Intern',
        maxHp: 70,
        medkits: deployMeds,
        psychos: deployPsychos,
        vodkas: deployVodkas,
        keys: deployKeys,
        lockpicks: deployPicks,
      );
    }

    var starter = selectedStarter;
    if (!isStarterUnlocked(starter) || !statsFor(starter.id).isAvailable) {
      starter = GameDatabase.starters.firstWhere(
        (s) => isStarterUnlocked(s) && statsFor(s.id).isAvailable,
      );
      selectedStarterId = starter.id;
    }
    final deployStats = statsFor(starter.id);
    final deployed = ScoutCharacter(
      name: starter.name,
      trait: starter.trait,
      maxHp: starter.maxHp,
      medkits: deployMeds,
      psychos: deployPsychos,
      vodkas: deployVodkas,
      keys: deployKeys,
      lockpicks: deployPicks,
      starterWeapon: starter.weapon,
      starterArmor: starter.armor,
    );
    if (deployStats.savedHp != null) {
      deployed.currentHp = deployStats.savedHp!.clamp(1, starter.maxHp);
    }
    return deployed;
  }

  /// Records lifetime & per-character kills/runs/level, unlocks, and banks Caps/supplies.
  List<ChallengeDef> completeExpedition({
    required int goldEarned,
    required List<EquipmentItem> lootedItems,
    required int unusedMedkits,
    int unusedPsychos = 0,
    int unusedVodkas = 0,
    int unusedKeys = 0,
    int unusedLockpicks = 0,
    int unusedStealthboys = 0,
    required bool survived,
    bool earlyExit = false,
    int? remainingHp,
    bool caughtSickness = false,
    bool becameAddicted = false,
    String? starterId,
    int kills = 0,
    int ratKills = 0,
    int bossKills = 0,
    int doorsBreachedThisRun = 0,
    int powerStrikesThisRun = 0,
    int reconUsedThisRun = 0,
    bool survivedLowHp = false,
  }) {
    final activeId = starterId ?? selectedStarterId;
    expeditionCount++;
    totalKills += kills;
    ratsKilled += ratKills;
    bossesKilled += bossKills;
    doorsBreached += doorsBreachedThisRun;
    powerStrikesUsed += powerStrikesThisRun;
    reconVialsUsed += reconUsedThisRun;
    if (survived && survivedLowHp) lowHpExtracts++;
    statsFor(activeId).recordRun(kills: kills);

    // Tick down recovery & passively heal resting scouts (+35% maxHp per run)
    for (final entry in characterStats.entries) {
      if (entry.key == activeId) continue;
      final s = entry.value;
      final maxHp = GameDatabase.starters
              .where((st) => st.id == entry.key)
              .map((st) => st.maxHp)
              .firstOrNull ??
          100;
      if (s.condition != ScoutCondition.dead && s.recoveryRunsLeft > 0) {
        s.recoveryRunsLeft--;
        if (s.recoveryRunsLeft == 0) {
          s.condition = ScoutCondition.healthy;
          s.savedHp = null;
        } else if (s.condition == ScoutCondition.injured) {
          final current = s.displayHp(maxHp);
          final healed =
              current + ((maxHp - current) / (s.recoveryRunsLeft + 1)).round();
          s.savedHp = healed >= maxHp ? null : healed;
        }
      } else if (s.condition != ScoutCondition.dead && s.savedHp != null) {
        final healed = s.savedHp! + (maxHp * 0.35).round();
        s.savedHp = healed >= maxHp ? null : healed;
      }
    }

    // Persist active scout HP on extract (full HP clears savedHp)
    final activeStats = statsFor(activeId);
    if (survived && remainingHp != null) {
      final maxHp = GameDatabase.starters
          .where((st) => st.id == activeId)
          .map((st) => st.maxHp)
          .firstOrNull ?? 100;
      activeStats.savedHp = remainingHp >= maxHp ? null : remainingHp.clamp(1, maxHp);
    } else if (!survived) {
      activeStats.savedHp = 0;
    }

    // Apply post-run trauma, addiction, or ration sickness (auto-recovers per run)
    if (!survived) {
      activeStats.condition = ScoutCondition.injured;
      activeStats.recoveryRunsLeft = 2;
    } else if (survived && becameAddicted) {
      activeStats.condition = ScoutCondition.addicted;
      activeStats.recoveryRunsLeft = 2;
    } else if (survived && caughtSickness) {
      activeStats.condition = ScoutCondition.sick;
      activeStats.recoveryRunsLeft = 1;
    }

    _ensureAtLeastOneAvailableScout();

    final newlyUnlocked = <ChallengeDef>[];
    for (final c in GameDatabase.challenges) {
      if (!unlockedIds.contains(c.id) &&
          getChallengeProgress(c) >= c.targetCount) {
        unlockedIds.add(c.id);
        newlyUnlocked.add(c);
      }
    }

    int bankedCount = 0;
    int autoScrapCaps = 0;
    if (survived) {
      caps += goldEarned;
      for (final eq in lootedItems) {
        if (eq.isConsumable) {
          // Rations (food) are mission-only and never carried back to the Vault.
          if (eq.consumableEffect == ConsumableEffect.food ||
            eq.consumableEffect == ConsumableEffect.recon) {
          continue;
        }
          addItemToStash(Item.fromEquipmentItem(eq));
          bankedCount++;
        } else if (eq.isWeapon || eq.isArmor) {
          autoScrapCaps += eq.scrapValue;
        }
      }
      caps += autoScrapCaps;
      if (unusedMedkits > 0) {
        final medkitEq = GameDatabase.findItemById('c_medkit');
        if (medkitEq != null) {
          addItemToStash(Item.fromEquipmentItem(medkitEq, quantity: unusedMedkits));
          bankedCount += unusedMedkits;
        }
      }
      if (unusedPsychos > 0) {
        final psychoEq =
            GameDatabase.consumables.firstWhere((c) => c.id == 'c_psycho');
        addItemToStash(
          Item.fromEquipmentItem(psychoEq, quantity: unusedPsychos),
        );
        bankedCount += unusedPsychos;
      }
      if (unusedVodkas > 0) {
        final vodkaEq =
            GameDatabase.consumables.firstWhere((c) => c.id == 'c_vodka');
        addItemToStash(
          Item.fromEquipmentItem(vodkaEq, quantity: unusedVodkas),
        );
        bankedCount += unusedVodkas;
      }
      if (unusedStealthboys > 0) {
        final stealthEq = GameDatabase.consumables
            .firstWhere((c) => c.id == 'c_stealthboy');
        addItemToStash(
          Item.fromEquipmentItem(stealthEq, quantity: unusedStealthboys),
        );
        bankedCount += unusedStealthboys;
      }
      if (unusedKeys > 0) {
        final keyEq =
            GameDatabase.consumables.firstWhere((c) => c.id == 'c_key');
        addItemToStash(Item.fromEquipmentItem(keyEq, quantity: unusedKeys));
        bankedCount += unusedKeys;
      }
      if (unusedLockpicks > 0) {
        final pickEq =
            GameDatabase.consumables.firstWhere((c) => c.id == 'c_lockpick');
        addItemToStash(
          Item.fromEquipmentItem(pickEq, quantity: unusedLockpicks),
        );
        bankedCount += unusedLockpicks;
      }
      lastDebrief = earlyExit
          ? 'RETREATED WITH +$goldEarned CAPS & $bankedCount PACKED SUPPLIES (SCAVENGED LOOT LOST).'
          : 'EXTRACTED +$goldEarned CAPS & $bankedCount SUPPLIES. +$kills KILLS.';
    } else {
      final fallenName = GameDatabase.starters
          .where((s) => s.id == activeId)
          .map((s) => s.name)
          .firstOrNull ??
          selectedStarter.name;
      lastDebrief =
          '${fallenName.toUpperCase()} FLATLINED. CLONE AUTO-REVIVED.';
    }
    if (newlyUnlocked.isNotEmpty) {
      lastDebrief =
          '$lastDebrief • UNLOCKED: ${newlyUnlocked.map((c) => c.title).join(', ')}!';
    }
    // Clamp Caps to maxCaps (99,999) and reset the 5-card gamble board each run.
    caps = min(GameConfig.maxCaps, caps);
    traderShelfRevealed = List<bool>.filled(
      BunkerTraderExtension.shelfSlotCount,
      false,
    );
    notifyListeners();
    return newlyUnlocked;
  }

  void _ensureAtLeastOneAvailableScout() {
    final unlocked = GameDatabase.starters.where(isStarterUnlocked).toList();
    if (unlocked.isEmpty) return;

    final anyAvailable = unlocked.any((s) => statsFor(s.id).isAvailable);
    if (!anyAvailable) {
      // Anti-softlock: clear the recovering non-dead scout closest to recovery
      final recoverable = unlocked
          .where((s) => statsFor(s.id).condition != ScoutCondition.dead)
          .toList()
        ..sort(
          (a, b) => statsFor(a.id)
              .recoveryRunsLeft
              .compareTo(statsFor(b.id).recoveryRunsLeft),
        );
      if (recoverable.isNotEmpty) {
        final s = statsFor(recoverable.first.id);
        s.condition = ScoutCondition.healthy;
        s.recoveryRunsLeft = 0;
        s.savedHp = null;
      }
    }

    if (!statsFor(selectedStarterId).isAvailable) {
      final fallback = unlocked.where((s) => statsFor(s.id).isAvailable);
      if (fallback.isNotEmpty) {
        selectedStarterId = fallback.first.id;
      }
    }
  }

  Map<String, dynamic> toJson() => {
    'caps': caps,
    'expeditionCount': expeditionCount,
    'totalKills': totalKills,
    'ratsKilled': ratsKilled,
    'bossesKilled': bossesKilled,
    'doorsBreached': doorsBreached,
    'powerStrikesUsed': powerStrikesUsed,
    'addictionsCured': addictionsCured,
    'reconVialsUsed': reconVialsUsed,
    'lowHpExtracts': lowHpExtracts,
    'selectedStarterId': selectedStarterId,
    'lastDebrief': lastDebrief,
    'unlockedIds': unlockedIds.toList(),
    'globalStash': globalStash.map((i) => i.toJson()).toList(),
    'characterStats': characterStats.map(
      (k, v) => MapEntry(k, v.toJson()),
    ),
    'discoveredMixOutcomes': discoveredMixOutcomes.map(
      (k, v) => MapEntry(k, v.map((o) => o.name).toList()),
    ),
    'traderHourBucket': traderHourBucket,
    'traderMissionDone': traderMissionDone,
    'traderShelfRevealed': traderShelfRevealed,
    'traderFallenStarterId': traderFallenStarterId,
    'traderFallenFloor': traderFallenFloor,
    'traderFallenRoom': traderFallenRoom,
  };

  String toJsonString() => jsonEncode(toJson());

  void loadFromJson(Map<String, dynamic> json) {
    _isLoading = true;
    try {
      caps = json['caps'] as int? ?? caps;
      expeditionCount = json['expeditionCount'] as int? ?? 0;
      totalKills = json['totalKills'] as int? ?? 0;
      ratsKilled = json['ratsKilled'] as int? ?? 0;
      bossesKilled = json['bossesKilled'] as int? ?? 0;
      doorsBreached = json['doorsBreached'] as int? ?? 0;
      powerStrikesUsed = json['powerStrikesUsed'] as int? ?? 0;
      addictionsCured = json['addictionsCured'] as int? ?? 0;
      reconVialsUsed = json['reconVialsUsed'] as int? ?? 0;
      lowHpExtracts = json['lowHpExtracts'] as int? ?? 0;
      selectedStarterId =
          json['selectedStarterId'] as String? ?? selectedStarterId;
      lastDebrief = json['lastDebrief'] as String?;

      unlockedIds
        ..clear()
        ..addAll(
          (json['unlockedIds'] as List<dynamic>? ?? const [])
              .whereType<String>(),
        );

      final stashJson = json['globalStash'];
      if (stashJson is List<dynamic>) {
        globalStash = stashJson
            .whereType<Map<String, dynamic>>()
            .map(Item.fromJson)
            .toList();
      }

      final statsJson = json['characterStats'];
      if (statsJson is Map<String, dynamic>) {
        characterStats.clear();
        for (final entry in statsJson.entries) {
          if (entry.value is Map<String, dynamic>) {
            characterStats[entry.key] =
                CharacterStats.fromJson(entry.value as Map<String, dynamic>);
          }
        }
      }
      final mixJson = json['discoveredMixOutcomes'];
      if (mixJson is Map<String, dynamic>) {
        discoveredMixOutcomes.clear();
        for (final entry in mixJson.entries) {
          if (entry.value is List<dynamic>) {
            final set = <MysteryShotOutcome>{};
            for (final rawName in entry.value as List<dynamic>) {
              final match = MysteryShotOutcome.values
                  .where((o) => o.name == rawName)
                  .firstOrNull;
              if (match != null) set.add(match);
            }
            discoveredMixOutcomes[entry.key] = set;
          }
        }
      }
      traderHourBucket = json['traderHourBucket'] as int? ?? 0;
      traderMissionDone = json['traderMissionDone'] as bool? ?? false;
      final rawShelf = json['traderShelfRevealed'];
      if (rawShelf is List<dynamic> && rawShelf.length == 5) {
        traderShelfRevealed = rawShelf.map((e) => e == true).toList();
      } else {
        traderShelfRevealed = List<bool>.filled(5, false);
      }
      traderFallenStarterId = json['traderFallenStarterId'] as String?;
      traderFallenFloor = json['traderFallenFloor'] as int?;
      traderFallenRoom = json['traderFallenRoom'] as int?;
      _ensureAtLeastOneAvailableScout();
      ensureTraderHourCurrent(notify: false);
      notifyListeners();
    } finally {
      _isLoading = false;
    }
  }

  bool loadFromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        loadFromJson(decoded);
        return true;
      }
    } catch (_) {
      // Ignore corrupt save payloads safely
    }
    return false;
  }
}
