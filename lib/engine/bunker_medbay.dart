part of 'bunker_manager.dart';

extension BunkerMedbayExtension on BunkerManager {
  List<String> get medbayOccupantIds => characterStats.entries
      .where((e) => e.value.occupiesMedbayBed)
      .map((e) => e.key)
      .toList();

  int get occupiedMedbayBeds => medbayOccupantIds.length;

  bool get hasFreeMedbayBed => occupiedMedbayBeds < BunkerManager.maxMedbayBeds;

  int get totalCookingMaterialsCount => BunkerManager._cookingMaterialIds.fold(
    0,
    (sum, id) => sum + getStashItemCount(id),
  );

  bool treatScoutInMedbay(String starterId) {
    final stats = statsFor(starterId);
    if (stats.condition != ScoutCondition.injured &&
        stats.condition != ScoutCondition.sick) {
      return false;
    }
    if (getStashItemCount('c_medkit') <= 0) return false;
    _consumeStashItem('c_medkit', 1);
    stats.condition = ScoutCondition.healthy;
    stats.recoveryRunsLeft = 0;
    _notify();
    return true;
  }

  bool cureAddictionWithBuffout(String starterId) {
    final stats = statsFor(starterId);
    if (stats.condition != ScoutCondition.addicted) return false;
    if (getStashItemCount('c_buffout') <= 0) return false;
    _consumeStashItem('c_buffout', 1);
    stats.condition = ScoutCondition.healthy;
    stats.recoveryRunsLeft = 0;
    lastDebrief = 'BUFFOUT INJECTED. CHEM ADDICTION CLEARED.';
    _notify();
    return true;
  }

  String describeMysteryMix(MysteryMixDef mix) {
    final witnessed = discoveredMixOutcomes[mix.id] ?? const {};
    final lines = <String>[mix.baseDescription];
    if (witnessed.contains(MysteryShotOutcome.heal)) {
      lines.add('• Observed: Restores scout to duty.');
    }
    if (witnessed.contains(MysteryShotOutcome.poison)) {
      lines.add('• Risk: Toxic sickness (+2R recovery).');
    }
    if (witnessed.contains(MysteryShotOutcome.fatal)) {
      lines.add('• Risk: Fatal overdose.');
    }
    return lines.join('\n');
  }

  /// Cooks a named mystery mix from its ingredient and injects it, recording any witnessed outcome.
  MysteryShotOutcome? cookAndInjectMysteryMix(String mixId, String starterId) {
    final stats = statsFor(starterId);
    if (stats.condition != ScoutCondition.injured &&
        stats.condition != ScoutCondition.sick &&
        stats.condition != ScoutCondition.addicted) {
      return null;
    }
    final mix = GameDatabase.mysteryMixes
        .where((m) => m.id == mixId)
        .firstOrNull;
    if (mix == null || getStashItemCount(mix.ingredientId) <= 0) return null;
    _consumeStashItem(mix.ingredientId, 1);

    final total = mix.healWeight + mix.poisonWeight + mix.fatalWeight;
    final roll = _rng.nextInt(max(1, total));
    final MysteryShotOutcome outcome;
    if (roll < mix.healWeight) {
      outcome = MysteryShotOutcome.heal;
      stats.condition = ScoutCondition.healthy;
      stats.recoveryRunsLeft = 0;
      lastDebrief = '${mix.name.toUpperCase()} WORKED! SCOUT CLEARED FOR DUTY.';
    } else if (roll < mix.healWeight + mix.poisonWeight) {
      outcome = MysteryShotOutcome.poison;
      stats.condition = ScoutCondition.sick;
      stats.recoveryRunsLeft += 2;
      lastDebrief =
          '${mix.name.toUpperCase()} BACKFIRED! TOXIC SICKNESS (+2R).';
    } else {
      outcome = MysteryShotOutcome.fatal;
      stats.condition = ScoutCondition.dead;
      stats.recoveryRunsLeft = 0;
      stats.isBuried = false;
      lastDebrief =
          '${mix.name.toUpperCase()} CAUSED FATAL OVERDOSE. BURIAL CLOTH REQUIRED.';
    }

    discoveredMixOutcomes.putIfAbsent(mix.id, () => <MysteryShotOutcome>{}).add(
      outcome,
    );
    _ensureAtLeastOneAvailableScout();
    _notify();
    return outcome;
  }

