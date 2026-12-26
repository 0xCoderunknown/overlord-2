part of 'exploration_controller.dart';

extension ExplorationInventoryExtension on ExplorationController {
  // --------------------------------------------------------------------------
  // SCRAP, ROOM EVENTS, CONSUMABLES & INVENTORY
  // --------------------------------------------------------------------------
  void searchScrapPile() {
    if (player.isDead || isDefeatScreenVisible) return;
    if (!currentRoom.hasUnsearchedScrap) return;
    final scrap = currentRoom.scrapPile!;
    scrap.isSearched = true;

    final isTrapped = currentRoom.hasUnresolvedEvent &&
        currentRoom.eventType == RoomEventType.tripwire;
    if (isTrapped) {
      final dmg = _applyTripwireDamage();
      final item = scrap.containedItem;
      if (item != null) {
        _collectLootItem(
          item,
          fallbackLog:
              '"[TRAP] Booby-trapped! -$dmg HP, but grabbed ${item.name}!"',
          fallbackBanner: 'TRAP -$dmg HP • +${item.name.toUpperCase()}',
        );
      } else {
        _setTransientEventLog(
          '"[TRAP] Booby-trapped junk! Lost $dmg HP for nothing."',
        );
        _showTransientScrapBanner('TRAP -$dmg HP • EMPTY');
      }
      if (player.isDead) {
        _playHeroDeathSequence(roomEpoch: _roomEpoch);
      }
      _resetIdleTimer();
      _notify();
      return;
    }

    if (scrap.containedItem != null) {
      _collectLootItem(scrap.containedItem!);
    } else {
      _setTransientEventLog(
        BanterEngine.emptyScrapQuip(currentFloorIndex * 5 + currentRoomIndex),
      );
      _showTransientScrapBanner('EMPTY JUNK');
    }
    _resetIdleTimer();
    _notify();
  }

  void _showTransientScrapBanner(String text) {
    final roomEpoch = _roomEpoch;
    scrapBannerText = text;
    _wait(const Duration(milliseconds: 1500), roomEpoch: roomEpoch).then((ok) {
      if (ok && scrapBannerText == text) {
        scrapBannerText = null;
        _notify();
      }
    });
  }

  void _triggerHeroShake() {
    final roomEpoch = _roomEpoch;
    isShakingHero = true;
    _wait(const Duration(milliseconds: 400), roomEpoch: roomEpoch).then((ok) {
      if (ok) {
        isShakingHero = false;
        _notify();
      }
    });
  }

  bool get canUseStealthboy =>
      player.stealthboys > 0 &&
      activeCombat != null &&
      activeCombat!.status == CombatStatus.inProgress &&
      !activeCombat!.enemy.isBoss;

  void useStealthboy() {
    if (player.isDead || isDefeatScreenVisible) return;
    if (!canUseStealthboy) return;
    final enemyName = activeCombat!.enemy.name;
    player.stealthboys--;
    _combatEpoch++;
    isAutoCombatActive = false;
    isEnemyAggroed = false;
    isShakingEnemy = false;
    isShakingHero = false;
    isAttackingHero = false;
    isAttackingEnemy = false;
    activeCombat = null;
    currentRoom.isBypassed = true;
    currentRoom.state = RoomState.cleared;
    _revealAdjacentRooms(currentFloorIndex, currentRoomIndex);
    lastEventLog = '"Stealthboy engaged! Slipped right past the $enemyName."';
    _notify();
  }

  void useMedkit() {
    if (player.isDead || isDefeatScreenVisible) return;
    if (!player.canEmergencyHeal) return;
    final healAmt = player.medkitHealAmount;
    player.medkits--;
    player.heal(healAmt);
    heroDamagePopup = '+$healAmt';
    lastEventLog = '"Stings like rad-burns, but I\'m still breathing."';
    _notify();
  }

  void activatePsycho() {
    if (player.psychoActive) return;
    if (player.psychos <= 0) return;
    player.psychos--;
    _applyPsychoDose();
    _notify();
  }

  void activateVodka() {
    if (player.vodkaActive) return;
    if (player.vodkas <= 0) return;
    player.vodkas--;
    _applyVodkaDose();
    _notify();
  }

