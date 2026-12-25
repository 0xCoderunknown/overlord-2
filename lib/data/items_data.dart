import '../domain/models.dart';

/// Weapons, armor, consumables, crafting materials, and rations.
class ItemsData {
  ItemsData._();

  static const EquipmentItem nailStuddedBat = EquipmentItem(
    id: 'w_nail_bat',
    name: 'Nail-Studded Bat',
    type: ItemType.weapon,
    minStat: 13,
    maxStat: 20,
    scrapValue: 6,
    description: 'Unlocked slugger special. Tears through rodents.',
  );

  static List<EquipmentItem> getWeaponsByTier(
    int tier, {
    Set<String> unlockedIds = const {},
  }) {
    switch (tier) {
      case 1:
        return const [
          EquipmentItem(
            id: 'w_stapler',
            name: 'Heavy Duty Staple Gun',
            type: ItemType.weapon,
            minStat: 5,
            maxStat: 9,
            scrapValue: 2,
            description:
                'Requires getting close. Good for vermin, poor against armor.',
          ),
          EquipmentItem(
            id: 'w_rebar',
            name: 'Rusted Rebar Club',
            type: ItemType.weapon,
            minStat: 7,
            maxStat: 12,
            scrapValue: 3,
            description:
                'A classic argument settler with dried blood on the heavy end.',
          ),
        ];
      case 2:
        return [
          const EquipmentItem(
            id: 'w_pipe_pistol',
            name: '9mm Pipe Pistol',
            type: ItemType.weapon,
            minStat: 9,
            maxStat: 15,
            scrapValue: 4,
            description:
                'Crude firearm assembled from plumbing parts. Jams occasionally.',
          ),
          const EquipmentItem(
            id: 'w_nailgun',
            name: 'Modified Nailgun',
            type: ItemType.weapon,
            minStat: 11,
            maxStat: 17,
            scrapValue: 5,
            description:
                'Battery-powered pneumatic rammer firing hardened spikes.',
          ),
          if (unlockedIds.contains('unlock_bat')) nailStuddedBat,
        ];
      case 3:
      default:
        return [
          const EquipmentItem(
            id: 'w_service_rifle',
            name: 'Pre-War Service Rifle',
            type: ItemType.weapon,
            minStat: 16,
            maxStat: 26,
            scrapValue: 10,
            description: 'Pristine military rifle. Heavy ballistic punch.',
          ),
          if (unlockedIds.contains('unlock_sparky'))
            const EquipmentItem(
              id: 'w_plasma_torch',
              name: 'Industrial Plasma Torch',
              type: ItemType.weapon,
              minStat: 22,
              maxStat: 34,
              scrapValue: 15,
              description:
                  'Bulk steel cutter that disintegrates organic targets.',
            ),
        ];
    }
  }

  static List<EquipmentItem> getArmorsByTier(int tier) {
    switch (tier) {
      case 1:
        return const [
          EquipmentItem(
            id: 'arm_phonebook',
            name: 'Taped Phonebook Vest',
            type: ItemType.armor,
            minStat: 2,
            maxStat: 4,
            scrapValue: 2,
            description: 'Yellow pages bound tightly with industrial duct tape.',
          ),
          EquipmentItem(
            id: 'arm_leather',
            name: 'Boiled Leather Apron',
            type: ItemType.armor,
            minStat: 3,
            maxStat: 6,
            scrapValue: 3,
            description: 'Deflects glancing mutant bites and flying shrapnel.',
          ),
        ];
      case 2:
        return const [
          EquipmentItem(
            id: 'arm_moto',
            name: 'Motorcycle Leathers',
            type: ItemType.armor,
            minStat: 5,
            maxStat: 9,
            scrapValue: 5,
            description: 'Reinforced with tire chains and highway road signs.',
          ),
          EquipmentItem(
            id: 'arm_scrap',
            name: 'Welded Scrap Plate',
            type: ItemType.armor,
            minStat: 7,
            maxStat: 12,
            scrapValue: 7,
            description: 'Solid corrugated steel plate protecting vital organs.',
          ),
        ];
      case 3:
      default:
        return const [
          EquipmentItem(
            id: 'arm_riot',
            name: 'Pre-War Riot Suit',
            type: ItemType.armor,
            minStat: 11,
            maxStat: 18,
            scrapValue: 12,
            description:
                'Composite ceramic chestplate with built-in ballistic gel.',
          ),
          EquipmentItem(
            id: 'arm_power_frame',
            name: 'Scrap-Iron Power Frame',
            type: ItemType.armor,
            minStat: 15,
            maxStat: 24,
            scrapValue: 20,
            description:
                'Motorized exoskeleton rig shrugging off small-arms fire.',
          ),
        ];
    }
  }

