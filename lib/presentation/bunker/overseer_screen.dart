import 'package:material_ui/material_ui.dart';
import '../../core/pixel_theme.dart';
import '../../data/banter_database.dart';
import '../../data/game_database.dart';
import '../../domain/models.dart';
import '../../engine/bunker_manager.dart';
import '../../engine/bunker_storage.dart';
import 'characters_screen.dart';
import 'challenges_screen.dart';
import 'medbay_screen.dart';
import 'mission_screen.dart';
import 'trader_screen.dart';
import 'weapons_screen.dart';
import 'widgets/overseer_widgets.dart';

class OverseerScreen extends StatefulWidget {
  final BunkerManager? bunkerManager;

  const OverseerScreen({super.key, this.bunkerManager});

  @override
  State<OverseerScreen> createState() => _OverseerScreenState();
}

class _OverseerScreenState extends State<OverseerScreen> {
  late BunkerManager _bunker;

  @override
  void initState() {
    super.initState();
    if (widget.bunkerManager != null) {
      _bunker = widget.bunkerManager!;
    } else {
      _bunker = BunkerManager(onSave: BunkerStorage.save);
      BunkerStorage.loadInto(_bunker);
    }
    _bunker.addListener(_onUpdate);
  }

  void _onUpdate() => setState(() {});

  @override
  void dispose() {
    _bunker.removeListener(_onUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quips = BanterDatabase.overseerQuips;
    final paMessage = _bunker.lastDebrief ??
        quips[_bunker.expeditionCount % quips.length];

    return Scaffold(
      backgroundColor: PixelTheme.background,
      appBar: const BunkerAppBar(title: 'VAULT COMMAND CENTER'),
      body: SafeArea(
        left: false,
        right: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = constraints.maxWidth >= 600;
            final overseerCard = _buildOverseerCard(
              paMessage,
              expand: isLandscape,
            );
            final questButton = _buildQuestBoardButton(context);
            final deckGrid = _buildDeckGrid(context, expandRows: isLandscape);

            if (isLandscape) {
              return Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: overseerCard),
                          const SizedBox(height: 8),
                          questButton,
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(flex: 5, child: deckGrid),
                  ],
                ),
              );
            }