  void _applyPsychoDose() {
    player.psychoRoomsLeft = 3;
    final addictedNow =
        !player.psychoAddicted && generator.rng.nextInt(100) < 20;
    if (addictedNow) {
      player.psychoAddicted = true;
      lastEventLog =
          '"Injected Psycho (+30% DMG, 3 rooms)—ugh, hands shaking! ADDICTED (-10% DMG)."';
    } else {
      lastEventLog = '"Injected Combat Psycho (+30% DMG for 3 rooms)!"';
    }
  }

  void _applyVodkaDose() {
    player.vodkaRoomsLeft = 3;
    final addictedNow =
        !player.vodkaAddicted && generator.rng.nextInt(100) < 20;
    if (addictedNow) {
      player.vodkaAddicted = true;
      lastEventLog =
          '"Downed Vodka (+30% Immunity, 3 rooms)—craving another! ADDICTED."';
    } else {
      lastEventLog = '"Downed Vodka (+30% Immunity for 3 rooms)!"';
    }
  }

  int _applyTripwireDamage({bool resolveCurrentEvent = true}) {
    if (resolveCurrentEvent) {
      currentRoom.isEventResolved = true;
    }
    final raw = 4 + generator.rng.nextInt(4); // 4-7 dmg
    final dr = player.rollArmorReduction(generator.rng);
    final dmg = (raw - dr).clamp(1, 99);
    player.currentHp = (player.currentHp - dmg).clamp(0, player.maxHp);
    heroDamagePopup = '-$dmg';
    _triggerHeroShake();
    return dmg;
  }

