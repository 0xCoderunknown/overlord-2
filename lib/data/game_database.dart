import '../domain/models.dart';
import 'enemies_data.dart';
import 'items_data.dart';
import 'world_data.dart';

/// Unified static dataset facade for Overlord 2.
class GameDatabase {
  GameDatabase._();

  // Bestiary
  static List<Enemy> getTier1Enemies() => EnemiesData.getTier1Enemies();
  static List<Enemy> getTier2Enemies() => EnemiesData.getTier2Enemies();
  static List<Enemy> getTier3Enemies() => EnemiesData.getTier3Enemies();
  static List<Enemy> getApexBosses() => EnemiesData.getApexBosses();

  // Gear & Supplies
  static const EquipmentItem nailStuddedBat = ItemsData.nailStuddedBat;

  static List<EquipmentItem> getWeaponsByTier(
    int tier, {
    Set<String> unlockedIds = const {},
  }) =>
      ItemsData.getWeaponsByTier(tier, unlockedIds: unlockedIds);

  static List<EquipmentItem> getArmorsByTier(int tier) =>
      ItemsData.getArmorsByTier(tier);

  static const List<EquipmentItem> consumables = ItemsData.consumables;
  static const List<MysteryMixDef> mysteryMixes = ItemsData.mysteryMixes;
  static const List<EquipmentItem> craftingMaterials =
      ItemsData.craftingMaterials;
  static const EquipmentItem burialCloth = ItemsData.burialCloth;
  static const List<EquipmentItem> foods = ItemsData.foods;

  /// Canonical item lookup across consumables, crafting materials, foods,
  /// and all weapon/armor tiers.
  static EquipmentItem? findItemById(String id) {
    if (id == burialCloth.id) return burialCloth;
    for (final list in [
      consumables,
      craftingMaterials,
      foods,
      for (int t = 1; t <= 3; t++)
        getWeaponsByTier(t, unlockedIds: const {'unlock_bat', 'unlock_sparky'}),
      for (int t = 1; t <= 3; t++) getArmorsByTier(t),
    ]) {
      for (final eq in list) {
        if (eq.id == id) return eq;
      }
    }
    return null;
  }

  // World & Progression
  static const List<ChallengeDef> challenges = WorldData.challenges;
  static const List<ScoutStarter> starters = WorldData.starters;
  static const List<ExpeditionContract> contracts = WorldData.contracts;
  static const List<String> emptyRoomLore = WorldData.emptyRoomLore;

  static List<String> getIndoorLorePool(
    RoomType type, {
    bool isHaunted = false,
  }) =>
      WorldData.getIndoorLorePool(type, isHaunted: isHaunted);
}
