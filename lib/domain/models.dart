import 'dart:math';

enum RoomType {
  entrance,
  corridor,
  office,
  clinic,
  generator,
  storage,
  elevator,
  bossChamber,
}

enum RoomState {
  unrevealed,
  outline,
  active,
  cleared,
}

enum ContentType {
  empty,
  loot,
  scrap,
  enemy,
  elevator,
}

enum RoomEventType {
  none,
  lockedSafe,
  medCabinet,
  tripwire,
  extractionBeacon,
  rescueTarget,
  scavengeCache,
  fieldTrader,
}

enum MissionObjectiveType {
  boss,
  extraction,
  rescue,
  scavenge,
}

enum ItemType {
  weapon,
  armor,
  consumable,
}

enum ConsumableEffect {
  heal,
  psycho,
  vodka,
  buffout,
  stealth,
  key,
  lockpick,
  recon,
  material,
  food,
}

enum ScoutTrait {
  none,
  veteran,
  agile,
  scavenger,
  automaton,
  ratHunter,
}

extension ScoutTraitInfo on ScoutTrait {
  String get label => switch (this) {
        ScoutTrait.none => '',
        ScoutTrait.veteran => 'VETERAN',
        ScoutTrait.agile => 'AGILE',
        ScoutTrait.scavenger => 'SCAVENGER',
        ScoutTrait.automaton => 'AUTOMATON',
        ScoutTrait.ratHunter => 'PEST HUNTER',
      };

  String get shortEffect => switch (this) {
        ScoutTrait.none => '',
        ScoutTrait.veteran => '20% Crit (+20% DMG)',
        ScoutTrait.agile => '15% Dodge',
        ScoutTrait.scavenger => '+10% Loot Chance',
        ScoutTrait.automaton => 'No Food Sickness',
        ScoutTrait.ratHunter => '+30% vs Rats/Hounds',
      };
}

class ScoutStarter {
  final String id;
  final String name;
  final String title;
  final String bio;
  final String portraitAsset;
  final int maxHp;
  final EquipmentItem weapon;
  final EquipmentItem armor;
  final String? unlockChallengeId;
  final ScoutTrait trait;

  const ScoutStarter({
    required this.id,
    required this.name,
    required this.title,
    this.bio = '',
    this.portraitAsset = 'assets/images/char/vance_body.png',
    this.maxHp = 100,
    required this.weapon,
    required this.armor,
    this.unlockChallengeId,
    this.trait = ScoutTrait.none,
  });
}

class ChallengeDef {
  final String id;
  final String title;
  final String description;
  final String statKey; // 'rats', 'kills', 'bosses'
  final int targetCount;
  final String rewardLabel;

  const ChallengeDef({
    required this.id,
    required this.title,
    required this.description,
    required this.statKey,
    required this.targetCount,
    required this.rewardLabel,
  });
}

class ExpeditionContract {
  final String id;
  final String title;
  final String subtitle;
  final int floorCount;
  final int minFloors;
  final int maxFloors;
  final int roomsPerFloor;
  final int enemyChance;
  final int scrapChance;
  final int bountyMultiplier;
  final int hazardLevel;
  final String lootFocus;

  const ExpeditionContract({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.floorCount,
    int? minFloors,
    int? maxFloors,
    required this.roomsPerFloor,
    this.enemyChance = 45,
    this.scrapChance = 25,
    this.bountyMultiplier = 1,
    this.hazardLevel = 1,
    this.lootFocus = '',
  })  : minFloors = minFloors ?? floorCount,
        maxFloors = maxFloors ?? floorCount;
}

class EquipmentItem {
  final String id;
  final String name;
  final ItemType type;
  final int minStat;
  final int maxStat;
  final int scrapValue;
  final ConsumableEffect? consumableEffect;
  final String description;

  const EquipmentItem({
    required this.id,
    required this.name,
    required this.type,
    this.minStat = 0,
    this.maxStat = 0,
    this.scrapValue = 3,
    this.consumableEffect,
    this.description = '',
  });

  bool get isWeapon => type == ItemType.weapon;
  bool get isArmor => type == ItemType.armor;
  bool get isConsumable => type == ItemType.consumable;

  String get statDescription {
    if (isWeapon) return 'DMG: $minStat - $maxStat';
    if (isArmor) return 'DR: $minStat - $maxStat';
    return description;
  }
}

class ScrapPile {
  final String id;
  bool isSearched;
  final EquipmentItem? containedItem;

  ScrapPile({
    required this.id,
    this.isSearched = false,
    this.containedItem,
  });
}

enum EnemyKind {
  mutatedRat,
  feralHound,
  scrapper,
  raiderEnforcer,
  securityDrone,
  feralGhoul,
  featherlessTurkey,
  battlemech,
  behemoth,
}

