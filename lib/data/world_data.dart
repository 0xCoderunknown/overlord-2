import '../domain/models.dart';

/// Challenges, scout starters, expedition contracts, and room lore.
class WorldData {
  WorldData._();

  static const List<ChallengeDef> challenges = [
    ChallengeDef(
      id: 'unlock_bat',
      title: 'SLUGGER INITIATE',
      description: 'Defeat 5 hostiles across runs',
      statKey: 'kills',
      targetCount: 5,
      rewardLabel: 'Unlocks Nail-Studded Bat in loot pool',
    ),
    ChallengeDef(
      id: 'unlock_shina',
      title: 'CLOSE CALL',
      description: 'Extract with <=25% HP remaining',
      statKey: 'low_hp_extract',
      targetCount: 1,
      rewardLabel: 'Unlocks Shina playable starter',
    ),
    ChallengeDef(
      id: 'unlock_drifter',
      title: 'DOOR BREAKER',
      description: 'Breach 5 locked doors across runs',
      statKey: 'doors',
      targetCount: 5,
      rewardLabel: 'Unlocks Drifter playable starter',
    ),
    ChallengeDef(
      id: 'unlock_bot',
      title: 'OVERCHARGED',
      description: 'Land 5 Power Strikes in combat',
      statKey: 'power_strikes',
      targetCount: 5,
      rewardLabel: 'Unlocks Sentry Bot playable starter',
    ),
    ChallengeDef(
      id: 'unlock_cat',
      title: 'RAT EXTERMINATOR',
      description: 'Defeat 15 Mutated Rats',
      statKey: 'rats',
      targetCount: 15,
      rewardLabel: 'Unlocks Alley Cat playable starter',
    ),
    ChallengeDef(
      id: 'unlock_buffout_drops',
      title: 'CLEAN RECOVERY',
      description: 'Cure 1 addiction in the Medbay',
      statKey: 'addictions_cured',
      targetCount: 1,
      rewardLabel: 'Unlocks Buffout in open scrap piles',
    ),
    ChallengeDef(
      id: 'unlock_sparky',
      title: 'APEX SURVIVOR',
      description: 'Defeat 1 Apex Boss',
      statKey: 'bosses',
      targetCount: 1,
      rewardLabel: 'Unlocks Plasma Torch drops (Tier 3)',
    ),
  ];