  void resolveRoomEvent({bool useKey = false, bool useLockpick = false}) {
    if (player.isDead || isDefeatScreenVisible) return;
    if (!currentRoom.hasUnresolvedEvent) return;
    final floorDepth = (currentFloorIndex - building.groundFloorIndex).abs();
    final type = currentRoom.eventType;
    currentRoom.isEventResolved = true;

    if (type == RoomEventType.extractionBeacon) {
      player.gold += 40;
      lastEventLog = '"Flare popped! Extraction chopper inbound—+40 Gold bounty!"';
      _showTransientScrapBanner('EXTRACT UNLOCKED');
      _notify();
      return;
    }

    if (type == RoomEventType.rescueTarget) {
      final ambushChance = isTraderMission ? 35 : 20;
      if (generator.rng.nextInt(100) < ambushChance) {
        final t2 = GameDatabase.getTier2Enemies();
        final template = t2[generator.rng.nextInt(t2.length)];
        final maxTier = building.maxLootTier;
        final scale = (maxTier != null && maxTier <= 1)
            ? 0.75
            : (maxTier != null && maxTier >= 4
                ? 1.20
                : (maxTier != null && maxTier >= 3 ? 1.10 : 1.0));
        final ambusher = Enemy(
          name: template.name,
          kind: template.kind,
          maxHp: (template.maxHp * scale).round().clamp(1, 999),
          minDamage: (template.minDamage * scale).round().clamp(1, 999),
          maxDamage: (template.maxDamage * scale).round().clamp(1, 999),
          bountyGold: template.bountyGold + 25,
          description: template.description,
        );
        currentRoom.enemy = ambusher;
        activeCombat = CombatEngine(
          player: player,
          enemy: ambusher,
          random: generator.rng,
        );
        isEnemyAggroed = true;
        lastEventLog = isTraderMission
            ? '"Surprise! The Trader sends his regards!"'
            : '"Thanks for untying me. Cool gun—mine now!"';
        _showTransientScrapBanner('AMBUSH!');
        startAutoCombat();
        _notify();
        return;
      }
      player.gold += 50;
      lastEventLog = '"Survivor secured! They\'re clear—+50 Gold rescue bonus!"';
      _showTransientScrapBanner('RESCUED! +50G');
      _notify();
      return;
    }

    if (type == RoomEventType.scavengeCache) {
      final item = generator.rollSafeLoot(
        floorDepth + 1,
        unlockedIds: building.unlockedIds,
        isHaunted: building.isHaunted,
        maxLootTier: building.maxLootTier,
      );
      final equipped = _collectLootItem(
        item,
        fallbackLog:
            '"Cracked the main cache! Packed ${item.name}, +1 Medkit & +25 Gold!"',
        fallbackBanner: '+ ${item.name.toUpperCase()}',
      );
      player.medkits++;
      player.gold += 25;
      if (equipped) {
        _setTransientEventLog(
          '"Cracked the cache! Equipped ${item.name}, +1 Medkit & +25 Gold!"',
        );
      }
      _notify();
      return;
    }

    if (type == RoomEventType.medCabinet) {
      player.medkits++;
      final bonus = generator.rollMedCabinetBonus();
      player.backpack.add(bonus);
      lastEventLog = '"Found a Stimpak and ${bonus.name} inside the cabinet!"';
      _showTransientScrapBanner('+1 STIM / ${bonus.name.toUpperCase()}');
      _notify();
      return;
    }

    if (type == RoomEventType.lockedSafe) {
      if (useKey) {
        if (player.keys <= 0) {
          currentRoom.isEventResolved = false;
          lastEventLog = '"No Master Keys left in your Tool Belt."';
          _notify();
          return;
        }
        player.keys--;
        final item = generator.rollSafeLoot(
          floorDepth,
          unlockedIds: building.unlockedIds,
          isHaunted: building.isHaunted,
          maxLootTier: building.maxLootTier,
        );
        final equipped = _collectLootItem(
          item,
          fallbackLog:
              '"Master Key worked! Packed ${item.name} and +15 Gold into my bag."',
          fallbackBanner: '+ ${item.name.toUpperCase()}',
        );
        player.gold += 15;
        if (equipped) {
          _setTransientEventLog(
            '"Master Key worked! Equipped ${item.name} and +15 Gold."',
          );
        }
      } else if (useLockpick) {
        if (player.lockpicks <= 0) {
          currentRoom.isEventResolved = false;
          lastEventLog = '"No Lockpicks left in your Tool Belt."';
          _notify();
          return;
        }
        player.lockpicks--;
        final success = generator.rng.nextInt(100) < 60;
        if (success) {
          final item = generator.rollSafeLoot(
            floorDepth,
            unlockedIds: building.unlockedIds,
            isHaunted: building.isHaunted,
            maxLootTier: building.maxLootTier,
          );
          final equipped = _collectLootItem(
            item,
            fallbackLog: '"Picked clean! Packed ${item.name} and +12 Gold."',
            fallbackBanner: '+ ${item.name.toUpperCase()}',
          );
          player.gold += 12;
          if (equipped) {
            _setTransientEventLog(
              '"Picked clean! Equipped ${item.name} and +12 Gold."',
            );
          }
        } else {
          // Pick snapped — safe remains locked so the player can retry or pry.
          currentRoom.isEventResolved = false;
          lastEventLog =
              '"Lockpick snapped! Safe is still sealed (${player.lockpicks} picks left)."';
          _showTransientScrapBanner('PICK SNAPPED');
        }
      } else {
        final roll = generator.rng.nextInt(100);
        if (roll < 35) {
          final item = generator.rollSafeLoot(
            floorDepth,
            unlockedIds: building.unlockedIds,
            isHaunted: building.isHaunted,
            maxLootTier: building.maxLootTier,
          );
          final equipped = _collectLootItem(
            item,
            fallbackLog: '"Pried it open! Packed ${item.name} and +8 Gold."',
            fallbackBanner: '+ ${item.name.toUpperCase()}',
          );
          player.gold += 8;
          if (equipped) {
            _setTransientEventLog(
              '"Pried it open! Equipped ${item.name} and +8 Gold."',
            );
          }
        } else if (roll < 70) {
          final dmg = _applyTripwireDamage();
          lastEventLog =
              '"Safe trap snapped back! -$dmg HP and latch jammed shut."';
          if (player.isDead) {
            _playHeroDeathSequence(roomEpoch: _roomEpoch);
          }
        } else {
          lastEventLog =
              '"Pried too hard! Acid vial shattered—contents spoiled."';
          _showTransientScrapBanner('LOOT SPOILED');
        }
      }
      _notify();
    }
  }

