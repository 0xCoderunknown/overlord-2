import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../core/pixel_theme.dart';
import '../../data/game_database.dart';
import '../../domain/models.dart';
import '../../engine/bunker_manager.dart';
import '../screens/expedition_screen.dart';
import '../widgets/terminal/terminal_button.dart';
import 'widgets/mission_contract_widgets.dart';
import 'widgets/mission_loadout_bar.dart';
import 'widgets/overseer_widgets.dart';
import 'widgets/scout_deploy_widgets.dart';

class MissionScreen extends StatefulWidget {
  final BunkerManager bunkerManager;
  final ExpeditionContract? initialContract;

  const MissionScreen({
    super.key,
    required this.bunkerManager,
    this.initialContract,
  });

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  ExpeditionContract? _selectedContract;
  int _packedStimpaks = 0;
  int _packedPsychos = 0;
  int _packedVodkas = 0;
  int _packedKeys = 0;
  int _packedLockpicks = 0;

  @override
  void initState() {
    super.initState();
    _selectedContract = widget.initialContract;
    _resetLoadoutFor(_selectedContract);
  }

  void _resetLoadoutFor(ExpeditionContract? contract) {
    if (contract == null) return;
    _packedStimpaks = 0;
    _packedPsychos = 0;
    _packedVodkas = 0;
    _packedKeys = 0;
    _packedLockpicks = 0;
  }

  Color _hazardColor(int level) => MissionContractBoard.hazardColor(level);