  static const List<ScoutStarter> starters = [
    ScoutStarter(
      id: 'starter_vance',
      name: 'Vance',
      title: 'Vault Scout',
      bio: 'Veteran Bunker 42 infiltrator. Never leaves home without his rusted pipe pistol.',
      portraitAsset: 'assets/images/char/vance_body.png',
      maxHp: 100,
      trait: ScoutTrait.veteran,
      weapon: EquipmentItem(
        id: 'wpn_pipe_pistol',
        name: 'Crude Pipe Pistol',
        type: ItemType.weapon,
        minStat: 6,
        maxStat: 12,
        scrapValue: 2,
        description: 'Rusted chamber. Shoots scrap rivets.',
      ),
      armor: EquipmentItem(
        id: 'arm_phonebook',
        name: 'Taped Phonebook',
        type: ItemType.armor,
        minStat: 2,
        maxStat: 4,
        scrapValue: 2,
        description: 'Layers of yellow pages bound by duct tape.',
      ),
    ),
    ScoutStarter(
      id: 'char_shina',
      name: 'Shina',
      title: 'Agile Scout',
      bio: 'Squishy but fast. Prefers light leather and sneaking past trouble.',
      portraitAsset: 'assets/images/char/shina_body.png',
      maxHp: 80,
      trait: ScoutTrait.agile,
      unlockChallengeId: 'unlock_shina',
      weapon: EquipmentItem(
        id: 'w_nailgun',
        name: 'Scrap Nailgun',
        type: ItemType.weapon,
        minStat: 9,
        maxStat: 14,
        scrapValue: 4,
        description: 'Glass-cannon starter. Rapid pneumatic spikes.',
      ),
      armor: EquipmentItem(
        id: 'a_leather',
        name: 'Boiled Leather',
        type: ItemType.armor,
        minStat: 2,
        maxStat: 5,
        scrapValue: 2,
        description: 'Light leather deflecting minor bites.',
      ),
    ),
    ScoutStarter(
      id: 'char_drifter',
      name: 'Drifter',
      title: 'Wasteland Scavenger',
      bio: 'Balanced wasteland scavenger. Keeps their head down and swings hard.',
      portraitAsset: 'assets/images/char/drifter_body.png',
      maxHp: 100,
      trait: ScoutTrait.scavenger,
      unlockChallengeId: 'unlock_drifter',
      weapon: EquipmentItem(
        id: 'w_rebar',
        name: 'Rusted Rebar Club',
        type: ItemType.weapon,
        minStat: 7,
        maxStat: 12,
        scrapValue: 3,
        description: 'Classic argument settler with dried blood.',
      ),
      armor: EquipmentItem(
        id: 'arm_leather',
        name: 'Reinforced Leather',
        type: ItemType.armor,
        minStat: 4,
        maxStat: 7,
        scrapValue: 4,
        description: 'Heavy scavenger coat with sewn plate scraps.',
      ),
    ),
    ScoutStarter(
      id: 'char_robot',
      name: 'Sentry Bot',
      title: 'Heavy Automaton',
      bio: 'Tanky pre-war automaton built for surviving irradiated sectors.',
      portraitAsset: 'assets/images/char/sentry_bot_body.png',
      maxHp: 130,
      trait: ScoutTrait.automaton,
      unlockChallengeId: 'unlock_bot',
      weapon: EquipmentItem(
        id: 'wpn_battery',
        name: '10 kVA Cattle Prod',
        type: ItemType.weapon,
        minStat: 4,
        maxStat: 15,
        scrapValue: 3,
        description:
            'Suspiciously shaped "massager" wired to deliver 10 kVA jolts.',
      ),
      armor: EquipmentItem(
        id: 'a_scrap_plate',
        name: 'Welded Scrap Plate',
        type: ItemType.armor,
        minStat: 3,
        maxStat: 6,
        scrapValue: 4,
        description: 'Heavy bolted iron plating.',
      ),
    ),
    ScoutStarter(
      id: 'starter_cat',
      name: 'Alley Cat',
      title: 'Feral Striker',
      bio: 'Feral mutant alley cat with razor claws. Unlocked by hunting 15 Mutated Rats.',
      portraitAsset: 'assets/images/char/alley_cat_sprite.png',
      maxHp: 90,
      trait: ScoutTrait.ratHunter,
      unlockChallengeId: 'unlock_cat',
      weapon: EquipmentItem(
        id: 'wpn_claws',
        name: 'Razor Claws',
        type: ItemType.weapon,
        minStat: 8,
        maxStat: 13,
        scrapValue: 3,
        description: 'Fast, vicious, and doesn\'t jam.',
      ),
      armor: EquipmentItem(
        id: 'arm_fur',
        name: 'Matted Thick Fur',
        type: ItemType.armor,
        minStat: 1,
        maxStat: 4,
        scrapValue: 1,
        description: 'Lighter than scrap, surprisingly tough.',
      ),
    ),
  ];