  void equipFromBackpack(int index) {
    if (player.isDead || isDefeatScreenVisible) return;
    if (index < 0 || index >= player.backpack.length) return;
    final candidate = player.backpack[index];
    if (candidate.isConsumable &&
        (candidate.consumableEffect == ConsumableEffect.material ||
            candidate.consumableEffect == ConsumableEffect.buffout ||
            candidate.consumableEffect == null)) {
      lastEventLog =
          '"${candidate.name} is for the Bunker—keep it packed until extraction."';
      _notify();
      return;
    }

    final item = player.backpack.removeAt(index);

    if (item.isWeapon) {
      final old = player.equippedWeapon;
      player.equippedWeapon = item;
      player.backpack.add(old);
      lastEventLog = '"Swapped to ${item.name}."';
    } else if (item.isArmor) {
      final old = player.equippedArmor;
      player.equippedArmor = item;
      player.backpack.add(old);
      lastEventLog = '"Equipped ${item.name}."';
    } else if (item.isConsumable) {
      switch (item.consumableEffect) {
        case ConsumableEffect.heal:
          if (player.currentHp >= player.maxHp) {
            player.backpack.insert(index, item);
            lastEventLog = '"Already at full HP — save the Stimpak."';
            _notify();
            return;
          }
          final healAmt = player.medkitHealAmount;
          final before = player.currentHp;
          player.heal(healAmt);
          final actual = player.currentHp - before;
          heroDamagePopup = '+$actual';
          lastEventLog = actual < healAmt
              ? '"Used Stimpak (+$actual HP — wasted ${healAmt - actual} HP)."'
              : '"Used Stimpak (+$actual HP)."';
          break;
        case ConsumableEffect.psycho:
          if (player.psychoActive) {
            player.backpack.insert(index, item);
            lastEventLog = '"Combat Psycho is already coursing through my veins."';
            _notify();
            return;
          }
          _applyPsychoDose();
          break;
        case ConsumableEffect.vodka:
          if (player.vodkaActive) {
            player.backpack.insert(index, item);
            lastEventLog = '"Vodka buzz is already active."';
            _notify();
            return;
          }
          _applyVodkaDose();
          break;
        case ConsumableEffect.stealth:
          player.stealthboys++;
          lastEventLog = '"Pocketed Stealthboy Cloak."';
          break;
        case ConsumableEffect.key:
          player.keys++;
          player.pocketedKeys++;
          lastEventLog = '"Pocketed Master Key."';
          break;
        case ConsumableEffect.lockpick:
          player.lockpicks++;
          player.pocketedLockpicks++;
          lastEventLog = '"Pocketed Makeshift Lockpick."';
          break;
        case ConsumableEffect.recon:
          _consumeReconVial();
          break;
        case ConsumableEffect.food:
          if (activeCombat?.status == CombatStatus.inProgress) {
            player.backpack.insert(index, item);
            lastEventLog = '"Not while something\'s swinging at me!"';
            _notify();
            return;
          }
          _consumeFood(item);
          break;
        default:
          break;
      }
    }
    _notify();
  }

  /// Returns the next adjacent unexplored/locked room that a Recon Vial can peek.
  Room? nextReconTarget() {
    final floor = building.floors[currentFloorIndex];
    final candidates = <int>[currentRoomIndex + 1, currentRoomIndex - 1];
    for (final idx in candidates) {
      if (idx < 0 || idx >= floor.rooms.length) continue;
      final rm = floor.rooms[idx];
      if (rm.isElevator || rm.isReconPreviewed) continue;
      if (rm.state == RoomState.unrevealed || rm.state == RoomState.outline) {
        return rm;
      }
    }
    return null;
  }

  void _consumeReconVial() {
    sessionReconUsed++;
    final target = nextReconTarget();
    if (target == null) {
      lastEventLog =
          '"You stare intensely at an empty wall. Very enlightening. (Wasted)"';
      return;
    }
    target.isReconPreviewed = true;
    final tag = target.isLocked ? ' (behind lock)' : '';
    final summary = _reconSummaryFor(target);
    lastEventLog = '"Eyes burn... next room$tag: $summary."';
  }

