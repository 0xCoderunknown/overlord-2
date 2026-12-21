part of 'bunker_manager.dart';

/// Workshop recipe & Caps vendor definitions for Vault Bunker 42.
class WorkshopRecipe {
  final String itemId;
  final String label;
  final String effectText;
  final int capsCost;
  final int scrapCost;
  final String? materialId;
  final String? materialLabel;

  const WorkshopRecipe({
    required this.itemId,
    required this.label,
    required this.effectText,
    required this.capsCost,
    required this.scrapCost,
    this.materialId,
    this.materialLabel,
  });
}

extension BunkerWorkshopExtension on BunkerManager {
  static const List<WorkshopRecipe> recipes = [
    WorkshopRecipe(
      itemId: 'c_lockpick',
      label: 'Makeshift Lockpick',
      effectText: 'Opens locked doors & safes (60% chance)',
      capsCost: 25,
      scrapCost: 4,
    ),
    WorkshopRecipe(
      itemId: 'c_key',
      label: 'Master Key',
      effectText: 'Opens locked doors & safes (100% guaranteed)',
      capsCost: 75,
      scrapCost: 10,
    ),
    WorkshopRecipe(
      itemId: 'c_medkit',
      label: 'Stimpak',
      effectText: 'Heals 50% max HP anytime below full',
      capsCost: 120,
      scrapCost: 6,
      materialId: 'med_syringe',
      materialLabel: 'Used Syringe',
    ),
    WorkshopRecipe(
      itemId: 'c_vodka',
      label: 'Wasteland Vodka',
      effectText: '-30% damage taken & food-safe (3 rooms)',
      capsCost: 85,
      scrapCost: 6,
      materialId: 'med_herb',
      materialLabel: 'Irradiated Herb',
    ),
    WorkshopRecipe(
      itemId: 'c_psycho',
      label: 'Combat Psycho',
      effectText: '+30% damage for 3 rooms (addiction risk)',
      capsCost: 95,
      scrapCost: 8,
      materialId: 'chem_expired',
      materialLabel: 'Expired Chemicals',
    ),
  ];

  bool _addConsumableToStash(String itemId, {int qty = 1}) {
    final matches = GameDatabase.consumables.where((c) => c.id == itemId);
    if (matches.isEmpty) return false;
    final current = getStashItemCount(itemId);
    if (current >= GameConfig.maxStashQuantity) return false;
    addItemToStash(Item.fromEquipmentItem(matches.first, quantity: qty));
    return true;
  }

  /// Buys 1 supply or lock-breaching tool with Caps (instant, no gamble).
  bool buySupply(String itemId) {
    final recipe = recipes.where((r) => r.itemId == itemId).firstOrNull;
    if (recipe == null) return false;
    if (caps < recipe.capsCost) return false;
    if (getStashItemCount(itemId) >= GameConfig.maxStashQuantity) return false;

    caps -= recipe.capsCost;
    _addConsumableToStash(itemId);
    lastDebrief = 'BOUGHT 1× ${recipe.label} (-${recipe.capsCost} CAPS).';
    notifyListeners();
    return true;
  }

  /// Crafts 1 supply or lock-breaching tool using universal Scrap (+ optional material).
  bool craftSupply(String itemId) {
    final recipe = recipes.where((r) => r.itemId == itemId).firstOrNull;
    if (recipe == null) return false;
    if (scrap < recipe.scrapCost) return false;
    if (recipe.materialId != null && getStashItemCount(recipe.materialId!) < 1) {
      return false;
    }
    if (getStashItemCount(itemId) >= GameConfig.maxStashQuantity) return false;

    scrap -= recipe.scrapCost;
    if (recipe.materialId != null) {
      _consumeStashItem(recipe.materialId!, 1);
    }
    _addConsumableToStash(itemId);
    lastDebrief = 'CRAFTED 1× ${recipe.label} (-${recipe.scrapCost} SCRAP).';
    notifyListeners();
    return true;
  }
}