class Enemy {
  final String name;
  final EnemyKind kind;
  final int maxHp;
  int currentHp;
  final int minDamage;
  final int maxDamage;
  final int bountyGold;
  final bool isBoss;
  final String description;

  Enemy({
    required this.name,
    this.kind = EnemyKind.raiderEnforcer,
    required this.maxHp,
    required this.minDamage,
    required this.maxDamage,
    this.bountyGold = 12,
    this.isBoss = false,
    this.description = '',
  }) : currentHp = maxHp;

  bool get isDead => currentHp <= 0;

  int rollDamage(Random rng) {
    return minDamage + rng.nextInt(max(1, maxDamage - minDamage + 1));
  }
}

class ScoutCharacter {
  static const int chemDurationRooms = 3;
  final String name;
  final ScoutTrait trait;
  final int maxHp;
  int currentHp;
  int gold;
  int medkits;
  int psychos;
  int vodkas;
  int keys;
  int pocketedKeys;
  int lockpicks;
  int pocketedLockpicks;
  int stealthboys;
  int psychoRoomsLeft;
  int vodkaRoomsLeft;
  bool psychoAddicted;
  bool vodkaAddicted;
  bool caughtSickness;
  int powerStrikeHits;
  int powerStrikeTarget;
  bool powerStrikeArmed;

  EquipmentItem equippedWeapon;
  EquipmentItem equippedArmor;
  final List<EquipmentItem> backpack;

  ScoutCharacter({
    required this.name,
    this.trait = ScoutTrait.none,
    this.maxHp = 100,
    this.gold = 0,
    this.medkits = 1,
    this.psychos = 0,
    this.vodkas = 0,
    this.keys = 0,
    this.pocketedKeys = 0,
    this.lockpicks = 0,
    this.pocketedLockpicks = 0,
    this.stealthboys = 0,
    this.psychoRoomsLeft = 0,
    this.vodkaRoomsLeft = 0,
    bool psychoActive = false,
    this.psychoAddicted = false,
    this.vodkaAddicted = false,
    this.caughtSickness = false,
    this.powerStrikeHits = 0,
    this.powerStrikeTarget = 0,
    this.powerStrikeArmed = false,
    EquipmentItem? starterWeapon,
    EquipmentItem? starterArmor,
    List<EquipmentItem>? backpack,
  })  : currentHp = maxHp,
        backpack = backpack ?? [],
        equippedWeapon = starterWeapon ??
            const EquipmentItem(
              id: 'wpn_pipe_pistol',
              name: 'Crude Pipe Pistol',
              type: ItemType.weapon,
              minStat: 6,
              maxStat: 12,
              scrapValue: 2,
              description: 'Rusted chamber. Shoots scrap rivets.',
            ),
        equippedArmor = starterArmor ??
            const EquipmentItem(
              id: 'arm_phonebook',
              name: 'Taped Phonebook',
              type: ItemType.armor,
              minStat: 2,
              maxStat: 4,
              scrapValue: 2,
              description: 'Layers of yellow pages bound by duct tape.',
            ) {
    if (psychoActive && psychoRoomsLeft == 0) {
      psychoRoomsLeft = chemDurationRooms;
    }
  }

  bool get psychoActive => psychoRoomsLeft > 0;
  set psychoActive(bool active) => psychoRoomsLeft = active ? chemDurationRooms : 0;

  bool get vodkaActive => vodkaRoomsLeft > 0;
  bool get isAddicted => psychoAddicted || vodkaAddicted;

  bool get isDead => currentHp <= 0;

  /// Emergency heal is strictly restricted to alive scouts at critical health (HP <= 25%).
  bool get canEmergencyHeal =>
      !isDead && medkits > 0 && currentHp <= (maxHp * 0.25).ceil();

  /// Stimpak heals 50% of max HP so it scales cleanly across all scouts.
  int get medkitHealAmount => (maxHp * 0.50).round();

  int rollDamage(Random rng) {
    final base = equippedWeapon.minStat +
        rng.nextInt(max(1, equippedWeapon.maxStat - equippedWeapon.minStat + 1));
    double mult = 1.0;
    if (psychoActive) mult += 0.30;
    if (psychoAddicted) mult -= 0.10;
    return max(1, (base * mult).round());
  }

  int rollArmorReduction(Random rng) {
    if (equippedArmor.maxStat <= equippedArmor.minStat) {
      return equippedArmor.minStat;
    }
    return equippedArmor.minStat +
        rng.nextInt(equippedArmor.maxStat - equippedArmor.minStat + 1);
  }

  void heal(int amount) {
    currentHp = min(maxHp, currentHp + amount);
  }
}

class Room {
  final int floorIndex;
  final int roomIndex;
  final RoomType type;
  final ContentType contentType;
  RoomState state;
  final Enemy? enemy;
  ScrapPile? scrapPile;
  String? ambientLore;
  RoomEventType eventType;
  bool isEventResolved;
  bool isBypassed;
  bool isLocked;
  bool isReconPreviewed;