  String _reconSummaryFor(Room rm) {
    if (rm.type == RoomType.bossChamber ||
        (rm.enemy != null && rm.enemy!.isBoss && !rm.enemy!.isDead)) {
      return 'APEX THREAT';
    }
    if (rm.hasUnresolvedEnemy) return 'HOSTILE';
    if (rm.eventType == RoomEventType.lockedSafe && !rm.isEventResolved) {
      return 'LOCKED SAFE';
    }
    if (rm.eventType == RoomEventType.medCabinet && !rm.isEventResolved) {
      return 'MED CABINET';
    }
    if (rm.eventType == RoomEventType.fieldTrader && !rm.isEventResolved) {
      return 'TRADER';
    }
    if (rm.hasUnresolvedEvent) return 'OBJECTIVE / EVENT';
    if (rm.hasUnsearchedScrap) return 'SCRAP / LOOT';
    return 'EMPTY';
  }

  void _consumeFood(EquipmentItem food) {
    final immune = player.vodkaActive || player.trait == ScoutTrait.automaton;
    final poisonRisk = immune ? 0 : food.maxStat;
    if (poisonRisk > 0 && generator.rng.nextInt(100) < poisonRisk) {
      final dmg = 4 + generator.rng.nextInt(4);
      player.currentHp = (player.currentHp - dmg).clamp(1, player.maxHp);
      player.caughtSickness = true;
      heroDamagePopup = '-$dmg';
      lastEventLog = '"Ugh... ${food.name} was a terrible idea. (-$dmg HP)"';
      _triggerHeroShake();
    } else {
      final healAmt = food.minStat;
      player.heal(healAmt);
      heroDamagePopup = '+$healAmt';
      final immunityTag =
          (food.maxStat > 0 && player.trait == ScoutTrait.automaton)
              ? ' (ROBOT IMMUNE)'
              : '';
      lastEventLog =
          '"Downed ${food.name}. Feels good enough. (+$healAmt HP)$immunityTag"';
    }
  }

  void autoEquipBest() {
    bool changed = false;
    for (int i = player.backpack.length - 1; i >= 0; i--) {
      final item = player.backpack[i];
      if (item.isWeapon && _isBetterGear(item, player.equippedWeapon)) {
        final old = player.equippedWeapon;
        player.equippedWeapon = item;
        player.backpack[i] = old;
        changed = true;
      } else if (item.isArmor && _isBetterGear(item, player.equippedArmor)) {
        final old = player.equippedArmor;
        player.equippedArmor = item;
        player.backpack[i] = old;
        changed = true;
      }
    }
    if (changed) {
      lastEventLog = '"Equipped best gear from my pack."';
      _notify();
    }
  }

  bool _collectLootItem(
    EquipmentItem item, {
    String? fallbackLog,
    String? fallbackBanner,
  }) {
    if (item.isWeapon && _isBetterGear(item, player.equippedWeapon)) {
      player.backpack.add(player.equippedWeapon);
      player.equippedWeapon = item;
      _setTransientEventLog('"Found & equipped ${item.name}!"');
      _showTransientScrapBanner('+ EQUIPPED ${item.name.toUpperCase()}');
      return true;
    }
    if (item.isArmor && _isBetterGear(item, player.equippedArmor)) {
      player.backpack.add(player.equippedArmor);
      player.equippedArmor = item;
      _setTransientEventLog('"Found & equipped ${item.name}!"');
      _showTransientScrapBanner('+ EQUIPPED ${item.name.toUpperCase()}');
      return true;
    }
    player.backpack.add(item);
    _setTransientEventLog(
      fallbackLog ?? '"Found ${item.name}! Stuffed it into my backpack."',
    );
    _showTransientScrapBanner(
      fallbackBanner ?? '+ ${item.name.toUpperCase()}',
    );
    return false;
  }

  bool _isBetterGear(EquipmentItem candidate, EquipmentItem current) {
    final newAvg = (candidate.minStat + candidate.maxStat) / 2.0;
    final curAvg = (current.minStat + current.maxStat) / 2.0;
    return newAvg > curAvg ||
        (newAvg == curAvg && candidate.maxStat > current.maxStat);
  }
}