  @override
  Widget build(BuildContext context) {
    final isStep2 = _selectedContract != null;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: BunkerAppBar(
        title: isStep2 ? 'SELECT SCOUT TO DEPLOY' : 'QUEST BOARD',
        leading: isStep2 && widget.initialContract == null
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.green),
                onPressed: () => setState(() => _selectedContract = null),
              )
            : null,
      ),
      body: SafeArea(
        left: false,
        right: false,
        child: isStep2
            ? _buildCharacterStep()
            : MissionContractBoard(
                bunkerManager: widget.bunkerManager,
                onSelectContract: (contract) => setState(() {
                  _selectedContract = contract;
                  _resetLoadoutFor(contract);
                }),
              ),
      ),
    );
  }

  Widget _buildCharacterStep() {
    final bunker = widget.bunkerManager;
    final contract = _selectedContract!;
    var selected = bunker.selectedStarter;
    if (bunker.hasAnyAvailableScout &&
        (!bunker.isStarterUnlocked(selected) ||
            !bunker.statsFor(selected.id).isAvailable)) {
      selected = GameDatabase.starters.firstWhere(
        (s) => bunker.isStarterUnlocked(s) && bunker.statsFor(s.id).isAvailable,
      );
    }
    final isLandscape = MediaQuery.sizeOf(context).width >= 600;

    if (isLandscape) {
      final selectedStats = bunker.statsFor(selected.id);
      return Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Pane: 5 Compact Scout Selector Rows (zero scroll)
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int idx = 0; idx < GameDatabase.starters.length; idx++) ...[
                    if (idx > 0) const SizedBox(height: 6),
                    Expanded(
                      child: LandscapeScoutRow(
                        bunker: bunker,
                        starter: GameDatabase.starters[idx],
                        onTap: () => setState(
                          () => bunker.selectStarter(
                            GameDatabase.starters[idx].id,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Right Pane: Target + Selected Scout Dossier + Deploy CTA
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    color: AppTheme.bgBlack,
                    child: Text(
                      'TARGET: ${MissionContractBoard.hazardLabel(contract.hazardLevel)} ${'★' * contract.hazardLevel} • ${contract.title}',
                      style: AppTheme.retroText(
                        color: _hazardColor(contract.hazardLevel),
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.bgBlack,
                        border: Border.all(
                          color: bunker.hasAnyAvailableScout
                              ? PixelTheme.borderPixel
                              : PixelTheme.warningAmber,
                        ),
                      ),
                      child: bunker.hasAnyAvailableScout
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: SelectedScoutDossier(
                                selected: selected,
                                stats: selectedStats,
                              ),
                            )
                          : Center(
                              child: Text(
                                'ALL SCOUTS DEAD OR RECOVERING.\nVAULT INTERN (70 HP, CRUDE PIPE PISTOL) STANDING BY.',
                                style: AppTheme.retroText(
                                  color: PixelTheme.warningAmber,
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  MissionLoadoutBar(
                    bunker: bunker,
                    packedStimpaks: _packedStimpaks,
                    packedPsychos: _packedPsychos,
                    packedVodkas: _packedVodkas,
                    packedKeys: _packedKeys,
                    packedLockpicks: _packedLockpicks,
                    onStimpaksChanged: (v) =>
                        setState(() => _packedStimpaks = v),
                    onPsychosChanged: (v) =>
                        setState(() => _packedPsychos = v),
                    onVodkasChanged: (v) =>
                        setState(() => _packedVodkas = v),
                    onKeysChanged: (v) => setState(() => _packedKeys = v),
                    onLockpicksChanged: (v) =>
                        setState(() => _packedLockpicks = v),
                  ),
                  const SizedBox(height: 6),
                  TerminalButton(
                    text: bunker.hasAnyAvailableScout
                        ? '>> DEPLOY ${selected.name.toUpperCase()} <<'
                        : '>> DEPLOY VAULT INTERN <<',
                    borderColor: PixelTheme.neonGreen,
                    textColor: PixelTheme.roomVoid,
                    backgroundColor: PixelTheme.neonGreen,
                    padding: 11,
                    onPressed: () => _launchExpedition(bunker, contract),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            color: AppTheme.bgBlack,
            child: Text(
              'TARGET: ${contract.title} (${contract.minFloors}-${contract.maxFloors} FLOORS)',
              style: AppTheme.retroText(
                color: _hazardColor(contract.hazardLevel),
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.80,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: GameDatabase.starters.length,
              itemBuilder: (context, idx) {
                final starter = GameDatabase.starters[idx];
                return PortraitScoutTile(
                  bunker: bunker,
                  starter: starter,
                  onTap: () => setState(() => bunker.selectStarter(starter.id)),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            color: AppTheme.bgBlack,
            child: Column(
              children: [
                Text(
                  bunker.hasAnyAvailableScout
                      ? '${selected.name.toUpperCase()} (${bunker.statsFor(selected.id).displayHp(selected.maxHp)}/${selected.maxHp} HP) • ${selected.weapon.name} & ${selected.armor.name}'
                      : 'ALL SCOUTS DEAD/RECOVERING — VAULT INTERN (70 HP) READY',
                  style: AppTheme.retroText(
                    color: bunker.hasAnyAvailableScout
                        ? PixelTheme.textLight
                        : PixelTheme.warningAmber,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (bunker.hasAnyAvailableScout) ...[
                  const SizedBox(height: 4),
                  Text(
                    'LVL ${bunker.statsFor(selected.id).level} • ${bunker.statsFor(selected.id).runs} RUNS • ${bunker.statsFor(selected.id).kills} KILLS',
                    style: AppTheme.retroText(
                      color: PixelTheme.elevatorCyan,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          MissionLoadoutBar(
            bunker: bunker,
            packedStimpaks: _packedStimpaks,
            packedPsychos: _packedPsychos,
            packedVodkas: _packedVodkas,
            packedKeys: _packedKeys,
            packedLockpicks: _packedLockpicks,
            onStimpaksChanged: (v) => setState(() => _packedStimpaks = v),
            onPsychosChanged: (v) => setState(() => _packedPsychos = v),
            onVodkasChanged: (v) => setState(() => _packedVodkas = v),
            onKeysChanged: (v) => setState(() => _packedKeys = v),
            onLockpicksChanged: (v) => setState(() => _packedLockpicks = v),
          ),
          const SizedBox(height: 8),
          TerminalButton(
            text: bunker.hasAnyAvailableScout
                ? '>> DEPLOY ${selected.name.toUpperCase()} <<'
                : '>> DEPLOY VAULT INTERN <<',
            borderColor: PixelTheme.neonGreen,
            textColor: PixelTheme.roomVoid,
            backgroundColor: PixelTheme.neonGreen,
            padding: 12,
            onPressed: () => _launchExpedition(bunker, contract),
          ),
        ],
      ),
    );
  }

  Future<void> _launchExpedition(
    BunkerManager bunker,
    ExpeditionContract contract,
  ) async {
    if (_packedStimpaks == 0) {
      final hasStashMeds = bunker.getStashItemCount('c_medkit') > 0;
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppTheme.bgBlack,
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: PixelTheme.warningAmber, width: 2),
          ),
          title: Text(
            '⚠ 0 STIMPAKS PACKED',
            style: AppTheme.retroText(
              color: PixelTheme.warningAmber,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            hasStashMeds
                ? 'You have Stimpaks in the Vault stash. Deploy without emergency healing?'
                : 'No Stimpaks in stash. Deploy unprotected into T${contract.hazardLevel}?',
            style: AppTheme.retroText(
              color: PixelTheme.textLight,
              fontSize: 10.5,
              height: 1.35,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'BACK',
                style: AppTheme.retroText(
                  color: PixelTheme.textMuted,
                  fontSize: 10,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: PixelTheme.warningAmber,
                shape: const RoundedRectangleBorder(),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'DEPLOY ANYWAY',
                style: AppTheme.retroText(
                  color: PixelTheme.roomVoid,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
      if (proceed != true || !mounted) return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExpeditionScreen(
          bunkerManager: bunker,
          contract: contract,
          packedStimpaks: _packedStimpaks,
          packedPsychos: _packedPsychos,
          packedVodkas: _packedVodkas,
          packedKeys: _packedKeys,
          packedLockpicks: _packedLockpicks,
        ),
      ),
    );
  }
}