  Room({
    required this.floorIndex,
    required this.roomIndex,
    required this.type,
    required this.contentType,
    this.state = RoomState.unrevealed,
    this.enemy,
    this.scrapPile,
    this.ambientLore,
    this.eventType = RoomEventType.none,
    this.isEventResolved = false,
    this.isBypassed = false,
    this.isLocked = false,
    this.isReconPreviewed = false,
  });

  bool get isElevator => type == RoomType.elevator;
  bool get hasUnresolvedEnemy =>
      enemy != null && !enemy!.isDead && !isBypassed;
  bool get hasUnsearchedScrap => scrapPile != null && !scrapPile!.isSearched;
  bool get hasUnresolvedEvent =>
      eventType != RoomEventType.none && !isEventResolved;
}

class Floor {
  final int floorIndex;
  final List<Room> rooms;

  const Floor({
    required this.floorIndex,
    required this.rooms,
  });
}

class Building {
  final String id;
  final String name;
  final List<Floor> floors;
  final int groundFloorIndex;
  final MissionObjectiveType objectiveType;
  final Set<String> unlockedIds;
  final bool isHaunted;
  final int? maxLootTier;

  const Building({
    required this.id,
    required this.name,
    required this.floors,
    this.groundFloorIndex = 0,
    this.objectiveType = MissionObjectiveType.boss,
    this.unlockedIds = const {},
    this.isHaunted = false,
    this.maxLootTier,
  });

  String floorLabel(int floorIndex) {
    final rel = floorIndex - groundFloorIndex;
    if (rel == 0) return 'G0';
    if (rel < 0) return 'G$rel';
    return 'FLOOR $rel';
  }

  Room? getRoom(int floorIndex, int roomIndex) {
    if (floorIndex < 0 || floorIndex >= floors.length) return null;
    final floor = floors[floorIndex];
    if (roomIndex < 0 || roomIndex >= floor.rooms.length) return null;
    return floor.rooms[roomIndex];
  }
}

enum ScoutCondition {
  healthy,
  injured,
  sick,
  addicted,
  dead,
}

enum MysteryShotOutcome {
  heal,
  poison,
  fatal,
}

class MysteryMixDef {
  final String id;
  final String name;
  final String ingredientId;
  final int healWeight;
  final int poisonWeight;
  final int fatalWeight;
  final String baseDescription;

  const MysteryMixDef({
    required this.id,
    required this.name,
    required this.ingredientId,
    required this.healWeight,
    required this.poisonWeight,
    required this.fatalWeight,
    required this.baseDescription,
  });
}

/// Per-character expedition progression & Medbay recovery state.
class CharacterStats {
  int runs;
  int kills;
  int level;
  ScoutCondition condition;
  int recoveryRunsLeft;
  bool isBuried;
  int? savedHp;

  CharacterStats({
    this.runs = 0,
    this.kills = 0,
    this.level = 1,
    this.condition = ScoutCondition.healthy,
    this.recoveryRunsLeft = 0,
    this.isBuried = false,
    this.savedHp,
  });

  bool get isAvailable =>
      condition == ScoutCondition.healthy && recoveryRunsLeft == 0;

  /// Canonical UI HP readout (treats `injured` with legacy `null` savedHp as 0).
  int displayHp(int maxHp) {
    if (condition == ScoutCondition.dead) return 0;
    if (savedHp != null) return savedHp!.clamp(0, maxHp);
    if (condition == ScoutCondition.injured) return 0;
    return maxHp;
  }

  bool get occupiesMedbayBed =>
      condition == ScoutCondition.injured ||
      condition == ScoutCondition.sick ||
      condition == ScoutCondition.addicted ||
      (condition == ScoutCondition.dead && !isBuried);

  void recordRun({int kills = 0}) {
    runs++;
    this.kills += kills;
    level = 1 + (this.kills ~/ 5);
  }

  Map<String, dynamic> toJson() => {
    'runs': runs,
    'kills': kills,
    'level': level,
    'condition': condition.name,
    'recoveryRunsLeft': recoveryRunsLeft,
    'isBuried': isBuried,
    if (savedHp != null) 'savedHp': savedHp,
  };

  factory CharacterStats.fromJson(Map<String, dynamic> json) {
    final condName = json['condition'] as String?;
    final cond = ScoutCondition.values.firstWhere(
      (c) => c.name == condName,
      orElse: () => ScoutCondition.healthy,
    );
    return CharacterStats(
      runs: json['runs'] as int? ?? 0,
      kills: json['kills'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      condition: cond,
      recoveryRunsLeft: json['recoveryRunsLeft'] as int? ?? 0,
      isBuried: json['isBuried'] as bool? ?? false,
      savedHp: json['savedHp'] as int?,
    );
  }
}
