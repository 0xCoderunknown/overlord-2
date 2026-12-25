import 'dart:math';
import 'models.dart';
import 'weapon_visual.dart';

class GameConfig {
  static const int medbayUnlockCost = 10000;
  static const int medbayCraftingTime = 240;
  static const int maxStashQuantity = 25;
  static const int maxLoadoutSlots = 5;
  static const int maxToolSlots = 2;
  static const int maxCaps = 99999;
}

class Item {
  final String id;
  final String name;
  final int value;
  final bool isStackable;
  int quantity;
  final String type;
  final int tier;
  final int? minStat;
  final int? maxStat;
  final String? description;
  final String? imagePath;

  Item({
    required this.id,
    required this.name,
    this.value = 0,
    this.isStackable = false,
    this.quantity = 1,
    this.type = 'misc',
    this.tier = 1,
    this.minStat,
    this.maxStat,
    this.description,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'value': value,
    'isStackable': isStackable,
    'quantity': quantity,
    'type': type,
    'tier': tier,
    'minStat': minStat,
    'maxStat': maxStat,
    'description': description,
    'imagePath': imagePath,
  };

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    id: json['id'] as String,
    name: json['name'] as String,
    value: json['value'] as int? ?? 0,
    isStackable: json['isStackable'] as bool? ?? false,
    quantity: json['quantity'] as int? ?? 1,
    type: json['type'] as String? ?? 'misc',
    tier: json['tier'] as int? ?? 1,
    minStat: json['minStat'] as int?,
    maxStat: json['maxStat'] as int?,
    description: json['description'] as String?,
    imagePath: json['imagePath'] as String?,
  );

  factory Item.fromDatabase(
    Map<String, dynamic> data, {
    int quantity = 1,
    bool generateUniqueId = false,
  }) {
    return Item(
      id: generateUniqueId
          ? "${data['id']}_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000).toString().padLeft(3, '0')}"
          : data['id'],
      name: data['name'],
      type: data['type'] ?? 'misc',
      value: data['value'] ?? 0,
      isStackable: data['isStackable'] ?? false,
      quantity: quantity,
      tier: data['tier'] ?? 1,
      minStat: data['minStat'],
      maxStat: data['maxStat'],
      description: data['description'],
      imagePath: data['imagePath'],
    );
  }

  /// Converter to Overlord 2's EquipmentItem
  EquipmentItem toEquipmentItem() {
    ItemType it;
    if (type == 'weapon') {
      it = ItemType.weapon;
    } else if (type == 'armor') {
      it = ItemType.armor;
    } else {
      it = ItemType.consumable;
    }

    ConsumableEffect? ce;
    if (it == ItemType.consumable) {
      ce = switch (type) {
        'key' => ConsumableEffect.key,
        'lockpick' => ConsumableEffect.lockpick,
        'recon' => ConsumableEffect.recon,
        'psycho' => ConsumableEffect.psycho,
        'vodka' => ConsumableEffect.vodka,
        'buffout' => ConsumableEffect.buffout,
        'stealth' => ConsumableEffect.stealth,
        'food' => ConsumableEffect.food,
        'material' || 'burial' => ConsumableEffect.material,
        _ => switch (id) {
          'c_medkit' => ConsumableEffect.heal,
          'c_key' => ConsumableEffect.key,
          'c_lockpick' => ConsumableEffect.lockpick,
        'c_recon' => ConsumableEffect.recon,
          'c_psycho' => ConsumableEffect.psycho,
          'c_vodka' => ConsumableEffect.vodka,
          'c_buffout' => ConsumableEffect.buffout,
          'c_stealthboy' => ConsumableEffect.stealth,
          _ => null,
        },
      };
    }

    return EquipmentItem(
      id: id,
      name: name,
      type: it,
      minStat: minStat ?? 0,
      maxStat: maxStat ?? minStat ?? 0,
      scrapValue: max(1, value ~/ 10),
      consumableEffect: ce,
      description: description ?? '',
    );
  }

