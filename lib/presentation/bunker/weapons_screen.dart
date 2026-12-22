import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../core/pixel_theme.dart';
import '../../data/game_database.dart';
import '../../domain/models.dart';
import '../../domain/vault_models.dart';
import '../../engine/bunker_manager.dart';
import '../widgets/terminal/terminal_container.dart';
import 'widgets/overseer_widgets.dart';

/// Vault 42 Armory Codex with **WEAPONS | ARMOR** tabs.
class WeaponsScreen extends StatefulWidget {
  final BunkerManager bunkerManager;

  const WeaponsScreen({super.key, required this.bunkerManager});

  @override
  State<WeaponsScreen> createState() => _WeaponsScreenState();
}

class _WeaponsScreenState extends State<WeaponsScreen> {
  bool _showWeapons = true;

  List<({EquipmentItem item, int tier, String? challengeId})> _allWeapons() {
    return [
      ...GameDatabase.getWeaponsByTier(1).map(
        (w) => (item: w, tier: 1, challengeId: null),
      ),
      ...GameDatabase.getWeaponsByTier(2).map(
        (w) => (item: w, tier: 2, challengeId: null),
      ),
      (
        item: GameDatabase.nailStuddedBat,
        tier: 2,
        challengeId: 'unlock_bat',
      ),
      ...GameDatabase.getWeaponsByTier(3, unlockedIds: const {}).map(
        (w) => (item: w, tier: 3, challengeId: null),
      ),
      ...GameDatabase.getWeaponsByTier(
        3,
        unlockedIds: const {'unlock_sparky'},
      )
          .where((w) => w.id == 'w_plasma_torch')
          .map((w) => (item: w, tier: 3, challengeId: 'unlock_sparky')),
    ];
  }

  List<({EquipmentItem item, int tier, String? challengeId})> _allArmors() {
    return [
      for (int t = 1; t <= 3; t++)
        ...GameDatabase.getArmorsByTier(t).map(
          (a) => (item: a, tier: t, challengeId: null),
        ),
    ];
  }

  void _showDetail(
    BuildContext context,
    EquipmentItem item,
    int tier,
    String? challengeId,
  ) {
    final unlocked = challengeId == null ||
        widget.bunkerManager.unlockedIds.contains(challengeId);
    final vaultItem = Item.fromEquipmentItem(item);
    final tierColor = AppTheme.tierColor(tier);
    final challenge = challengeId == null
        ? null
        : GameDatabase.challenges.firstWhere((c) => c.id == challengeId);
    final fallbackImg =
        item.isArmor ? 'assets/images/items/vest.png' : 'assets/images/items/pistol.png';

    showDialog(
      context: context,
      builder: (ctx) => Center(
        child: Material(
          color: AppTheme.transparent,
          child: TerminalContainer(
            width: 340,
            padding: const EdgeInsets.all(18),
            borderColor: unlocked ? tierColor : PixelTheme.alertRed,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      color: AppTheme.bgBlack,
                      child: Image.asset(
                        vaultItem.imagePath ?? fallbackImg,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name.toUpperCase(),
                            style: AppTheme.retroText(
                              color: tierColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'TIER $tier • ${item.statDescription}',
                            style: AppTheme.retroText(
                              color: PixelTheme.neonGreen,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  item.description,
                  style: AppTheme.retroText(
                    color: AppTheme.white,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  unlocked
                      ? 'STATUS: IN RANDOM CHEST / SCRAP DROP POOL'
                      : 'LOCKED: ${challenge?.description ?? "Complete challenge"}',
                  style: AppTheme.retroText(
                    color: unlocked
                        ? PixelTheme.elevatorCyan
                        : PixelTheme.warningAmber,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    '[ CLOSE ]',
                    style: AppTheme.retroText(
                      color: AppTheme.green,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String label, bool selected, Color accent, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.16) : AppTheme.bgBlack,
            border: Border.all(
              color: selected ? accent : PixelTheme.borderPixel,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.retroText(
              color: selected ? accent : PixelTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _showWeapons ? _allWeapons() : _allArmors();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: const BunkerAppBar(
        title: 'ARMORY CODEX',
        titleColor: PixelTheme.chestGold,
      ),
      body: SafeArea(
        left: false,
        right: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Row(
                children: [
                  _tabButton(
                    'WEAPONS (${_allWeapons().length})',
                    _showWeapons,
                    PixelTheme.chestGold,
                    () => setState(() => _showWeapons = true),
                  ),
                  const SizedBox(width: 8),
                  _tabButton(
                    'ARMOR (${_allArmors().length})',
                    !_showWeapons,
                    PixelTheme.elevatorCyan,
                    () => setState(() => _showWeapons = false),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(14),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                      MediaQuery.sizeOf(context).width >= 600 ? 5 : 3,
                  childAspectRatio:
                      MediaQuery.sizeOf(context).width >= 600 ? 0.95 : 0.82,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final unlocked = entry.challengeId == null ||
                      widget.bunkerManager.unlockedIds
                          .contains(entry.challengeId);
                  final vaultItem = Item.fromEquipmentItem(entry.item);
                  final color = unlocked
                      ? AppTheme.tierColor(entry.tier)
                      : PixelTheme.borderPixel;
                  final fallbackImg = entry.item.isArmor
                      ? 'assets/images/items/vest.png'
                      : 'assets/images/items/pistol.png';

                  return InkWell(
                    onTap: () => _showDetail(
                      context,
                      entry.item,
                      entry.tier,
                      entry.challengeId,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.bgBlack,
                        border: Border.all(color: color, width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: ColorFiltered(
                                colorFilter: unlocked
                                    ? const ColorFilter.mode(
                                        Colors.transparent,
                                        BlendMode.multiply,
                                      )
                                    : const ColorFilter.mode(
                                        Colors.black54,
                                        BlendMode.srcATop,
                                      ),
                                child: Image.asset(
                                  vaultItem.imagePath ?? fallbackImg,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.none,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  unlocked ? entry.item.name : 'LOCKED 🔒',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.retroText(
                                    color: unlocked ? color : AppTheme.grey,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'T${entry.tier} • ${entry.item.statDescription}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.retroText(
                                    color: PixelTheme.textMuted,
                                    fontSize: 8.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
