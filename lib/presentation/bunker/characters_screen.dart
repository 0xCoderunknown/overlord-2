import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../core/pixel_theme.dart';
import '../../data/game_database.dart';
import '../../domain/models.dart';
import '../../engine/bunker_manager.dart';
import '../widgets/room/sprite_catalog.dart';
import '../widgets/terminal/terminal_container.dart';
import 'widgets/overseer_widgets.dart';

/// Vault 42 Roster Codex with **SCOUTS | ENEMIES** tabs.
class CharactersScreen extends StatefulWidget {
  final BunkerManager bunkerManager;

  const CharactersScreen({super.key, required this.bunkerManager});

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  bool _showScouts = true;

  BunkerManager get bunkerManager => widget.bunkerManager;

  List<Enemy> _allEnemies() => [
        ...GameDatabase.getTier1Enemies(),
        ...GameDatabase.getTier2Enemies(),
        ...GameDatabase.getTier3Enemies(),
        ...GameDatabase.getApexBosses(),
      ];

  void _showEnemyDetail(BuildContext context, Enemy enemy) {
    final spec = SpriteCatalog.forEnemy(enemy);
    final accent = enemy.isBoss ? PixelTheme.alertRed : PixelTheme.warningAmber;
    showDialog(
      context: context,
      builder: (ctx) => Center(
        child: Material(
          color: AppTheme.transparent,
          child: TerminalContainer(
            width: 340,
            padding: const EdgeInsets.all(18),
            borderColor: accent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppTheme.bgBlack,
                        border: Border.all(color: accent),
                      ),
                      child: Image.asset(
                        spec.assetPath,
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
                            enemy.name.toUpperCase(),
                            style: AppTheme.retroText(
                              color: accent,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${enemy.isBoss ? "APEX BOSS • " : ""}${enemy.maxHp} HP • ${enemy.minDamage}-${enemy.maxDamage} DMG',
                            style: AppTheme.retroText(
                              color: PixelTheme.elevatorCyan,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  enemy.description.isNotEmpty
                      ? enemy.description
                      : 'Hostile wasteland target.',
                  style: AppTheme.retroText(
                    color: AppTheme.white,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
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

  Widget _tabBtn(String label, bool selected, Color accent, VoidCallback onTap) {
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

  void _showCharacterDetail(BuildContext context, ScoutStarter starter) {
    final unlocked = bunkerManager.isStarterUnlocked(starter);
    final challenge = starter.unlockChallengeId == null
        ? null
        : GameDatabase.challenges.firstWhere(
            (c) => c.id == starter.unlockChallengeId,
          );
    final progress = challenge != null
        ? bunkerManager.getChallengeProgress(challenge)
        : 0;
    final stats = bunkerManager.statsFor(starter.id);

    showDialog(
      context: context,
      builder: (ctx) => Center(
        child: Material(
          color: AppTheme.transparent,
          child: TerminalContainer(
            width: 340,
            padding: const EdgeInsets.all(18),
            borderColor: unlocked ? PixelTheme.neonGreen : PixelTheme.alertRed,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppTheme.bgBlack,
                        border: Border.all(
                          color: unlocked
                              ? PixelTheme.neonGreen
                              : PixelTheme.borderPixel,
                        ),
                      ),
                      child: ColorFiltered(
                        colorFilter: unlocked
                            ? const ColorFilter.mode(
                                Colors.transparent,
                                BlendMode.dst,
                              )
                            : const ColorFilter.mode(
                                Colors.black87,
                                BlendMode.srcATop,
                              ),
                        child: Image.asset(
                          starter.portraitAsset,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            starter.name.toUpperCase(),
                            style: AppTheme.retroText(
                              color: unlocked
                                  ? PixelTheme.neonGreen
                                  : PixelTheme.alertRed,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${starter.title.toUpperCase()} • ${stats.displayHp(starter.maxHp)}/${starter.maxHp} HP',
                            style: AppTheme.retroText(
                              color: PixelTheme.elevatorCyan,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  starter.bio,
                  style: AppTheme.retroText(
                    color: AppTheme.white,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  color: PixelTheme.roomUnrevealed,
                  child: Text(
                    stats.isAvailable
                        ? 'LVL ${stats.level}  •  RUNS ${stats.runs}  •  KILLS ${stats.kills}'
                        : (stats.condition == ScoutCondition.dead
                              ? 'LVL ${stats.level}  •  ${stats.isBuried ? 'DEAD (BURIED)' : 'DEAD (IN MEDBAY)'}  •  KILLS ${stats.kills}'
                              : 'LVL ${stats.level}  •  ${stats.condition.name.toUpperCase()} (${stats.recoveryRunsLeft}R)  •  KILLS ${stats.kills}'),
                    style: AppTheme.retroText(
                      color: stats.isAvailable
                          ? PixelTheme.neonGreen
                          : (stats.condition == ScoutCondition.dead
                                ? PixelTheme.alertRed
                                : PixelTheme.warningAmber),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  color: AppTheme.bgBlack,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STARTER WPN: ${starter.weapon.name} (${starter.weapon.statDescription})',
                        style: AppTheme.retroText(
                          color: PixelTheme.chestGold,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'STARTER ARM: ${starter.armor.name} (${starter.armor.statDescription})',
                        style: AppTheme.retroText(
                          color: PixelTheme.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!unlocked && challenge != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'LOCKED: ${challenge.description} ($progress/${challenge.targetCount})',
                    style: AppTheme.retroText(
                      color: PixelTheme.warningAmber,
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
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

  @override
  Widget build(BuildContext context) {
    final enemies = _allEnemies();
    final cols = MediaQuery.sizeOf(context).width >= 600 ? 5 : 3;
    final ratio = MediaQuery.sizeOf(context).width >= 600 ? 0.95 : 0.82;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: const BunkerAppBar(title: 'ROSTER & BESTIARY'),
      body: SafeArea(
        left: false,
        right: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Row(
                children: [
                  _tabBtn(
                    'SCOUTS (${GameDatabase.starters.length})',
                    _showScouts,
                    PixelTheme.neonGreen,
                    () => setState(() => _showScouts = true),
                  ),
                  const SizedBox(width: 8),
                  _tabBtn(
                    'ENEMIES (${enemies.length})',
                    !_showScouts,
                    PixelTheme.alertRed,
                    () => setState(() => _showScouts = false),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _showScouts
                  ? GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        childAspectRatio: ratio,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: GameDatabase.starters.length,
                      itemBuilder: (context, index) {
                        final starter = GameDatabase.starters[index];
                        final unlocked =
                            bunkerManager.isStarterUnlocked(starter);
                        final stats = bunkerManager.statsFor(starter.id);
                        final borderColor = unlocked
                            ? PixelTheme.textMuted
                            : PixelTheme.borderPixel;

                        return InkWell(
                          onTap: () => _showCharacterDetail(context, starter),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.bgBlack,
                              border: Border.all(
                                color: borderColor,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: ColorFiltered(
                                      colorFilter: unlocked
                                          ? const ColorFilter.mode(
                                              Colors.transparent,
                                              BlendMode.dst,
                                            )
                                          : const ColorFilter.mode(
                                              Colors.black87,
                                              BlendMode.srcATop,
                                            ),
                                      child: Image.asset(
                                        starter.portraitAsset,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.none,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                    horizontal: 4,
                                  ),
                                  color: PixelTheme.roomUnrevealed,
                                  child: Text(
                                    !unlocked
                                        ? '${starter.name} 🔒'
                                        : (!stats.isAvailable
                                            ? '${starter.name} • ${stats.condition.name.toUpperCase()}'
                                            : '${starter.name} • L${stats.level}'),
                                    style: AppTheme.retroText(
                                      fontSize: 10,
                                      color: !unlocked
                                          ? AppTheme.grey
                                          : (!stats.isAvailable
                                              ? PixelTheme.warningAmber
                                              : AppTheme.white),
                                    ),
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        childAspectRatio: ratio,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: enemies.length,
                      itemBuilder: (context, index) {
                        final enemy = enemies[index];
                        final spec = SpriteCatalog.forEnemy(enemy);
                        final accent = enemy.isBoss
                            ? PixelTheme.alertRed
                            : PixelTheme.warningAmber;
                        return InkWell(
                          onTap: () => _showEnemyDetail(context, enemy),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.bgBlack,
                              border: Border.all(color: accent, width: 1.5),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Image.asset(
                                      spec.assetPath,
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.none,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                    horizontal: 4,
                                  ),
                                  color: PixelTheme.roomUnrevealed,
                                  child: Text(
                                    enemy.isBoss
                                        ? '★ ${enemy.name}'
                                        : enemy.name,
                                    style: AppTheme.retroText(
                                      fontSize: 9.5,
                                      color: enemy.isBoss
                                          ? PixelTheme.alertRed
                                          : AppTheme.white,
                                    ),
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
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
