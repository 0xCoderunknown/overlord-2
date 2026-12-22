import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../core/pixel_theme.dart';
import '../../data/game_database.dart';
import '../../domain/vault_models.dart';
import '../../engine/bunker_manager.dart';
import '../screens/expedition_screen.dart';
import '../widgets/terminal/terminal_button.dart';
import '../widgets/terminal/terminal_container.dart';
import 'widgets/overseer_widgets.dart';
import 'widgets/trader_mystery_card.dart';

/// Vault 42 **Trader** screen with 2 tabs:
/// - `MARKET`: 6 guaranteed essentials in a zero-scroll 3×2 grid
/// - `GAMBLE`: 5 escalating mystery cards (`10→20→30→40→50C`) + hourly mission
class TraderScreen extends StatefulWidget {
  final BunkerManager bunkerManager;

  const TraderScreen({super.key, required this.bunkerManager});

  @override
  State<TraderScreen> createState() => _TraderScreenState();
}

class _TraderScreenState extends State<TraderScreen> {
  @override
  void initState() {
    super.initState();
    widget.bunkerManager.addListener(_onUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.bunkerManager.ensureTraderHourCurrent();
    });
  }

  void _onUpdate() => setState(() {});

  @override
  void dispose() {
    widget.bunkerManager.removeListener(_onUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bunker = widget.bunkerManager;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.bgDark,
        appBar: const BunkerAppBar(
          title: 'TRADER',
          titleColor: PixelTheme.chestGold,
        ),
        body: SafeArea(
          left: false,
          right: false,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: SizedBox(
                        height: 34,
                        child: TabBar(
                          indicatorColor: PixelTheme.chestGold,
                          labelColor: PixelTheme.chestGold,
                          unselectedLabelColor: PixelTheme.textMuted,
                          dividerColor: PixelTheme.borderPixel,
                          labelStyle: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                          tabs: [
                            Tab(text: 'MARKET'),
                            Tab(text: 'GAMBLE'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.bgBlack,
                        border: Border.all(color: PixelTheme.neonGreen),
                      ),
                      child: Text(
                        'CAPS: ${bunker.caps}',
                        style: AppTheme.retroText(
                          color: PixelTheme.neonGreen,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: TabBarView(
                    children: [
                      _TraderMarketTab(bunker: bunker),
                      _TraderGambleTab(bunker: bunker),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TraderMarketTab extends StatelessWidget {
  final BunkerManager bunker;

  const _TraderMarketTab({required this.bunker});

  @override
  Widget build(BuildContext context) {
    final stock = BunkerTraderExtension.marketStock;
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.45,
      ),
      itemCount: stock.length,
      itemBuilder: (_, idx) => _buildCard(stock[idx]),
    );
  }

  Widget _buildCard(({String itemId, String label, int cost}) entry) {
    final owned = bunker.getStashItemCount(entry.itemId);
    final isFull = owned >= GameConfig.maxStashQuantity;
    final canBuy = bunker.caps >= entry.cost && !isFull;

    return InkWell(
      onTap:
          canBuy ? () => bunker.buyBunkerTraderMarketItem(entry.itemId) : null,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.bgBlack,
          border: Border.all(
            color: canBuy ? PixelTheme.neonGreen : PixelTheme.borderPixel,
            width: canBuy ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TraderItemIcon(
                  itemId: entry.itemId,
                  color: canBuy ? PixelTheme.neonGreen : PixelTheme.textMuted,
                  size: 26,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    entry.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.retroText(
                      color: canBuy ? AppTheme.white : PixelTheme.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '$owned/${GameConfig.maxStashQuantity}',
              style: AppTheme.retroText(
                color: isFull ? PixelTheme.warningAmber : PixelTheme.textMuted,
                fontSize: 9,
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 5),
              alignment: Alignment.center,
              color: canBuy
                  ? PixelTheme.neonGreen.withValues(alpha: 0.14)
                  : PixelTheme.roomVoid,
              child: Text(
                isFull ? 'FULL' : '${entry.cost}C',
                style: AppTheme.retroText(
                  color: canBuy ? PixelTheme.neonGreen : PixelTheme.borderPixel,
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TraderGambleTab extends StatelessWidget {
  final BunkerManager bunker;

  const _TraderGambleTab({required this.bunker});

  void _launchTraderMission(BuildContext context) {
    bunker.ensureTraderHourCurrent();
    final available = GameDatabase.starters
        .where(
          (s) =>
              bunker.isStarterUnlocked(s) &&
              bunker.statsFor(s.id).isAvailable &&
              s.id != bunker.traderFallenStarterId,
        )
        .toList();
    final contract = bunker.buildHourlyTraderContract();
    if (available.isEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExpeditionScreen(
            bunkerManager: bunker,
            contract: contract,
            seed: bunker.traderHourBucket,
            isTraderMission: true,
            fallenScoutId: bunker.traderFallenStarterId,
            fallenScoutFloor: bunker.traderFallenFloor,
            fallenScoutRoom: bunker.traderFallenRoom,
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: TerminalContainer(
            borderColor: PixelTheme.chestGold,
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  bunker.traderFallenStarterId != null
                      ? 'RESCUE MISSION — CHOOSE SCOUT'
                      : 'TRADER BOUNTY — CHOOSE SCOUT',
                  textAlign: TextAlign.center,
                  style: AppTheme.retroText(
                    color: PixelTheme.chestGold,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                for (final scout in available) ...[
                  TerminalButton(
                    text:
                        'DEPLOY ${scout.name.toUpperCase()} (${bunker.statsFor(scout.id).displayHp(scout.maxHp)}/${scout.maxHp} HP)',
                    borderColor: PixelTheme.neonGreen,
                    textColor: PixelTheme.neonGreen,
                    padding: 8,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      bunker.selectStarter(scout.id);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ExpeditionScreen(
                            bunkerManager: bunker,
                            contract: contract,
                            seed: bunker.traderHourBucket,
                            isTraderMission: true,
                            fallenScoutId: bunker.traderFallenStarterId,
                            fallenScoutFloor: bunker.traderFallenFloor,
                            fallenScoutRoom: bunker.traderFallenRoom,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                TerminalButton(
                  text: 'CANCEL',
                  borderColor: AppTheme.grey,
                  textColor: AppTheme.grey,
                  padding: 6,
                  onPressed: () => Navigator.of(ctx).pop(),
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
    final slots = bunker.getTraderShelf();
    final nextCost = bunker.nextShelfRevealCost;
    final minsLeft = bunker.traderMinutesLeft();
    final fallenName = bunker.traderFallenStarterId == null
        ? null
        : GameDatabase.starters
            .where((s) => s.id == bunker.traderFallenStarterId)
            .map((s) => s.name)
            .firstOrNull;
    final floorHint = bunker.traderFallenFloor != null
        ? ' • SOS F${bunker.traderFallenFloor! + 1}'
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'NEXT: ${nextCost}C',
              style: AppTheme.retroText(
                color: PixelTheme.chestGold,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'RESET ${minsLeft}m',
              style: AppTheme.retroText(
                color: PixelTheme.textMuted,
                fontSize: 9,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < slots.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: TraderMysteryCard(
                    slot: slots[i],
                    nextCost: nextCost,
                    canFlip: !slots[i].revealed && bunker.caps >= nextCost,
                    onFlip: () => bunker.revealTraderShelfSlot(slots[i].index),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.bgBlack,
            border: Border.all(
              color: fallenName != null
                  ? PixelTheme.alertRed
                  : (bunker.traderMissionDone
                      ? PixelTheme.borderPixel
                      : PixelTheme.chestGold),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fallenName != null
                          ? 'RESCUE ${fallenName.toUpperCase()}$floorHint'
                          : 'HOURLY TRADER MISSION',
                      style: AppTheme.retroText(
                        color: fallenName != null
                            ? PixelTheme.alertRed
                            : PixelTheme.chestGold,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      bunker.traderMissionDone
                          ? 'BONUS CLAIMED • NEXT CONTRACT IN ${minsLeft}m'
                          : 'BONUS: ${bunker.hourlyTraderRewardType.label}',
                      style: AppTheme.retroText(
                        color: PixelTheme.elevatorCyan,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              TerminalButton(
                text: bunker.traderMissionDone
                    ? 'DONE'
                    : (fallenName != null ? 'RESCUE' : 'DEPLOY'),
                borderColor: bunker.traderMissionDone
                    ? PixelTheme.borderPixel
                    : (fallenName != null
                        ? PixelTheme.alertRed
                        : PixelTheme.neonGreen),
                textColor: bunker.traderMissionDone
                    ? PixelTheme.borderPixel
                    : (fallenName != null
                        ? PixelTheme.alertRed
                        : PixelTheme.neonGreen),
                padding: 8,
                onPressed: bunker.traderMissionDone
                    ? null
                    : () => _launchTraderMission(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
