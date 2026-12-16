import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../core/pixel_theme.dart';
import '../../data/game_database.dart';
import '../../domain/models.dart';
import '../../engine/bunker_manager.dart';
import '../screens/expedition_screen.dart';
import '../widgets/terminal/terminal_button.dart';
import 'widgets/mission_contract_widgets.dart';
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

  @override
  void initState() {
    super.initState();
    _selectedContract = widget.initialContract;
    _resetLoadoutFor(_selectedContract);
  }

  void _resetLoadoutFor(ExpeditionContract? contract) {
    if (contract == null) return;
    final availableMeds = widget.bunkerManager.getStashItemCount('c_medkit');
    _packedStimpaks = contract.hazardLevel >= 3
        ? (availableMeds >= 2 ? 2 : availableMeds)
        : (availableMeds >= 1 ? 1 : 0);
    _packedPsychos = 0;
    _packedVodkas = 0;
  }

  int get _totalPacked => _packedStimpaks + _packedPsychos + _packedVodkas;

  Color _hazardColor(int level) {
    if (level >= 3) return AppTheme.alertRed;
    if (level == 2) return AppTheme.orangeAccent;
    return PixelTheme.neonGreen;
  }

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
      bunker.selectedStarterId = selected.id;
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
                      'TARGET: T${contract.hazardLevel} ${'★' * contract.hazardLevel} • ${contract.title}',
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
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.bgBlack,
                        border: Border.all(
                          color: bunker.hasAnyAvailableScout
                              ? PixelTheme.borderPixel
                              : PixelTheme.warningAmber,
                        ),
                      ),
                      child: bunker.hasAnyAvailableScout
                          ? SelectedScoutDossier(
                              selected: selected,
                              stats: selectedStats,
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
                  _buildLoadoutBar(bunker),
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
              itemBuilder: (context, idx) =>
                  _buildScoutTile(bunker, GameDatabase.starters[idx]),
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
                      ? '${selected.name.toUpperCase()} (${selected.maxHp} HP) • ${selected.weapon.name} & ${selected.armor.name}'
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

  Widget _buildLoadoutBar(BunkerManager bunker) {
    final stimStock = bunker.getStashItemCount('c_medkit');
    final psyStock = bunker.getStashItemCount('c_psycho');
    final vodStock = bunker.getStashItemCount('c_vodka');
    final canAddMore = _totalPacked < 5;

    Widget slotControl(
      String label,
      int count,
      int stock,
      Color color,
      VoidCallback onDec,
      VoidCallback onInc,
    ) {
      final canDec = count > 0;
      final canInc = canAddMore && count < stock;
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppTheme.bgBlack,
            border: Border.all(
              color: count > 0 ? color : PixelTheme.borderPixel,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: AppTheme.retroText(
                      color: color,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'STK:$stock',
                    style: AppTheme.retroText(
                      color: PixelTheme.textMuted,
                      fontSize: 8.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: canDec ? onDec : null,
                      child: Container(
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: PixelTheme.roomUnrevealed,
                          border: Border.all(
                            color: canDec
                                ? PixelTheme.textMuted
                                : PixelTheme.borderPixel,
                          ),
                        ),
                        child: Text(
                          '-',
                          style: AppTheme.retroText(
                            color: canDec
                                ? AppTheme.white
                                : PixelTheme.borderPixel,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(
                          color: count > 0 ? color : PixelTheme.borderPixel,
                        ),
                      ),
                    ),
                    child: Text(
                      '$count',
                      style: AppTheme.retroText(
                        color: count > 0 ? color : PixelTheme.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: canInc ? onInc : null,
                      child: Container(
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: PixelTheme.roomUnrevealed,
                          border: Border.all(
                            color: canInc
                                ? PixelTheme.neonGreen
                                : PixelTheme.borderPixel,
                          ),
                        ),
                        child: Text(
                          '+',
                          style: AppTheme.retroText(
                            color: canInc
                                ? PixelTheme.neonGreen
                                : PixelTheme.borderPixel,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PACKED SUPPLIES (LOST IF QUIT/DEAD)',
              style: AppTheme.retroText(
                color: PixelTheme.warningAmber,
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '$_totalPacked / 5',
              style: AppTheme.retroText(
                color: _totalPacked == 5
                    ? PixelTheme.neonGreen
                    : PixelTheme.elevatorCyan,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            slotControl(
              'STIM',
              _packedStimpaks,
              stimStock,
              PixelTheme.neonGreen,
              () => setState(() => _packedStimpaks--),
              () => setState(() => _packedStimpaks++),
            ),
            const SizedBox(width: 6),
            slotControl(
              'PSY',
              _packedPsychos,
              psyStock,
              PixelTheme.alertRed,
              () => setState(() => _packedPsychos--),
              () => setState(() => _packedPsychos++),
            ),
            const SizedBox(width: 6),
            slotControl(
              'VOD',
              _packedVodkas,
              vodStock,
              PixelTheme.elevatorCyan,
              () => setState(() => _packedVodkas--),
              () => setState(() => _packedVodkas++),
            ),
          ],
        ),
      ],
    );
  }

  void _launchExpedition(BunkerManager bunker, ExpeditionContract contract) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExpeditionScreen(
          bunkerManager: bunker,
          contract: contract,
          packedStimpaks: _packedStimpaks,
          packedPsychos: _packedPsychos,
          packedVodkas: _packedVodkas,
        ),
      ),
    );
  }

  Widget _buildScoutTile(BunkerManager bunker, ScoutStarter starter) {
    final unlocked = bunker.isStarterUnlocked(starter);
    final stats = bunker.statsFor(starter.id);
    final available = unlocked && stats.isAvailable;
    final isSelected = bunker.selectedStarterId == starter.id;
    final borderColor = !available
        ? PixelTheme.borderPixel
        : (isSelected ? PixelTheme.neonGreen : PixelTheme.textMuted);

    return InkWell(
      onTap: available
          ? () => setState(() => bunker.selectStarter(starter.id))
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? PixelTheme.neonGreen.withValues(alpha: 0.14)
              : AppTheme.bgBlack,
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: ColorFiltered(
                  colorFilter: available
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
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              color: PixelTheme.roomUnrevealed,
              child: Text(
                !unlocked
                    ? '${starter.name} 🔒'
                    : (!stats.isAvailable
                          ? '${stats.condition.name.toUpperCase()} (${stats.recoveryRunsLeft}R)'
                          : starter.name),
                style: AppTheme.retroText(
                  fontSize: 9.5,
                  color: isSelected
                      ? PixelTheme.neonGreen
                      : (available ? AppTheme.white : PixelTheme.warningAmber),
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