  static const List<ExpeditionContract> contracts = [
    ExpeditionContract(
      id: 'contract_clinic',
      title: 'ABANDONED CLINIC',
      subtitle: 'Easy • Active Fights, Rare Chems',
      floorCount: 2,
      minFloors: 2,
      maxFloors: 5,
      roomsPerFloor: 4,
      enemyChance: 55,
      scrapChance: 30,
      bountyMultiplier: 1,
      hazardLevel: 1,
      lootFocus: 'T1 GEAR & MEDS',
    ),
    ExpeditionContract(
      id: 'contract_depot',
      title: 'INDUSTRIAL DEPOT',
      subtitle: 'Medium • Balanced Salvage',
      floorCount: 3,
      minFloors: 2,
      maxFloors: 5,
      roomsPerFloor: 4,
      enemyChance: 45,
      scrapChance: 28,
      bountyMultiplier: 1,
      hazardLevel: 2,
      lootFocus: 'WEAPONS, ARMOR & XP',
    ),
    ExpeditionContract(
      id: 'contract_haunted',
      title: 'HAUNTED HOME',
      subtitle: 'Hard • Beasts & Ghouls',
      floorCount: 3,
      minFloors: 2,
      maxFloors: 5,
      roomsPerFloor: 4,
      enemyChance: 55,
      scrapChance: 30,
      bountyMultiplier: 2,
      hazardLevel: 3,
      lootFocus: '2X CAPS & HIGH-TIER LOOT',
    ),
    ExpeditionContract(
      id: 'contract_blacksite',
      title: 'BLACK-SITE BUNKER',
      subtitle: 'Death • Lethal Threats, 3x Bounty',
      floorCount: 4,
      minFloors: 2,
      maxFloors: 5,
      roomsPerFloor: 4,
      enemyChance: 70,
      scrapChance: 18,
      bountyMultiplier: 3,
      hazardLevel: 4,
      lootFocus: '3X COINS & APEX THREATS',
    ),
  ];

  static const List<String> emptyRoomLore = [
    'The radiation meter is clicking rhythmically... like a nervous heartbeat.',
    'Found an old blue jumpsuit with the number 101 on the back.',
    'A faded poster shows a smiling boy giving a thumbs up. Too cheerful for this world.',
    'Someone scrawled on the concrete wall: "4 / Itchy / Tasty".',
    'A small pile of ash in the corner with a rusted iron coil. A strange warmth lingers.',
    'A bloody warning on the rusted door: "Don\'t open, Dead inside".',
    'Faint static whispers from a cracked PA speaker: "Would you kindly...?"',
    'Found a gas mask filter clogged with ash and ancient memories.',
    'The silence inside these concrete walls is louder than gunfire.',
    'Patrolling these ruins almost makes you wish for a nuclear winter.',
    'An empty soda bottle sits on the desk. The bottle cap is the only valuable part.',
    'Someone carved tally marks into the doorframe. They stop at forty-two.',
  ];

  static const List<String> clinicLore = [
    'Shattered med-vials crunch under my boots.',
    'An old triage chart still hangs on the rusted clipboard.',
    'Smells like stale antiseptic and copper.',
  ];

  static const List<String> generatorLore = [
    'Dead coolant pipes drip rhythmically into the grate.',
    'The radiation meter ticks faster near the blown fuses.',
    'Ozone and scorched wiring hang heavy in the air.',
  ];

  static const List<String> officeLore = [
    'A pre-war terminal blinks an amber cursor: NO SIGNAL.',
    'Desk drawers pulled wide open. Nothing left but ash.',
    'Found a dusty coffee mug beside a skeleton in a tie.',
  ];

  static const List<String> storageLore = [
    'Toppled steel shelving blocks half the wall.',
    'Empty crate stencils: VAULT-TEC RATION PACKS.',
    'Rusted padlock snapped off a long time ago.',
  ];

  static const List<String> hauntedLore = [
    'Cold air seeps through wallpaper peeling like dead skin.',
    'A child\'s rocking chair creaks on its own in the corner.',
    'Moth-eaten funeral linens hang neatly in the closet.',
    'Someone wrote "DO NOT BURY THEM HERE" behind the mirror.',
  ];

  static List<String> getIndoorLorePool(
    RoomType type, {
    bool isHaunted = false,
  }) {
    if (isHaunted) return hauntedLore;
    return switch (type) {
      RoomType.clinic => clinicLore,
      RoomType.generator => generatorLore,
      RoomType.office => officeLore,
      RoomType.storage => storageLore,
      _ => [
          ...emptyRoomLore,
          'Dust motes drift through a cracked ceiling vent.',
          'Faint scratching behind the bulkhead... probably just pipes.',
        ],
    };
  }
}