  /// Converter from Overlord 2's EquipmentItem back into Vault Armory Item
  factory Item.fromEquipmentItem(EquipmentItem eq, {int quantity = 1}) {
    final String typeStr;
    final String? img;
    final bool stackable;

    if (eq.isWeapon) {
      typeStr = 'weapon';
      img = WeaponVisualResolver.assetPathFor(eq);
      stackable = false;
    } else if (eq.isArmor) {
      typeStr = 'armor';
      img = eq.maxStat >= 12
          ? 'assets/images/items/vest_2.png'
          : 'assets/images/items/vest.png';
      stackable = false;
    } else if (eq.consumableEffect == ConsumableEffect.material) {
      typeStr = eq.id == 'mat_burial_cloth' ? 'burial' : 'material';
      img = null;
      stackable = true;
    } else if (eq.consumableEffect == ConsumableEffect.food) {
      typeStr = 'food';
      img = 'assets/images/items/can_food.png';
      stackable = true;
    } else if (eq.consumableEffect == ConsumableEffect.psycho) {
      typeStr = 'psycho';
      img = null;
      stackable = true;
    } else if (eq.consumableEffect == ConsumableEffect.vodka) {
      typeStr = 'vodka';
      img = null;
      stackable = true;
    } else if (eq.consumableEffect == ConsumableEffect.buffout) {
      typeStr = 'buffout';
      img = null;
      stackable = true;
    } else if (eq.consumableEffect == ConsumableEffect.stealth) {
      typeStr = 'stealth';
      img = null;
      stackable = true;
    } else if (eq.consumableEffect == ConsumableEffect.key) {
      typeStr = 'key';
      img = null;
      stackable = true;
    } else if (eq.consumableEffect == ConsumableEffect.lockpick) {
      typeStr = 'lockpick';
      img = null;
      stackable = true;
    } else if (eq.consumableEffect == ConsumableEffect.recon) {
      typeStr = 'recon';
      img = null;
      stackable = true;
    } else {
      typeStr = 'consumable';
      img = 'assets/images/items/medkit.png';
      stackable = true;
    }

    final int tierVal;
    if (eq.isWeapon) {
      tierVal = eq.maxStat >= 20 ? 3 : (eq.maxStat >= 12 ? 2 : 1);
    } else if (eq.isArmor) {
      tierVal = eq.maxStat >= 12 ? 3 : (eq.maxStat >= 7 ? 2 : 1);
    } else if (eq.consumableEffect == ConsumableEffect.food) {
      // Food overloads maxStat as poison risk; tier reflects healing value.
      tierVal = eq.minStat >= 35 ? 3 : (eq.minStat >= 20 ? 2 : 1);
    } else if (eq.id == 'mat_burial_cloth') {
      tierVal = 3;
    } else {
      tierVal = eq.scrapValue >= 5 ? 3 : (eq.scrapValue >= 3 ? 2 : 1);
    }

    return Item(
      id: eq.id,
      name: eq.name,
      value: max(10, eq.scrapValue * 10),
      isStackable: stackable,
      quantity: quantity,
      type: typeStr,
      tier: tierVal,
      minStat: eq.minStat,
      maxStat: eq.maxStat,
      description: eq.description,
      imagePath: img,
    );
  }
}

class VaultFacility {
  final String id;
  bool isUnlocked;
  bool isCrafting;
  int minutesRemaining;
  bool outputReady;

  VaultFacility({
    required this.id,
    this.isUnlocked = false,
    this.isCrafting = false,
    this.minutesRemaining = 0,
    this.outputReady = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'isUnlocked': isUnlocked,
    'isCrafting': isCrafting,
    'minutesRemaining': minutesRemaining,
    'outputReady': outputReady,
  };

  factory VaultFacility.fromJson(Map<String, dynamic> json) => VaultFacility(
    id: json['id'] as String,
    isUnlocked: json['isUnlocked'] as bool? ?? false,
    isCrafting: json['isCrafting'] as bool? ?? false,
    minutesRemaining: json['minutesRemaining'] as int? ?? 0,
    outputReady: json['outputReady'] as bool? ?? false,
  );
}

