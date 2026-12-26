import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/banter_database.dart';
import '../data/game_database.dart';
import '../domain/building_metrics.dart';
import '../domain/models.dart';
import 'banter_engine.dart';
import 'building_generator.dart';
import 'combat_engine.dart';

part 'exploration_combat.dart';
part 'exploration_inventory.dart';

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
  bool isAttackingHero = false;
  bool isAttackingEnemy = false;
  String? heroDamagePopup;
  String? enemyDamagePopup;
  bool _isProcessingRound = false;
  bool _disposed = false;
  int _roomEpoch = 0;
  int _combatEpoch = 0;
  final Set<Timer> _activeTimers = {};
  final List<void Function()> _cancelWaiters = [];
  Timer? _eventLogClearTimer;
  Timer? _idleBanterTimer;
  Timer? _walkTimer;

  // Visual Orientation & Aggro Standoff State
  bool isScoutOnLeft = true;
  bool isScoutFacingRight = true;
  bool isScoutWalking = false;
  bool isRidingElevator = false;
  int walkDurationMs = 1800;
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
  int sessionDoorsBreached = 0;
  int sessionPowerStrikes = 0;
  int sessionReconUsed = 0;
  final Set<String> _usedBanterLines = {};

  // Snapshot of supplies brought from Vault (preserved on early exit).
  final int initialMedkits;
  final int initialPsychos;
  final int initialVodkas;
  final int initialKeys;
  final int initialLockpicks;
  final int initialStealthboys;

  // Field Trader state (escalating health gamble: 15 -> 30 -> 60 -> 120...)
  int traderHealthGambleCost = 15;
  int purchasedTraderMedkits = 0;
  String? lastTraderMessage;

  // Same-hour fallen scout rescue state (for hourly Trader Missions)
  final String? fallenScoutToRescueName;
  final int? fallenScoutFloor;
  final int? fallenScoutRoom;
  final bool isTraderMission;
  bool fallenScoutRescued = false;

  ExplorationController({
    required this.building,
    required this.player,
    BuildingGenerator? buildingGenerator,
    int? currentFloorIndex,
    this.currentRoomIndex = 0,
    this.fallenScoutToRescueName,
    this.fallenScoutFloor,
    this.fallenScoutRoom,
    this.isTraderMission = false,
  }) : currentFloorIndex = currentFloorIndex ?? building.groundFloorIndex,
       generator = buildingGenerator ?? BuildingGenerator(),
       initialMedkits = player.medkits,
       initialPsychos = player.psychos,
       initialVodkas = player.vodkas,
       initialKeys = player.keys,
       initialLockpicks = player.lockpicks,
       initialStealthboys = player.stealthboys {
    _initStartingRoom();
    _resetIdleTimer();
  }

  Room get currentRoom =>
      building.floors[currentFloorIndex].rooms[currentRoomIndex];

  bool get canTriggerPowerStrike =>
      player.powerStrikeArmed &&
      activeCombat != null &&
      activeCombat!.status == CombatStatus.inProgress &&
      !activeCombat!.enemy.isDead;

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
          if (room.isEventResolved && !room.hasUnresolvedEnemy) return true;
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

  /// Checks if a fallen scout is waiting in the current room and rescues them
  /// (never overwrites bosses or primary objectives).
  void _checkFallenScoutRescue() {
    if (fallenScoutRescued ||
        fallenScoutToRescueName == null ||
        fallenScoutFloor == null ||
        fallenScoutRoom == null) {
      return;
    }
    if (currentFloorIndex == fallenScoutFloor &&
        currentRoomIndex == fallenScoutRoom &&
        !currentRoom.hasUnresolvedEnemy) {
      fallenScoutRescued = true;
      scrapBannerText = 'RESCUED ${fallenScoutToRescueName!.toUpperCase()}!';
      lastEventLog =
          '"Found $fallenScoutToRescueName alive! Escort them back to Vault 42!"';
    }
  }

  /// Buys a guaranteed Stimpak from the Field Trader at wasteland markup (150 Caps).
  bool buyTraderMedkit() {
    if (player.isDead || isDefeatScreenVisible || player.gold < 150) {
      return false;
    }
    player.gold -= 150;
    player.medkits++;
    purchasedTraderMedkits++;
    lastTraderMessage = '"Smart money buys real medicine. +1 Stimpak."';
    lastEventLog = lastTraderMessage;
    _notify();
    return true;
  }

  /// Escalating health gamble (15 -> 30 -> 60 -> 120...):
  /// 25% Stimpak, 40% Dog Food, 35% Nothing.
  String gambleTraderHealth() {
    final cost = traderHealthGambleCost;
    if (player.isDead || isDefeatScreenVisible || player.gold < cost) {
      return 'Not enough Caps ($cost required).';
    }
    player.gold -= cost;
    traderHealthGambleCost = cost * 2;
    final roll = generator.rng.nextInt(100);
    if (roll < 25) {
      player.medkits++;
      lastTraderMessage =
          '"Jackpot! Real Stimpak. Next gamble: ${traderHealthGambleCost}C."';
    } else if (roll < 65) {
      final dogFood = GameDatabase.foods.firstWhere(
        (f) => f.id == 'f_dog_food',
        orElse: () => GameDatabase.foods.first,
      );
      player.backpack.add(dogFood);
      lastTraderMessage =
          '"Dog food! Dog eat dog, pal. Next gamble: ${traderHealthGambleCost}C."';
    } else {
      lastTraderMessage =
          '"Empty crate! House always wins. Next gamble: ${traderHealthGambleCost}C."';
    }
    lastEventLog = lastTraderMessage;
    _notify();
    return lastTraderMessage!;
  }

  /// High-stakes barter: trade 1 Stimpak for a completely random weapon (T1..T3).
  String gambleTraderMysteryWeapon() {
    if (player.isDead || isDefeatScreenVisible || player.medkits <= 0) {
      return 'Need 1 Stimpak to trade.';
    }
    player.medkits--;
    final tier = 1 + generator.rng.nextInt(3);
    final pool = GameDatabase.getWeaponsByTier(
      tier,
      unlockedIds: building.unlockedIds,
    );
    final weapon = pool[generator.rng.nextInt(pool.length)];
    player.backpack.add(weapon);
    lastTraderMessage =
        '"Traded 1 Stimpak for ${weapon.name}! No refunds."';
    lastEventLog = lastTraderMessage;
    _notify();
    return lastTraderMessage!;
  }

  /// Whether the scout can interact with an adjacent revealed room (either walk
  /// into it or prompt to breach a locked door).
  bool canInteractWith(int targetFloor, int targetRoom) {
    if (player.isDead || isDefeatScreenVisible) return false;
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

  bool canMoveTo(int targetFloor, int targetRoom) {
    if (!canInteractWith(targetFloor, targetRoom)) return false;
    return !building.floors[targetFloor].rooms[targetRoom].isLocked;
  }

  /// Attempts to breach a locked adjacent bonus door using the 3-tier system:
  /// Master Key (`100%`), Lockpick (`60%`), or Pry Open (`35%` • risky).
  bool unlockDoor(
    int targetFloor,
    int targetRoom, {
    bool useKey = false,
    bool useLockpick = false,
  }) {
    if (player.isDead || isDefeatScreenVisible) return false;
    final door = building.floors[targetFloor].rooms[targetRoom];
    if (!door.isLocked) return true;

    if (useKey && player.keys > 0) {
      player.keys--;
      door.isLocked = false;
      sessionDoorsBreached++;
      lastEventLog = '"Master Key turned smooth—door unlocked!"';
      _notify();
      return true;
    }
    if (useLockpick && player.lockpicks > 0) {
      player.lockpicks--;
      if (generator.rng.nextInt(100) < 60) {
        door.isLocked = false;
        sessionDoorsBreached++;
        lastEventLog = '"Click! Lockpick popped the bonus door."';
        _notify();
        return true;
      }
      lastEventLog =
          '"Lockpick snapped in the tumbler! (${player.lockpicks} picks left)."';
      _notify();
      return false;
    }

    // Pry Open (free, 35% success, 65% trap damage)
    if (generator.rng.nextInt(100) < 35) {
      door.isLocked = false;
      sessionDoorsBreached++;
      lastEventLog = '"Forced the door open!"';
      _notify();
      return true;
    }
    final dmg = _applyTripwireDamage(resolveCurrentEvent: false);
    lastEventLog = '"[TRAP] Door latch snapped back! -$dmg HP, still locked."';
    if (player.isDead) {
      _playHeroDeathSequence(roomEpoch: _roomEpoch);
    }
    _notify();
    return false;
  }

  bool moveTo(int targetFloor, int targetRoom) {
    if (!canMoveTo(targetFloor, targetRoom)) return false;

    final prevFloor = currentFloorIndex;
    final prevRoomIndex = currentRoomIndex;
    final wasScoutOnLeft = isScoutOnLeft;
    final prevLogicalX = _logicalXFor(prevFloor, prevRoomIndex, wasScoutOnLeft);
    currentRoom.state = RoomState.cleared;
    _roomEpoch++;
    _combatEpoch++;
    final roomEpoch = _roomEpoch;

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

    if (player.psychoRoomsLeft > 0) player.psychoRoomsLeft--;
    if (player.vodkaRoomsLeft > 0) player.vodkaRoomsLeft--;

    _walkTimer?.cancel();
    if (targetFloor == prevFloor) {
      // Constant ~0.42 rooms/s (2400ms per full 1.0-room stride) across any distance
      final nextLogicalX = _logicalXFor(
        targetFloor,
        targetRoom,
        isScoutOnLeft,
      );
      final distance = (nextLogicalX - prevLogicalX).abs();
      walkDurationMs = (distance * 2400).round().clamp(300, 6000);
      isScoutWalking = true;
      isRidingElevator = false;
      _walkTimer = Timer(Duration(milliseconds: walkDurationMs), () {
        if (!_disposed && roomEpoch == _roomEpoch) {
          isScoutWalking = false;
          notifyListeners();
        }
      });
    } else {
      isScoutWalking = false;
      isRidingElevator = true;
      walkDurationMs = 2000;
      _walkTimer = Timer(Duration(milliseconds: walkDurationMs), () {
        if (!_disposed && roomEpoch == _roomEpoch) {
          isRidingElevator = false;
          notifyListeners();
        }
      });
    }

    _revealAdjacentRooms(currentFloorIndex, currentRoomIndex);

    isEnemyAggroed = false;
    isEnemyLyingOnGround = false;
    isAttackingHero = false;
    isAttackingEnemy = false;
    isShakingHero = false;
    isShakingEnemy = false;
    heroDamagePopup = null;
    enemyDamagePopup = null;
    scrapBannerText = null;
    _resetIdleTimer();

    if (currentRoom.hasUnresolvedEnemy) {
      _usedBanterLines.clear();
      activeCombat = CombatEngine(
        player: player,
        enemy: currentRoom.enemy!,
        random: generator.rng,
      );
      activeBanter = null;
      isHeroReplyingToBanter = false;
      isBossIntroActive = false;
      lastEventLog = null;
      startAutoCombat();
    } else {
      _checkFallenScoutRescue();
      activeCombat = null;
      activeBanter = null;
      isHeroReplyingToBanter = false;
      isAutoCombatActive = false;
      isBossIntroActive = false;
      if (currentRoom.hasUnresolvedEvent &&
          currentRoom.eventType != RoomEventType.tripwire) {
        lastEventLog = switch (currentRoom.eventType) {
          RoomEventType.lockedSafe =>
            '"Spotted a sealed floor safe. Got a key or a crowbar?"',
          RoomEventType.extractionBeacon =>
            currentRoom.ambientLore ??
                '"Extraction beacon ahead! Ready to pop the flare."',
          RoomEventType.rescueTarget =>
            currentRoom.ambientLore ??
                '"A Vault survivor! Let\'s get them untied."',
          RoomEventType.scavengeCache =>
            currentRoom.ambientLore ??
                '"Main supply cache located. Time to haul it out."',
          RoomEventType.fieldTrader =>
            '"Low on caps? Dog food\'s cheap. Not saying you\'re a dog... but dog eat dog."',
          _ => '"An intact medical cabinet. Might still hold supplies."',
        };
      } else if (currentRoom.hasUnsearchedScrap) {
        lastEventLog =
            '"Someone left a pile of scrap here. Might be worth a look."';
      } else if (currentRoom.isElevator) {
        lastEventLog = null;
      } else if (currentRoom.ambientLore != null) {
        lastEventLog = currentRoom.ambientLore;
      } else {
        lastEventLog = '"Quiet in here. Too quiet..."';
      }
    }

    notifyListeners();
    return true;
  }

  double _logicalXFor(int floorIdx, int roomIdx, bool onLeft) {
    final rooms = building.floors[floorIdx].rooms;
    double x = 0.0;
    for (int i = 0; i < roomIdx; i++) {
      x += rooms[i].isElevator
          ? (BuildingMetrics.elevatorStride / BuildingMetrics.roomStride)
          : 1.0;
    }
    if (rooms[roomIdx].isElevator) {
      final center =
          BuildingMetrics.roomMargin +
          BuildingMetrics.elevatorInnerWidth * BuildingMetrics.centerPropRatio;
      return x + (center / BuildingMetrics.roomStride);
    }
    final ratio = onLeft
        ? BuildingMetrics.leftCombatantRatio
        : BuildingMetrics.rightCombatantRatio;
    final center =
        BuildingMetrics.roomMargin + BuildingMetrics.roomInnerWidth * ratio;
    return x + (center / BuildingMetrics.roomStride);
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

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> _wait(
    Duration duration, {
    int? roomEpoch,
    int? combatEpoch,
  }) {
    if (_disposed) return Future.value(false);
    final completer = Completer<bool>();
    late final Timer timer;
    late final void Function() cancel;

    void finish(bool ok) {
      _activeTimers.remove(timer);
      _cancelWaiters.remove(cancel);
      if (!completer.isCompleted) completer.complete(ok);
    }

    cancel = () {
      timer.cancel();
      finish(false);
    };

    timer = Timer(duration, () {
      final valid = !_disposed &&
          (roomEpoch == null || roomEpoch == _roomEpoch) &&
          (combatEpoch == null || combatEpoch == _combatEpoch);
      finish(valid);
    });
    _activeTimers.add(timer);
    _cancelWaiters.add(cancel);
    return completer.future;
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
        currentRoom.isElevator ||
        activeCombat?.status == CombatStatus.inProgress ||
        player.isDead ||
        isDefeatScreenVisible) {
      _resetIdleTimer();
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
    _roomEpoch++;
    _combatEpoch++;
    isAutoCombatActive = false;
    _eventLogClearTimer?.cancel();
    _idleBanterTimer?.cancel();
    _walkTimer?.cancel();
    for (final cancel in _cancelWaiters.toList()) {
      cancel();
    }
    _activeTimers.clear();
    super.dispose();
  }
}