  /// Cooks 1 wasteland material into a mystery injection: Heal (60%), Poison (25%), or Fatal (15%).
  MysteryShotOutcome? cookMysteryInjection(String starterId) {
    final stats = statsFor(starterId);
    if (stats.condition != ScoutCondition.injured &&
        stats.condition != ScoutCondition.sick) {
      return null;
    }
    String? matId;
    for (final id in BunkerManager._cookingMaterialIds) {
      if (getStashItemCount(id) > 0) {
        matId = id;
        break;
      }
    }
    if (matId == null) return null;
    _consumeStashItem(matId, 1);

    final roll = _rng.nextInt(100);
    final MysteryShotOutcome outcome;
    if (roll < 60) {
      outcome = MysteryShotOutcome.heal;
      stats.condition = ScoutCondition.healthy;
      stats.recoveryRunsLeft = 0;
      lastDebrief = 'MEDBAY SHOT WORKED! SCOUT CLEARED FOR DUTY.';
    } else if (roll < 85) {
      outcome = MysteryShotOutcome.poison;
      stats.condition = ScoutCondition.sick;
      stats.recoveryRunsLeft += 2;
      lastDebrief = 'BOTCHED MIX! SCOUT POISONED (+2 RECOVERY RUNS).';
    } else {
      outcome = MysteryShotOutcome.fatal;
      stats.condition = ScoutCondition.dead;
      stats.recoveryRunsLeft = 0;
      stats.isBuried = false;
      lastDebrief = 'FATAL OVERDOSE IN MEDBAY. BURIAL CLOTH REQUIRED.';
    }

    _ensureAtLeastOneAvailableScout();
    _notify();
    return outcome;
  }

  /// Wraps a fallen scout in Burial Cloth to free their Medbay bed.
  bool buryScoutWithCloth(String starterId) {
    final stats = statsFor(starterId);
    if (stats.condition != ScoutCondition.dead || stats.isBuried) {
      return false;
    }
    if (getStashItemCount(GameDatabase.burialCloth.id) <= 0) return false;
    _consumeStashItem(GameDatabase.burialCloth.id, 1);
    stats.isBuried = true;
    lastDebrief = 'FALLEN SCOUT WRAPPED & DISPOSED. MEDBAY BED CLEARED.';
    _notify();
    return true;
  }

  bool unlockMedbay() {
    if (medbay.isUnlocked || caps < GameConfig.medbayUnlockCost) return false;
    caps -= GameConfig.medbayUnlockCost;
    medbay.isUnlocked = true;
    _notify();
    return true;
  }

  bool canCraftMedbay() {
    return getStashItemCount('med_syringe') >= 1 &&
        getStashItemCount('med_herb') >= 2 &&
        getStashItemCount('chem_expired') >= 1;
  }

  void addCraftingMaterials({int syringe = 1, int herb = 2, int chem = 1}) {
    final sEq = GameDatabase.findItemById('med_syringe');
    final hEq = GameDatabase.findItemById('med_herb');
    final cEq = GameDatabase.findItemById('chem_expired');
    if (sEq != null) addItemToStash(Item.fromEquipmentItem(sEq, quantity: syringe));
    if (hEq != null) addItemToStash(Item.fromEquipmentItem(hEq, quantity: herb));
    if (cEq != null) addItemToStash(Item.fromEquipmentItem(cEq, quantity: chem));
  }

  void startMedbayCrafting() {
    if (!medbay.isUnlocked ||
        medbay.isCrafting ||
        medbay.outputReady ||
        !canCraftMedbay()) {
      return;
    }
    _consumeStashItem('med_syringe', 1);
    _consumeStashItem('med_herb', 2);
    _consumeStashItem('chem_expired', 1);
    medbay.isCrafting = true;
    medbay.minutesRemaining = GameConfig.medbayCraftingTime;
    _notify();
  }

  void completeMedbayCrafting() {
    if (!medbay.isUnlocked || !medbay.isCrafting) return;
    medbay.minutesRemaining = 0;
    medbay.isCrafting = false;
    medbay.outputReady = true;
    _notify();
  }

  void claimMedbay() {
    if (!medbay.isUnlocked || !medbay.outputReady) return;
    final medkitEq = GameDatabase.findItemById('c_medkit');
    if (medkitEq != null) {
      addItemToStash(Item.fromEquipmentItem(medkitEq, quantity: 2));
    }
    medbay.isCrafting = false;
    medbay.outputReady = false;
    _notify();
  }
}
