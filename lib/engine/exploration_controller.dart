import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/banter_database.dart';

import '../domain/models.dart';
import 'banter_engine.dart';
import 'building_generator.dart';
import 'combat_engine.dart';

class ExplorationController extends ChangeNotifier {
  final Building building;
  final ScoutCharacter player;
  final BuildingGenerator generator;

  int currentFloorIndex;
  int currentRoomIndex;

  CombatEngine? activeCombat;
  BanterExchange? activeBanter;
  bool isHeroReplyingToBanter = false;
  String? lastEventLog;

  // Auto-Battler & Combat Animation State
  bool isAutoCombatActive = false;
  bool isShakingHero = false;
  bool isShakingEnemy = false;
  String? heroDamagePopup;
  String? enemyDamagePopup;
  bool _isProcessingRound = false;
  bool _disposed = false;
  Timer? _eventLogClearTimer;
  Timer? _idleBanterTimer;
  Timer? _walkTimer;

  // Visual Orientation & Aggro Standoff State
  bool isScoutOnLeft = true;
  bool isScoutFacingRight = true;
  bool isScoutWalking = false;
  bool isRidingElevator = false;
  int walkDurationMs = 850;
  bool isEnemyAggroed = false;
  String? scrapBannerText;

  // Death State Transitions & Run Kill Counters
  bool isEnemyLyingOnGround = false;
  bool isHeroLyingOnGround = false;
  bool isDefeatScreenVisible = false;
  bool isBossIntroActive = false;
  int sessionKills = 0;
  int sessionRatsKilled = 0;
  int sessionBossesKilled = 0;

  ExplorationController({
    required this.building,
    required this.player,
    BuildingGenerator? buildingGenerator,
    int? currentFloorIndex,
    this.currentRoomIndex = 0,
  }) : currentFloorIndex = currentFloorIndex ?? building.groundFloorIndex,
       generator = buildingGenerator ?? BuildingGenerator() {
    _initStartingRoom();
    _resetIdleTimer();
  }

  Room get currentRoom =>
      building.floors[currentFloorIndex].rooms[currentRoomIndex];

  bool get isBossDefeated {
    for (final floor in building.floors) {
      for (final room in floor.rooms) {
        if (room.type == RoomType.bossChamber &&
            room.enemy != null &&
            room.enemy!.isDead) {
          return true;
        }
      }
    }
    return false;
  }

  bool get isObjectiveComplete {
    if (building.objectiveType == MissionObjectiveType.boss) {
      return isBossDefeated;
    }
    for (final floor in building.floors) {
      for (final room in floor.rooms) {
        if (room.eventType == RoomEventType.extractionBeacon ||
            room.eventType == RoomEventType.rescueTarget ||
            room.eventType == RoomEventType.scavengeCache) {
          if (room.isEventResolved) return true;
        }
      }
    }
    return false;
  }

  bool get canExtract {
    if (player.isDead) return false;
    if (activeCombat?.status == CombatStatus.inProgress) return false;
    if (isObjectiveComplete) return true;
    return currentRoom.type == RoomType.entrance &&
        (player.gold > 0 || player.backpack.isNotEmpty);
  }

  void _initStartingRoom() {
    currentRoom.state = RoomState.active;
    _revealAdjacentRooms(currentFloorIndex, currentRoomIndex);
  }

  bool canMoveTo(int targetFloor, int targetRoom) {
    if (activeCombat != null &&
        activeCombat!.status == CombatStatus.inProgress) {
      return false;
    }

    final target = building.getRoom(targetFloor, targetRoom);
    if (target == null || target.state == RoomState.unrevealed) return false;
    if (targetFloor == currentFloorIndex && targetRoom == currentRoomIndex) {
      return false;
    }

    // Horizontal adjacent
    if (targetFloor == currentFloorIndex) {
      return (targetRoom - currentRoomIndex).abs() == 1;
    }

    // Vertical elevator transit
    if (currentRoom.isElevator && target.isElevator) {
      return (targetFloor - currentFloorIndex).abs() == 1;
    }

    return false;
  }

