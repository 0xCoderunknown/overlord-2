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
        TraderRewardType.mysteryHpKit => 'RIGGED CRATE (RNG SCAM)',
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
  static const int bunkerStimpakCost = 50;
  static const int shelfRevealBaseCost = 10;
  static const int shelfSlotCount = 5;
  static const int msPerHour = 3600000;

  /// Fixed Vault-rate essentials shown in the Trader's `MARKET` tab.
  static const List<({String itemId, String label, int cost})> marketStock = [
    (itemId: 'c_lockpick', label: 'LOCKPICK', cost: 20),
    (itemId: 'c_key', label: 'MASTER KEY', cost: 35),
    (itemId: 'c_psycho', label: 'PSYCHO CHEM', cost: 45),
    (itemId: 'c_vodka', label: 'VODKA', cost: 45),
    (itemId: 'c_medkit', label: 'STIMPAK', cost: 50),
    (itemId: 'c_buffout', label: 'BUFFOUT', cost: 55),
    (itemId: 'c_stealthboy', label: 'STEALTHBOY', cost: 60),
  ];

  /// Whether all 5 mystery cards in the current hour have been flipped.
  bool get isShelfSoldOut =>
      traderShelfRevealed.where((r) => r).length >= shelfSlotCount;

  /// Escalating cost for the next unrevealed card: `10 → 20 → 30 → 40 → 50C`
  /// (`0` once all cards are revealed).
  int get nextShelfRevealCost {
    final used = traderShelfRevealed.where((r) => r).length;
    if (used >= shelfSlotCount) return 0;
    return shelfRevealBaseCost * (used + 1);
  }

  /// Adds [amount] Caps clamped to [GameConfig.maxCaps] (`99,999`).
  bool addCapsCapped(int amount) {
    final next = caps + amount;
    if (next >= GameConfig.maxCaps) {
      caps = GameConfig.maxCaps;
      return true;
    }
    caps = max(0, next);
    return false;
  }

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

  /// Fixed Vault-rate Stimpak (50C vs 150C field markup).
  bool buyBunkerTraderStimpak({int? nowMs}) =>
      buyBunkerTraderMarketItem('c_medkit', nowMs: nowMs);

  /// Purchases one guaranteed essential from [marketStock].
  bool buyBunkerTraderMarketItem(String itemId, {int? nowMs}) {
    ensureTraderHourCurrent(nowMs: nowMs, notify: false);
    final entry = marketStock.where((e) => e.itemId == itemId).firstOrNull;
    if (entry == null) return false;
    if (caps < entry.cost) {
      traderFeedback = 'NEED ${entry.cost}C FOR ${entry.label}.';
      notifyListeners();
      return false;
    }
    if (getStashItemCount(itemId) >= GameConfig.maxStashQuantity) {
      traderFeedback =
          'STASH FULL (${GameConfig.maxStashQuantity} ${entry.label}S).';
      notifyListeners();
      return false;
    }
    caps -= entry.cost;
    traderFeedback = 'BOUGHT +1 ${entry.label} (-${entry.cost}C).';
    _addSupplyWithOverflow(itemId);
    return true;
  }

  /// Deterministic slot contents for the given hour bucket & slot index.
  /// Weapons are restricted inside the Vault.
  TraderShelfSlot _computeShelfSlot(int index) {
    final r = Random(traderHourBucket * 31 + index * 17 + 7);
    final roll = r.nextInt(100);
    final revealed =
        index < traderShelfRevealed.length && traderShelfRevealed[index];
    // Tightened mystery odds (60% dud refund, 18% Lockpick, 16% mid, 6% Stimpak)
    if (roll < 6) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 STIMPAK',
        itemId: 'c_medkit',
      );
    } else if (roll < 11) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 PSYCHO',
        itemId: 'c_psycho',
      );
    } else if (roll < 16) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 VODKA',
        itemId: 'c_vodka',
      );
    } else if (roll < 22) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 MASTER KEY',
        itemId: 'c_key',
      );
    } else if (roll < 40) {
      return TraderShelfSlot(
        index: index,
        revealed: revealed,
        label: '+1 LOCKPICK',
        itemId: 'c_lockpick',
      );
    }
    final refund = 2 + r.nextInt(7); // 2..8 Caps dud refund (< 10C base flip)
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

  /// Pays escalating cost (`10 → 20 → 30 → 40 → 50C`) to reveal a mystery card.
  /// If an item would exceed `25/25`, converts it to its `scrapValue` Caps
  /// (`< 10C`, preventing infinite profit) and clamps Caps at `99,999`.
  TraderShelfSlot? revealTraderShelfSlot(int index, {int? nowMs}) {
    ensureTraderHourCurrent(nowMs: nowMs, notify: false);
    if (index < 0 || index >= shelfSlotCount) return null;
    if (traderShelfRevealed[index]) return null;
    final cost = nextShelfRevealCost;
    if (caps < cost) return null;

    caps -= cost;
    traderShelfRevealed[index] = true;
    final slot = _computeShelfSlot(index);
    if (slot.itemId != null) {
      final overflow = _addSupplyWithOverflow(slot.itemId!);
      if (overflow > 0) {
        final eq = GameDatabase.findItemById(slot.itemId!);
        final refund = eq?.scrapValue ?? 3;
        final clamped = addCapsCapped(refund);
        traderFeedback = clamped
            ? 'STASH FULL FOR ${slot.label} → CAPS MAX (${GameConfig.maxCaps}).'
            : 'STASH FULL FOR ${slot.label} → +${refund}C.';
        notifyListeners();
      } else {
        traderFeedback = 'MYSTERY SLOT: ${slot.label} (-${cost}C).';
        notifyListeners();
      }
    } else {
      final clamped = addCapsCapped(slot.bonusCaps);
      traderFeedback = clamped
          ? 'MYSTERY SLOT: ${slot.label} (-${cost}C) • CAPS MAX (${GameConfig.maxCaps}).'
          : 'MYSTERY SLOT: ${slot.label} (-${cost}C). HOUSE SAYS HI.';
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
  /// `mysteryHpKit` is a rigged 25/25/25/25 scam crate:
  /// `2× Stimpak`, `1× Stimpak`, `1 Cap`, or `-10 HP` blast (clamped to `1 HP`).
  String? claimHourlyTraderReward({int? nowMs, String? starterId}) {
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
        final roll = _rng.nextInt(100);
        if (roll < 25) {
          final overflow = _addSupplyWithOverflow('c_medkit', qty: 2);
          if (overflow > 0) {
            final refund = overflow * bunkerStimpakCost;
            caps += refund;
            note = 'RIGGED CRATE: +${2 - overflow}× STIMPAK & +${refund}C!';
          } else {
            note = 'RIGGED CRATE: +2× STIMPAK! (HE ACTUALLY PAID!)';
          }
        } else if (roll < 50) {
          final overflow = _addSupplyWithOverflow('c_medkit');
          if (overflow > 0) {
            caps += bunkerStimpakCost;
            note = 'RIGGED CRATE: +${bunkerStimpakCost}C (HANDLING FEE).';
          } else {
            note = 'RIGGED CRATE: +1 STIMPAK ("HANDLING FEE").';
          }
        } else if (roll < 75) {
          caps += 1;
          note = 'RIGGED CRATE: 1 CAP. "WARRANTY VOID."';
        } else {
          final targetId = starterId ?? selectedStarterId;
          final s = statsFor(targetId);
          final maxHp = GameDatabase.starters
                  .where((st) => st.id == targetId)
                  .map((st) => st.maxHp)
                  .firstOrNull ??
              100;
          final cur = s.displayHp(maxHp);
          final nextHp = max(1, cur - 10);
          s.savedHp = nextHp >= maxHp ? null : nextHp;
          note =
              'RIGGED CRATE: BOOM! -10 HP ("PACKED BY AN INTERN").';
        }
    }
    lastDebrief = note;
    traderFeedback = note;
    notifyListeners();
    return note;
  }
}