  static const List<EquipmentItem> consumables = [
    EquipmentItem(
      id: 'c_medkit',
      name: 'Stimpak',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.heal,
      scrapValue: 3,
      description:
          'Restores 50% max HP anytime below full (auto-prompts at <=25% HP).',
    ),
    EquipmentItem(
      id: 'c_psycho',
      name: 'Combat Psycho Chem',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.psycho,
      scrapValue: 4,
      description: '+30% DMG for 3 rooms. Carries addiction risk (-10% DMG).',
    ),
    EquipmentItem(
      id: 'c_vodka',
      name: 'Wasteland Vodka',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.vodka,
      scrapValue: 4,
      description: '+30% immunity (-30% DMG taken) for 3 rooms. Addiction risk.',
    ),
    EquipmentItem(
      id: 'c_buffout',
      name: 'Buffout',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.buffout,
      scrapValue: 5,
      description: 'Bunker recovery chem. Instantly cures Psycho/Vodka addiction.',
    ),
    EquipmentItem(
      id: 'c_stealthboy',
      name: 'Stealthboy Cloak Unit',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.stealth,
      scrapValue: 5,
      description: 'Reflective light-bending module allowing silent passage.',
    ),
    EquipmentItem(
      id: 'c_key',
      name: 'Security Master Key',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.key,
      scrapValue: 3,
      description: 'Brass master key. 100% guaranteed breach on locks.',
    ),
    EquipmentItem(
      id: 'c_lockpick',
      name: 'Makeshift Lockpick',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.lockpick,
      scrapValue: 2,
      description: 'Bent wire & tension wrench. 60% success chance on locks.',
    ),
    EquipmentItem(
      id: 'c_recon',
      name: 'Optic Recon Vial',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.recon,
      scrapValue: 4,
      description:
          'Wasteland-only eye-burner. Peeks the next unexplored or locked room in dark shadow (1-time use; wasted if nothing new is adjacent).',
    ),
  ];

  static const List<MysteryMixDef> mysteryMixes = [
    MysteryMixDef(
      id: 'mix_ceramic',
      name: 'Ceramic Mix',
      ingredientId: 'med_syringe',
      healWeight: 70,
      poisonWeight: 20,
      fatalWeight: 10,
      baseDescription: 'Chalky syringe suspension cooked from medical salvage.',
    ),
    MysteryMixDef(
      id: 'mix_amber',
      name: 'Amber Vial',
      ingredientId: 'med_herb',
      healWeight: 60,
      poisonWeight: 25,
      fatalWeight: 15,
      baseDescription: 'Steeped irradiated flora distilled into a glowing tonic.',
    ),
    MysteryMixDef(
      id: 'mix_sludge',
      name: 'Sludge Shot',
      ingredientId: 'chem_expired',
      healWeight: 45,
      poisonWeight: 30,
      fatalWeight: 25,
      baseDescription: 'Volatile pre-war reagent cocktail. Handle with care.',
    ),
  ];

  static const List<EquipmentItem> craftingMaterials = [
    EquipmentItem(
      id: 'med_syringe',
      name: 'Used Syringe',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.material,
      scrapValue: 1,
      description: 'Medical salvage used in Medbay Medkit synthesis.',
    ),
    EquipmentItem(
      id: 'med_herb',
      name: 'Irradiated Herb',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.material,
      scrapValue: 2,
      description: 'Medicinal flora used in Medbay Medkit synthesis.',
    ),
    EquipmentItem(
      id: 'chem_expired',
      name: 'Expired Chemicals',
      type: ItemType.consumable,
      consumableEffect: ConsumableEffect.material,
      scrapValue: 3,
      description: 'Pre-war reagents used in Medbay Medkit synthesis.',
    ),
  ];

  static const EquipmentItem burialCloth = EquipmentItem(
    id: 'mat_burial_cloth',
    name: 'Burial Cloth',
    type: ItemType.consumable,
    consumableEffect: ConsumableEffect.material,
    scrapValue: 4,
    description:
        'Clean linen shroud required by Vault Regs to wrap fallen scouts.',
  );

  static const List<EquipmentItem> foods = [
    EquipmentItem(
      id: 'f_purified_water',
      name: 'Purified Water',
      type: ItemType.consumable,
      minStat: 15,
      maxStat: 0,
      consumableEffect: ConsumableEffect.food,
      scrapValue: 2,
      description: 'Clean, cold, and zero glow. Restores +15 HP out of combat.',
    ),
    EquipmentItem(
      id: 'f_dog_food',
      name: 'Canned Dog Food',
      type: ItemType.consumable,
      minStat: 12,
      maxStat: 0,
      consumableEffect: ConsumableEffect.food,
      scrapValue: 1,
      description:
          'Tastes better than it smells. Restores +12 HP out of combat.',
    ),
    EquipmentItem(
      id: 'f_rad_radish',
      name: 'Rad-Radish',
      type: ItemType.consumable,
      minStat: 18,
      maxStat: 25,
      consumableEffect: ConsumableEffect.food,
      scrapValue: 1,
      description: 'Spicy & glowing. +18 HP, 25% rad-burn risk.',
    ),
    EquipmentItem(
      id: 'f_dirty_water',
      name: 'Dirty Water',
      type: ItemType.consumable,
      minStat: 16,
      maxStat: 35,
      consumableEffect: ConsumableEffect.food,
      scrapValue: 1,
      description: 'Rust and regret. +16 HP, 35% sickness risk.',
    ),
    EquipmentItem(
      id: 'f_spoiled_meat',
      name: 'Spoiled Canned Meat',
      type: ItemType.consumable,
      minStat: 25,
      maxStat: 40,
      consumableEffect: ConsumableEffect.food,
      scrapValue: 1,
      description: 'Questionable vintage. +25 HP, 40% food poisoning risk.',
    ),
  ];
}