  bool moveTo(int targetFloor, int targetRoom) {
    if (!canMoveTo(targetFloor, targetRoom)) return false;

    final prevFloor = currentFloorIndex;
    final prevX = _scoutXFor(currentFloorIndex, currentRoomIndex, isScoutOnLeft);
    currentRoom.state = RoomState.cleared;

    // Orientation: moving right => enter from left; moving left => enter from right
    if (targetFloor == currentFloorIndex) {
      if (targetRoom > currentRoomIndex) {
        isScoutOnLeft = true;
        isScoutFacingRight = true;
      } else if (targetRoom < currentRoomIndex) {
        isScoutOnLeft = false;
        isScoutFacingRight = false;
      }
    }

    currentFloorIndex = targetFloor;
    currentRoomIndex = targetRoom;
    currentRoom.state = RoomState.active;

    _walkTimer?.cancel();
    if (targetFloor == prevFloor) {
      final nextX = _scoutXFor(targetFloor, targetRoom, isScoutOnLeft);
      final distancePx = (nextX - prevX).abs();
      // Constant walking speed (~250 px/s) regardless of short vs long distance
      walkDurationMs = (distancePx / 0.25).round().clamp(300, 1600);
      isScoutWalking = true;
      isRidingElevator = false;
      _walkTimer = Timer(Duration(milliseconds: walkDurationMs), () {
        if (!_disposed) {
          isScoutWalking = false;
          notifyListeners();
        }
      });
    } else {
      // Vertical elevator ride at ~220 px/s (900ms per 198px floor)
      isScoutWalking = false;
      isRidingElevator = true;
      walkDurationMs = 900;
      _walkTimer = Timer(Duration(milliseconds: walkDurationMs), () {
        if (!_disposed) {
          isRidingElevator = false;
          notifyListeners();
        }
      });
    }

    _revealAdjacentRooms(currentFloorIndex, currentRoomIndex);

    isEnemyAggroed = false;
    isEnemyLyingOnGround = false;
    heroDamagePopup = null;
    enemyDamagePopup = null;
    scrapBannerText = null;

    if (currentRoom.hasUnresolvedEnemy) {
      activeCombat = CombatEngine(player: player, enemy: currentRoom.enemy!);
      final enemy = currentRoom.enemy!;
      activeBanter = null;
      isHeroReplyingToBanter = false;
      lastEventLog = null;
      if (enemy.isBoss) {
        isBossIntroActive = true;
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (!_disposed) {
            isBossIntroActive = false;
            notifyListeners();
          }
        });
      }
      startAutoCombat();
    } else {
      activeCombat = null;
      activeBanter = null;
      isHeroReplyingToBanter = false;
      isAutoCombatActive = false;
      isBossIntroActive = false;
      if (currentRoom.hasUnresolvedEvent &&
          currentRoom.eventType == RoomEventType.tripwire) {
        _triggerTripwire();
      } else if (currentRoom.hasUnresolvedEvent) {
        lastEventLog = switch (currentRoom.eventType) {
          RoomEventType.lockedSafe =>
            '"Spotted a sealed floor safe. Got a key or a crowbar?"',
          RoomEventType.extractionBeacon =>
            currentRoom.ambientLore ?? '"Extraction beacon ahead! Ready to pop the flare."',
          RoomEventType.rescueTarget =>
            currentRoom.ambientLore ?? '"A Vault survivor! Let\'s get them untied."',
          RoomEventType.scavengeCache =>
            currentRoom.ambientLore ?? '"Main supply cache located. Time to haul it out."',
          _ => '"An intact medical cabinet. Might still hold supplies."',
        };
      } else if (currentRoom.hasUnsearchedScrap) {
        lastEventLog = '"Someone left a pile of scrap here. Might be worth a look."';
      } else if (currentRoom.isElevator) {
        lastEventLog = '"Rusted cables, flickering bulb... hope this lift holds."';
      } else if (currentRoom.ambientLore != null) {
        lastEventLog = currentRoom.ambientLore;
      } else {
        lastEventLog = '"Quiet in here. Too quiet..."';
      }
    }

    notifyListeners();
    return true;
  }

  double _scoutXFor(int floorIdx, int roomIdx, bool onLeft) {
    final rooms = building.floors[floorIdx].rooms;
    double x = 52.0;
    for (int i = 0; i < roomIdx; i++) {
      x += rooms[i].isElevator ? 108.0 : 368.0;
    }
    if (rooms[roomIdx].isElevator) return x + 28.0;
    return x + (onLeft ? 18.0 : 298.0);
  }

  Future<void> _playBanterCallAndResponse(BanterExchange exchange) async {
    activeBanter = exchange;
    isHeroReplyingToBanter = false;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 2000));
    if (_disposed || activeBanter != exchange) return;
    isHeroReplyingToBanter = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1400));
  }

  void _revealAdjacentRooms(int floorIdx, int roomIdx) {
    void reveal(Room? r) {
      if (r != null && r.state == RoomState.unrevealed) {
        r.state = RoomState.outline;
      }
    }

    final floor = building.floors[floorIdx];
    if (roomIdx > 0) reveal(floor.rooms[roomIdx - 1]);
    if (roomIdx < floor.rooms.length - 1) reveal(floor.rooms[roomIdx + 1]);
    if (floor.rooms[roomIdx].isElevator) {
      if (floorIdx + 1 < building.floors.length) {
        reveal(building.floors[floorIdx + 1].rooms[roomIdx]);
      }
      if (floorIdx - 1 >= 0) {
        reveal(building.floors[floorIdx - 1].rooms[roomIdx]);
      }
    }
  }

  // --------------------------------------------------------------------------
  // AUTO-BATTLER ENGINE & CADENCE WITH DEATH ANIMATIONS
  // --------------------------------------------------------------------------
  void startAutoCombat() {
    if (activeCombat == null ||
        activeCombat!.status != CombatStatus.inProgress) {
      return;
    }
    if (isAutoCombatActive) return;
    isAutoCombatActive = true;
    _runAutoCombatLoop();
    notifyListeners();
  }

  void pauseAutoCombat() {
    isAutoCombatActive = false;
    notifyListeners();
  }

  void toggleAutoCombat() {
    if (isAutoCombatActive) {
      pauseAutoCombat();
    } else {
      startAutoCombat();
    }
  }

  Future<void> _runAutoCombatLoop() async {
    // Wait for cross-room walk-in before enemy aggros
    if (isScoutWalking) {
      await Future.delayed(Duration(milliseconds: walkDurationMs));
      if (_disposed ||
          activeCombat == null ||
          activeCombat!.status != CombatStatus.inProgress) {
        return;
      }
    }

    isEnemyAggroed = true;
    notifyListeners();

    // Wait for boss intro banner (1250ms) or brief room breathing space (450ms) before enemy speaks
    final entryDelay = activeCombat!.enemy.isBoss ? 1250 : 450;
    await Future.delayed(Duration(milliseconds: entryDelay));
    if (_disposed ||
        activeCombat == null ||
        activeCombat!.status != CombatStatus.inProgress) {
      return;
    }

    await _playBanterCallAndResponse(
      BanterEngine.buildExchange(
        enemy: activeCombat!.enemy,
        round: 1,
        isLowHp: player.currentHp <= (player.maxHp * 0.25).ceil(),
        seed: currentFloorIndex * 7 + currentRoomIndex,
      ),
    );
    if (_disposed ||
        activeCombat == null ||
        activeCombat!.status != CombatStatus.inProgress) {
      return;
    }

    while (!_disposed &&
        isAutoCombatActive &&
        activeCombat != null &&
        activeCombat!.status == CombatStatus.inProgress) {
      if (_isProcessingRound) return;
      _isProcessingRound = true;

      final nextRound = activeCombat!.roundCount + 1;
      if (nextRound >= 2) {
        await _playBanterCallAndResponse(
          BanterEngine.buildExchange(
            enemy: activeCombat!.enemy,
            round: nextRound,
            isLowHp: player.currentHp <= (player.maxHp * 0.25).ceil(),
            seed: currentFloorIndex * 7 + currentRoomIndex,
          ),
        );
        if (_disposed ||
            activeCombat == null ||
            activeCombat!.status != CombatStatus.inProgress) {
          _isProcessingRound = false;
          return;
        }
      } else {
        // Phase 1: Player's Turn anticipation
        await Future.delayed(const Duration(milliseconds: 1000));
        if (_disposed ||
            activeCombat == null ||
            activeCombat!.status != CombatStatus.inProgress) {
          _isProcessingRound = false;
          return;
        }
      }

      final pDmg = activeCombat!.executePlayerStrike();

      // Check if enemy reached 0 HP: 0.5s standing -> 1.0s lying on ground -> scrap
      if (activeCombat!.enemy.isDead) {
        _isProcessingRound = false;
        isAutoCombatActive = false;
        isShakingEnemy = true;
        enemyDamagePopup = '-$pDmg';
        notifyListeners();

        // 1. Stand at 0 HP for 0.5s
        await Future.delayed(const Duration(milliseconds: 500));
        if (_disposed) return;
        isShakingEnemy = false;

        // 2. Clear banter & let the room breathe during 1.0s 90-degree knockdown
        activeBanter = null;
        isHeroReplyingToBanter = false;
        lastEventLog = null;
        isEnemyLyingOnGround = true;
        notifyListeners();

        await Future.delayed(const Duration(milliseconds: 1000));
        if (_disposed) return;
        isEnemyLyingOnGround = false;

        // 3. Transform to scrap, then pause briefly before Vance speaks
        await _handleCombatVictory(pDmg);
        return;
      }

      isShakingEnemy = true;
      enemyDamagePopup = '-$pDmg';
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 400));
      if (_disposed) return;
      isShakingEnemy = false;
      notifyListeners();

      // 3-second tactical gap before Enemy's turn
      _isProcessingRound = false;
      await Future.delayed(const Duration(seconds: 3));
      if (_disposed ||
          activeCombat == null ||
          activeCombat!.status != CombatStatus.inProgress) {
        return;
      }
      _isProcessingRound = true;

      // Phase 2: Enemy's Turn anticipation
      await Future.delayed(const Duration(milliseconds: 1000));
      if (_disposed ||
          activeCombat == null ||
          activeCombat!.status != CombatStatus.inProgress) {
        _isProcessingRound = false;
        return;
      }

      final result = activeCombat!.executeEnemyStrike(pDmg);
      isShakingHero = true;
      heroDamagePopup = result.enemyDamageDealt > 0
          ? '-${result.enemyDamageDealt}'
          : 'BLOCKED';
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 400));
      if (_disposed) return;
      isShakingHero = false;
      notifyListeners();

      // Check if hero reached 0 HP: 0.5s standing -> 1.0s lying on ground -> defeat
      if (result.status == CombatStatus.defeat) {
        _isProcessingRound = false;
        isAutoCombatActive = false;
        notifyListeners();

        // 1. Stand at 0 HP for 0.5s
        await Future.delayed(const Duration(milliseconds: 500));
        if (_disposed) return;

        // 2. Lie on ground for 1.0s (rotated 90 degrees)
        isHeroLyingOnGround = true;
        notifyListeners();

        await Future.delayed(const Duration(milliseconds: 1000));
        if (_disposed) return;

        // 3. Show defeat overlay
        isDefeatScreenVisible = true;
        notifyListeners();
        return;
      }

      // 3-second tactical gap before Player's next turn
      _isProcessingRound = false;
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  Future<void> _handleCombatVictory(int pDmg) async {
    final targetRoom = currentRoom;
    isAutoCombatActive = false;
    isEnemyAggroed = false;
    isShakingEnemy = false;
    activeBanter = null;
    isHeroReplyingToBanter = false;

    final slain = targetRoom.enemy;
    if (slain != null) {
      sessionKills++;
      if (slain.name.toLowerCase().contains('rat')) sessionRatsKilled++;
      if (slain.isBoss) sessionBossesKilled++;
    }

    targetRoom.scrapPile = generator.generateScrapPile(currentFloorIndex);
    targetRoom.state = RoomState.cleared;
    _revealAdjacentRooms(currentFloorIndex, currentRoomIndex);
    _resetIdleTimer();
    notifyListeners();
  }

  void executeCombatRound() {
    if (activeCombat == null) return;
    final result = activeCombat!.executeRound();
    lastEventLog = result.narrative;
    if (result.status == CombatStatus.victory) {
      _handleCombatVictory(result.playerDamageDealt);
    }
    notifyListeners();
  }

  void searchScrapPile() {
    if (!currentRoom.hasUnsearchedScrap) return;
    final scrap = currentRoom.scrapPile!;
    scrap.isSearched = true;
    if (scrap.containedItem != null) {
      final item = scrap.containedItem!;
      player.backpack.add(item);
      _setTransientEventLog('"Found ${item.name}! Stuffed it into my backpack."');
      _showTransientScrapBanner('+ ${item.name.toUpperCase()}');
    } else {
      _setTransientEventLog(
        BanterEngine.emptyScrapQuip(currentFloorIndex * 5 + currentRoomIndex),
      );
      _showTransientScrapBanner('EMPTY JUNK');
    }
    _resetIdleTimer();
    notifyListeners();
  }

  void _showTransientScrapBanner(String text) {
    scrapBannerText = text;
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!_disposed && scrapBannerText == text) {
        scrapBannerText = null;
        notifyListeners();
      }
    });
  }

  bool get canUseStealthboy =>
      player.stealthboys > 0 &&
      activeCombat != null &&
      activeCombat!.status == CombatStatus.inProgress &&
      !activeCombat!.enemy.isBoss;

  void useStealthboy() {
    if (!canUseStealthboy) return;
    final enemyName = activeCombat!.enemy.name;
    player.stealthboys--;
    isAutoCombatActive = false;
    isEnemyAggroed = false;
    isShakingEnemy = false;
    activeCombat = null;
    currentRoom.isBypassed = true;
    currentRoom.state = RoomState.cleared;
    _revealAdjacentRooms(currentFloorIndex, currentRoomIndex);
    lastEventLog = '"Stealthboy engaged! Slipped right past the $enemyName."';
    notifyListeners();
  }

  void useMedkit() {
    if (!player.canEmergencyHeal) return;
    player.medkits--;
    player.heal(50);
    heroDamagePopup = '+50';
    lastEventLog = '"Stings like rad-burns, but I\'m still breathing."';
    notifyListeners();
  }

  void activatePsycho() {
    if (player.psychoActive) return;
    player.psychoActive = true;
    lastEventLog = 'Injected Combat Psycho (+6 DMG).';
    notifyListeners();
  }

  void _triggerTripwire() {
    currentRoom.isEventResolved = true;
    final raw = 4 + generator.rng.nextInt(4); // 4-7 dmg
    final dr = player.rollArmorReduction(generator.rng);
    final dmg = (raw - dr).clamp(1, 99);
    player.currentHp = (player.currentHp - dmg).clamp(0, player.maxHp);
    isShakingHero = true;
    heroDamagePopup = '-$dmg';
    lastEventLog = '"[TRAP] Tripped a rusted wire! Shrapnel hit for $dmg DMG."';

    Future.delayed(const Duration(milliseconds: 400), () {
      if (!_disposed) {
        isShakingHero = false;
        notifyListeners();
      }
    });

    if (player.isDead) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (_disposed) return;
        isHeroLyingOnGround = true;
        notifyListeners();
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (_disposed) return;
          isDefeatScreenVisible = true;
          notifyListeners();
        });
      });
    }
  }

  void resolveRoomEvent({bool useKey = false}) {
    if (!currentRoom.hasUnresolvedEvent) return;
    final type = currentRoom.eventType;
    currentRoom.isEventResolved = true;

    if (type == RoomEventType.extractionBeacon) {
      player.gold += 40;
      lastEventLog = '"Flare popped! Extraction chopper inbound—+40 Gold bounty!"';
      _showTransientScrapBanner('EXTRACT UNLOCKED');
      notifyListeners();
      return;
    }

    if (type == RoomEventType.rescueTarget) {
      player.gold += 50;
      lastEventLog = '"Survivor secured! They\'re clear—+50 Gold rescue bonus!"';
      _showTransientScrapBanner('RESCUED! +50G');
      notifyListeners();
      return;
    }

    if (type == RoomEventType.scavengeCache) {
      final item = generator.rollSafeLoot(currentFloorIndex + 1);
      player.backpack.add(item);
      player.medkits++;
      player.gold += 25;
      lastEventLog =
          '"Cracked the main cache! Packed ${item.name}, +1 Medkit & +25 Gold!"';
      _showTransientScrapBanner('+ ${item.name.toUpperCase()}');
      notifyListeners();
      return;
    }

    if (type == RoomEventType.medCabinet) {
      player.medkits++;
      final mat = generator.rollCraftingMaterial();
      player.backpack.add(mat);
      lastEventLog =
          '"Found a Medkit and ${mat.name} inside the cabinet!"';
      _showTransientScrapBanner('+1 MED / ${mat.name.toUpperCase()}');
      notifyListeners();
      return;
    }

    if (type == RoomEventType.lockedSafe) {
      if (useKey && player.keys > 0) {
        player.keys--;
        final item = generator.rollSafeLoot(currentFloorIndex);
        player.backpack.add(item);
        player.gold += 15;
        lastEventLog =
            '"Key worked! Packed ${item.name} and +15 Gold into my bag."';
        _showTransientScrapBanner('+ ${item.name.toUpperCase()}');
      } else {
        final success = generator.rng.nextBool();
        if (success) {
          final item = generator.rollSafeLoot(currentFloorIndex);
          player.backpack.add(item);
          player.gold += 8;
          lastEventLog =
              '"Pried it open! Packed ${item.name} and +8 Gold."';
          _showTransientScrapBanner('+ ${item.name.toUpperCase()}');
        } else {
          final dmg = 4 + generator.rng.nextInt(4);
          player.currentHp = (player.currentHp - dmg).clamp(0, player.maxHp);
          isShakingHero = true;
          heroDamagePopup = '-$dmg';
          lastEventLog = '"Safe latch snapped back! Sliced my hand for $dmg DMG."';
          Future.delayed(const Duration(milliseconds: 400), () {
            if (!_disposed) {
              isShakingHero = false;
              notifyListeners();
            }
          });
        }
      }
      notifyListeners();
    }
  }

  void equipFromBackpack(int index) {
    if (index < 0 || index >= player.backpack.length) return;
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
          player.medkits++;
          lastEventLog = '"Strapped Medkit to utility belt."';
          break;
        case ConsumableEffect.psycho:
          player.psychoActive = true;
          lastEventLog = '"Injected Combat Psycho (+6 DMG)!"';
          break;
        case ConsumableEffect.stealth:
          player.stealthboys++;
          lastEventLog = '"Pocketed Stealthboy Cloak."';
          break;
        case ConsumableEffect.key:
          player.keys++;
          lastEventLog = '"Pocketed Master Key."';
          break;
        case ConsumableEffect.food:
          if (activeCombat?.status == CombatStatus.inProgress) {
            player.backpack.insert(index, item);
            lastEventLog = '"Not while something\'s swinging at me!"';
            notifyListeners();
            return;
          }
          _consumeFood(item);
          break;
        default:
          break;
      }
    }
    notifyListeners();
  }

  void _consumeFood(EquipmentItem food) {
    final poisonRisk = food.maxStat;
    if (poisonRisk > 0 && generator.rng.nextInt(100) < poisonRisk) {
      final dmg = 4 + generator.rng.nextInt(4);
      player.currentHp = (player.currentHp - dmg).clamp(1, player.maxHp);
      player.caughtSickness = true;
      isShakingHero = true;
      heroDamagePopup = '-$dmg';
      lastEventLog = '"Ugh... ${food.name} was a terrible idea. (-$dmg HP)"';
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!_disposed) {
          isShakingHero = false;
          notifyListeners();
        }
      });
    } else {
      final healAmt = food.minStat;
      player.heal(healAmt);
      heroDamagePopup = '+$healAmt';
      lastEventLog = '"Downed ${food.name}. Feels good enough. (+$healAmt HP)"';
    }
  }

  void autoEquipBest() {
    bool changed = false;
    for (int i = player.backpack.length - 1; i >= 0; i--) {
      final item = player.backpack[i];
      if (item.isWeapon &&
          (item.minStat + item.maxStat) >
              (player.equippedWeapon.minStat + player.equippedWeapon.maxStat)) {
        final old = player.equippedWeapon;
        player.equippedWeapon = item;
        player.backpack[i] = old;
        changed = true;
      } else if (item.isArmor &&
          (item.minStat + item.maxStat) >
              (player.equippedArmor.minStat + player.equippedArmor.maxStat)) {
        final old = player.equippedArmor;
        player.equippedArmor = item;
        player.backpack[i] = old;
        changed = true;
      }
    }
    if (changed) {
      lastEventLog = '"Equipped best gear from my pack."';
      notifyListeners();
    }
  }

  void _setTransientEventLog(
    String? text, {
    Duration duration = const Duration(seconds: 4),
  }) {
    _eventLogClearTimer?.cancel();
    lastEventLog = text;
    if (text == null) return;
    _eventLogClearTimer = Timer(duration, () {
      if (_disposed) return;
      if (lastEventLog == text) {
        lastEventLog = null;
        notifyListeners();
      }
    });
  }

  void _resetIdleTimer() {
    _idleBanterTimer?.cancel();
    if (_disposed) return;
    _idleBanterTimer = Timer(const Duration(seconds: 60), _triggerIdleBanter);
  }

  void _triggerIdleBanter() {
    if (_disposed ||
        activeCombat?.status == CombatStatus.inProgress ||
        player.isDead ||
        isDefeatScreenVisible) {
      return;
    }
    final pool = BanterDatabase.idleFourthWallQuips;
    final line = pool[generator.rng.nextInt(pool.length)];
    _setTransientEventLog(line, duration: const Duration(seconds: 5));
    notifyListeners();
    _resetIdleTimer();
  }

  @override
  void dispose() {
    _disposed = true;
    isAutoCombatActive = false;
    _eventLogClearTimer?.cancel();
    _idleBanterTimer?.cancel();
    _walkTimer?.cancel();
    super.dispose();
  }
}