            final minBodyHeight = (constraints.maxHeight - 28).clamp(
              0.0,
              double.infinity,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minBodyHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    overseerCard,
                    const SizedBox(height: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        deckGrid,
                        const SizedBox(height: 14),
                        questButton,
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOverseerCard(String paMessage, {bool expand = false}) {
    final squadStrip = InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MedbayScreen(bunkerManager: _bunker),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        color: PixelTheme.roomUnrevealed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SQUAD STATUS',
                  style: PixelTheme.pixelStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    color: PixelTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            for (final starter in GameDatabase.starters) ...[
              _buildSquadStatusRow(starter),
              const SizedBox(height: 4),
            ],
          ],
        ),
      ),
    );

    final paLine = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: PixelTheme.roomUnrevealed,
      alignment: Alignment.centerLeft,
      child: Text(
        paMessage,
        style: PixelTheme.pixelStyle(
          fontSize: 9.5,
          color: _bunker.lastDebrief != null
              ? PixelTheme.warningAmber
              : PixelTheme.textLight,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: PixelTheme.pixelBox(
        background: PixelTheme.roomVoid,
        borderColor: PixelTheme.borderPixel,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: PixelTheme.neonGreen,
                    width: 1.5,
                  ),
                ),
                child: Image.asset(
                  'assets/images/char/overseer.webp',
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.person,
                    color: PixelTheme.neonGreen,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VAULT 42 // OVERSEER',
                      style: PixelTheme.pixelStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: PixelTheme.neonGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        OverseerStatBadge(
                          label: 'CAPS',
                          value: '${_bunker.caps}',
                          color: PixelTheme.chestGold,
                        ),
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ChallengesScreen(bunkerManager: _bunker),
                            ),
                          ),
                          child: OverseerStatBadge(
                            label: 'CHALLENGES',
                            value:
                                '${GameDatabase.challenges.where(_bunker.isChallengeCompleted).length}/${GameDatabase.challenges.length}',
                            color: PixelTheme.elevatorCyan,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (expand) Expanded(child: squadStrip) else squadStrip,
          const SizedBox(height: 6),
          paLine,
        ],
      ),
    );
  }

  Widget _buildSquadStatusRow(ScoutStarter starter) {
    final unlocked = _bunker.isStarterUnlocked(starter);
    final stats = _bunker.statsFor(starter.id);
    final hp = stats.displayHp(starter.maxHp);
    final ratio = starter.maxHp > 0 ? hp / starter.maxHp : 0.0;
    final barColor = !unlocked
        ? PixelTheme.borderPixel
        : (!stats.isAvailable
            ? PixelTheme.warningAmber
            : (ratio <= 0.35 ? PixelTheme.alertRed : PixelTheme.neonGreen));
    final statusText = !unlocked
        ? 'LOCKED'
        : (!stats.isAvailable
            ? '${stats.condition.name.toUpperCase()} (${stats.recoveryRunsLeft}R)'
            : '$hp/${starter.maxHp}');

    return Row(
      children: [
        SizedBox(
          width: 78,
          child: Text(
            starter.name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PixelTheme.pixelStyle(
              fontSize: 8.5,
              color: unlocked ? PixelTheme.textLight : PixelTheme.textMuted,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: 6,
            color: PixelTheme.roomVoid,
            child: unlocked
                ? FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: ratio.clamp(0.0, 1.0),
                    child: Container(color: barColor),
                  )
                : null,
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 68,
          child: Text(
            statusText,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PixelTheme.pixelStyle(
              fontSize: 8,
              color: barColor,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeckGrid(BuildContext context, {bool expandRows = false}) {
    final row1 = Row(
      crossAxisAlignment:
          expandRows ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
      children: [
        Expanded(
          child: OverseerDeckTile(
            title: 'CHARACTERS',
            subtitle: 'ROSTER & BIOS',
            icon: Icons.groups,
            accent: PixelTheme.neonGreen,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CharactersScreen(bunkerManager: _bunker),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OverseerDeckTile(
            title: 'ARMORY',
            subtitle: 'WEAPONS & ARMOR',
            icon: Icons.gavel,
            accent: PixelTheme.chestGold,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => WeaponsScreen(bunkerManager: _bunker),
              ),
            ),
          ),
        ),
      ],
    );
    final patientCount = GameDatabase.starters.where((s) {
      if (!_bunker.isStarterUnlocked(s)) return false;
      final st = _bunker.statsFor(s.id);
      return !st.isAvailable ||
          st.savedHp != null ||
          st.condition != ScoutCondition.healthy;
    }).take(BunkerManager.maxMedbayBeds).length;

    final row2 = Row(
      crossAxisAlignment:
          expandRows ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
      children: [
        Expanded(
          child: OverseerDeckTile(
            title: 'MEDBAY',
            subtitle: '$patientCount/${BunkerManager.maxMedbayBeds} IN CARE',
            icon: Icons.medical_services,
            accent: patientCount > 0
                ? PixelTheme.warningAmber
                : PixelTheme.elevatorCyan,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MedbayScreen(bunkerManager: _bunker),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OverseerDeckTile(
            title: 'TRADER',
            subtitle: _bunker.traderFallenStarterId != null
                ? 'RESCUE ACTIVE!'
                : 'MARKET & GAMBLE',
            icon: Icons.storefront,
            accent: _bunker.traderFallenStarterId != null
                ? PixelTheme.alertRed
                : PixelTheme.chestGold,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TraderScreen(bunkerManager: _bunker),
              ),
            ),
          ),
        ),
      ],
    );

    if (expandRows) {
      return Column(
        children: [
          Expanded(child: row1),
          const SizedBox(height: 8),
          Expanded(child: row2),
        ],
      );
    }

    return Column(
      children: [
        row1,
        const SizedBox(height: 8),
        row2,
      ],
    );
  }

  Widget _buildQuestBoardButton(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MissionScreen(bunkerManager: _bunker),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: PixelTheme.pixelBox(
          background: PixelTheme.neonGreen.withValues(alpha: 0.14),
          borderColor: PixelTheme.neonGreen,
          borderWidth: 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '>> QUEST BOARD <<',
              style: PixelTheme.pixelStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: PixelTheme.neonGreen,
                letterSpacing: 1.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '${GameDatabase.contracts.length} LOCATIONS • ${GameDatabase.starters.where((s) => _bunker.isStarterUnlocked(s) && _bunker.statsFor(s.id).isAvailable).length} SCOUTS READY',
              style: PixelTheme.pixelStyle(
                fontSize: 10,
                color: PixelTheme.textLight,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
