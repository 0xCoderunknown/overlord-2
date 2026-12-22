part of 'bunker_manager.dart';

/// Bonus reward types for the Bunker Shady Trader's hourly seeded mission.
enum TraderRewardType {
  stimpaks2,
  caps150,
  mysteryHpKit,
}

extension TraderRewardInfo on TraderRewardType {
  String get label => switch (this) {
        TraderRewardType.stimpaks2 => '2× STIMPAK',
        TraderRewardType.caps150 => '150 CAPS',
        TraderRewardType.mysteryHpKit => 'MYSTERY HP KIT (STIM OR 1C)',
      };
}

/// A single slot on the Bunker Shady Trader's 5-slot hourly mystery shelf.
class TraderShelfSlot {
  final int index;
  final bool revealed;
  final String label;
  final String? itemId;
  final int bonusCaps;

  const TraderShelfSlot({
    required this.index,
    required this.revealed,
    required this.label,
    this.itemId,
    this.bonusCaps = 0,
  });
}

extension BunkerTraderExtension on BunkerManager {
  static const int bunkerStimpakCost = 100;
  static const int shelfRevealCost = 40;
  static const int shelfSlotCount = 5;
  static const int msPerHour = 3600000;

  static int currentHourBucket({int? nowMs}) =>
      (nowMs ?? DateTime.now().millisecondsSinceEpoch) ~/ msPerHour;

  /// Minutes remaining until the current hourly Trader shelf & mission rotate.
  int traderMinutesLeft({int? nowMs}) {
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final remMs = msPerHour - (now % msPerHour);
    return max(1, (remMs / 60000).ceil());
  }

  /// Syncs the Trader's hourly bucket.
  /// - Ignores backward clock skew (`bucket <= traderHourBucket`) to prevent free resets.
  /// - On forward rollover, any scout stuck on the expired mission automatically
  ///   limps back into Medbay recovery (`recoveryRunsLeft = 1`).
  bool ensureTraderHourCurrent({int? nowMs, bool notify = true}) {
    final bucket = currentHourBucket(nowMs: nowMs);
    if (bucket <= traderHourBucket) return false;

    String? returnNote;
    if (traderFallenStarterId != null) {
      final id = traderFallenStarterId!;
      final s = statsFor(id);
      if (s.condition != ScoutCondition.dead) {
        s.condition = ScoutCondition.injured;
        s.recoveryRunsLeft = 1;
      }
      final name = GameDatabase.starters
          .where((st) => st.id == id)
          .map((st) => st.name)
          .firstOrNull;
      returnNote =
          '${(name ?? 'SCOUT').toUpperCase()} LIMPED BACK — RECOVERING IN MEDBAY.';
    }

    traderHourBucket = bucket;
    traderMissionDone = false;
    traderShelfRevealed = List<bool>.filled(shelfSlotCount, false);
    traderFallenStarterId = null;
    traderFallenFloor = null;
    traderFallenRoom = null;
    if (returnNote != null) {
      lastDebrief = returnNote;
      traderFeedback = returnNote;
    }
    if (notify) notifyListeners();
    return true;
  }

  /// Adds [qty] of [itemId] to Vault stash, returning how many overflowed
  /// beyond [GameConfig.maxStashQuantity].
  int _addSupplyWithOverflow(String itemId, {int qty = 1}) {
    final eq = GameDatabase.findItemById(itemId);
    if (eq == null) return qty;
    final current = getStashItemCount(itemId);
    final space = max(0, GameConfig.maxStashQuantity - current);
    final toAdd = min(qty, space);
    if (toAdd > 0) {
      addItemToStash(Item.fromEquipmentItem(eq, quantity: toAdd));
    }
    return qty - toAdd;
  }

  /// Fixed Vault-rate Stimpak (100C vs 150C field markup).
  bool buyBunkerTraderStimpak({int? nowMs}) {
    ensureTraderHourCurrent(nowMs: nowMs, notify: false);
    if (caps < bunkerStimpakCost) return false;
    if (getStashItemCount('c_medkit') >= GameConfig.maxStashQuantity) {
      traderFeedback = 'STASH FULL (${GameConfig.maxStashQuantity} STIMPAKS).';
      notifyListeners();
      return false;
    }
    caps -= bunkerStimpakCost;
    traderFeedback = 'TRADER: "100C at home, 150C out there. +1 STIMPAK."';
    _addSupplyWithOverflow('c_medkit');
    return true;
  }

  /// Deterministic slot contents for the given hour bucket & slot index.
  /// Weapons are restricted inside the Vault.
  TraderShelfSlot _computeShelfSlot(int index) {
    final r = Random(traderHourBucket * 31 + index * 17 + 7);
    final roll = r.nextInt(100);
    final revealed =
        index < traderShelfRevealed.length && traderShelfRevealed[index];
    // Rebalanced mystery odds (40% troll refund, 25% Lockpick, 25% mid, 10% Stimpak)
    if (roll < 10) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 STIMPAK',
        itemId: 'c_medkit',
      );
    } else if (roll < 18) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 PSYCHO',
        itemId: 'c_psycho',
      );
    } else if (roll < 26) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 VODKA',
        itemId: 'c_vodka',
      );
    } else if (roll < 35) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 MASTER KEY',
        itemId: 'c_key',
      );
    } else if (roll < 60) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 LOCKPICK',
        itemId: 'c_lockpick',
      );
    }
    final refund = 10 + r.nextInt(16); // 10..25 Caps troll refund
    return TraderShelfSlot(
      index: index,
      revealed: revealed,
      label: '+${refund}C REFUND',
      bonusCaps: refund,
    );
  }

  List<TraderShelfSlot> getTraderShelf({int? nowMs}) {
    if (traderHourBucket == 0) {
      traderHourBucket = currentHourBucket(nowMs: nowMs);
    } else if (currentHourBucket(nowMs: nowMs) > traderHourBucket) {
      ensureTraderHourCurrent(nowMs: nowMs, notify: false);
    }
    return [for (int i = 0; i < shelfSlotCount; i++) _computeShelfSlot(i)];
  }

  /// Pays flat `40C` to reveal and claim a mystery shelf slot for the current hour.
  /// Refunds `40C` automatically if the item would overflow the stash cap.
  TraderShelfSlot? revealTraderShelfSlot(int index, {int? nowMs}) {
    ensureTraderHourCurrent(nowMs: nowMs, notify: false);
    if (index < 0 || index >= shelfSlotCount) return null;
    if (traderShelfRevealed[index]) return null;
    if (caps < shelfRevealCost) return null;

    caps -= shelfRevealCost;
    traderShelfRevealed[index] = true;
    final slot = _computeShelfSlot(index);
    if (slot.itemId != null) {
      final overflow = _addSupplyWithOverflow(slot.itemId!);
      if (overflow > 0) {
        caps += shelfRevealCost;
        traderFeedback =
            'STASH FULL FOR ${slot.label} — REFUNDED ${shelfRevealCost}C.';
        notifyListeners();
      } else {
        traderFeedback = 'MYSTERY SLOT: ${slot.label} (-${shelfRevealCost}C).';
        notifyListeners();
      }
    } else {
      caps += slot.bonusCaps;
      traderFeedback =
          'MYSTERY SLOT: ${slot.label} (-${shelfRevealCost}C). HOUSE SAYS HI.';
      notifyListeners();
    }
    return slot;
  }

  /// Deterministic bonus reward type for this hour's seeded Trader Mission.
  TraderRewardType get hourlyTraderRewardType {
    final bucket = traderHourBucket == 0 ? currentHourBucket() : traderHourBucket;
    final roll = Random(bucket * 97 + 13).nextInt(100);
    if (roll < 35) return TraderRewardType.stimpaks2;
    if (roll < 70) return TraderRewardType.caps150;
    return TraderRewardType.mysteryHpKit;
  }

  /// Deterministic hourly contract with fixed balanced difficulty (`hazardLevel: 2`).
  ExpeditionContract buildHourlyTraderContract({int? nowMs}) {
    final bucket = traderHourBucket == 0
        ? currentHourBucket(nowMs: nowMs)
        : traderHourBucket;
    final r = Random(bucket * 53 + 3);
    final floors = 2 + r.nextInt(3); // 2..4 floors
    return ExpeditionContract(
      id: 'contract_trader_$bucket',
      title: 'TRADER BOUNTY',
      subtitle: 'Hourly Seed • Fixed Layout',
      floorCount: floors,
      minFloors: floors,
      maxFloors: floors,
      roomsPerFloor: 4,
      enemyChance: 40,
      scrapChance: 32,
      bountyMultiplier: 1,
      hazardLevel: 2,
      lootFocus: hourlyTraderRewardType.label,
    );
  }

  void recordTraderFallenScout({
    required String starterId,
    required int floor,
    required int room,
    int? nowMs,
  }) {
    ensureTraderHourCurrent(nowMs: nowMs, notify: false);
    if (!GameDatabase.starters.any((s) => s.id == starterId)) return;
    traderFallenStarterId = starterId;
    traderFallenFloor = floor;
    traderFallenRoom = room;
    notifyListeners();
  }

  void clearTraderFallenScout(String starterId) {
    if (traderFallenStarterId == starterId) {
      traderFallenStarterId = null;
      traderFallenFloor = null;
      traderFallenRoom = null;
      final s = statsFor(starterId);
      if (s.condition != ScoutCondition.dead) {
        s.condition = ScoutCondition.injured;
        s.recoveryRunsLeft = 1;
      }
      final name = GameDatabase.starters
          .where((st) => st.id == starterId)
          .map((st) => st.name)
          .firstOrNull;
      final msg =
          'RESCUED ${(name ?? 'SCOUT').toUpperCase()}! RECOVERING IN MEDBAY.';
      lastDebrief = msg;
      traderFeedback = msg;
      notifyListeners();
    }
  }

  /// Claims the hourly Trader Mission bonus reward once per hour.
  /// Converts overflowing Stimpaks to `100C` each so players never lose rewards.
  String? claimHourlyTraderReward({int? nowMs}) {
    ensureTraderHourCurrent(nowMs: nowMs, notify: false);
    if (traderMissionDone) return null;
    traderMissionDone = true;

    final reward = hourlyTraderRewardType;
    final String note;
    switch (reward) {
      case TraderRewardType.stimpaks2:
        final overflow = _addSupplyWithOverflow('c_medkit', qty: 2);
        if (overflow > 0) {
          final refund = overflow * bunkerStimpakCost;
          caps += refund;
          note = 'TRADER BONUS: +${2 - overflow}× STIMPAK & +${refund}C (FULL).';
        } else {
          note = 'TRADER BONUS: +2× STIMPAK!';
        }
      case TraderRewardType.caps150:
        caps += 150;
        note = 'TRADER BONUS: +150 CAPS!';
      case TraderRewardType.mysteryHpKit:
        if (_rng.nextInt(100) < 60) {
          final overflow = _addSupplyWithOverflow('c_medkit');
          if (overflow > 0) {
            caps += bunkerStimpakCost;
            note = 'MYSTERY HP KIT: +${bunkerStimpakCost}C (STIM STASH FULL)!';
          } else {
            note = 'MYSTERY HP KIT: +1 STIMPAK!';
          }
        } else {
          caps += 1;
          note = 'MYSTERY HP KIT: LITERALLY 1 CAP. LOL.';
        }
    }
    lastDebrief = note;
    traderFeedback = note;
    notifyListeners();
    return note;
  }
}
