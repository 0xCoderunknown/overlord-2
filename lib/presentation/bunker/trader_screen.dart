import 'dart:async';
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
/// - `MARKET`: 7 guaranteed essentials in a 4×2 grid
/// - `GAMBLE`: 5 escalating mystery cards (`10→20→30→40→50C`) + hourly mission
class TraderScreen extends StatefulWidget {
  final BunkerManager bunkerManager;

  const TraderScreen({super.key, required this.bunkerManager});

  @override
  State<TraderScreen> createState() => _TraderScreenState();
}

class _TraderScreenState extends State<TraderScreen> {
  Timer? _clockTimer;
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    widget.bunkerManager.addListener(_onUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.bunkerManager.ensureTraderHourCurrent();
    });
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      final rolled = widget.bunkerManager.ensureTraderHourCurrent();
      if (!rolled) setState(() {});
    });
  }

  void _onUpdate() => setState(() {});

  @override
  void dispose() {
    _clockTimer?.cancel();
    widget.bunkerManager.removeListener(_onUpdate);
    super.dispose();
  }

  Widget _buildTabButton({
    required int index,
    required String label,
    required IconData icon,
    bool alertDot = false,
  }) {
    final selected = _activeTab == index;
    final accent = alertDot && !selected
        ? PixelTheme.alertRed
        : PixelTheme.chestGold;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeTab = index),
        child: Container(
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? PixelTheme.chestGold
                : PixelTheme.roomVoid,
            border: Border.all(
              color: selected ? PixelTheme.chestGold : accent.withValues(alpha: 0.75),
              width: selected ? 1.5 : 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? PixelTheme.roomVoid : accent,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTheme.retroText(
                  color: selected ? PixelTheme.roomVoid : AppTheme.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (alertDot) ...[
                const SizedBox(width: 5),
                Container(
                  width: 6,
                  height: 6,
                  color: selected ? PixelTheme.alertRed : PixelTheme.alertRed,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bunker = widget.bunkerManager;
    final hasRescue = bunker.traderFallenStarterId != null;
    return Scaffold(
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
                  _buildTabButton(
                    index: 0,
                    label: 'MARKET',
                    icon: Icons.storefront,
                  ),
                  const SizedBox(width: 6),
                  _buildTabButton(
                    index: 1,
                    label: hasRescue ? 'GAMBLE • RESCUE!' : 'GAMBLE • MISSION',
                    icon: Icons.casino,
                    alertDot: hasRescue,
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 32,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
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
              if (bunker.traderFeedback != null &&
                  bunker.traderFeedback!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  color: AppTheme.bgBlack,
                  child: Text(
                    bunker.traderFeedback!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.retroText(
                      color: PixelTheme.warningAmber,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Expanded(
                child: _activeTab == 0
                    ? _TraderMarketTab(bunker: bunker)
                    : _TraderGambleTab(bunker: bunker),
              ),
            ],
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
      showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: TerminalContainer(
              borderColor: PixelTheme.warningAmber,
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'NO HEALTHY SCOUTS',
                    textAlign: TextAlign.center,
                    style: AppTheme.retroText(
                      color: PixelTheme.warningAmber,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Deploy expendable Vault Intern on this contract?',
                    textAlign: TextAlign.center,
                    style: AppTheme.retroText(
                      color: AppTheme.white,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TerminalButton(
                    text: 'DEPLOY VAULT INTERN',
                    borderColor: PixelTheme.neonGreen,
                    textColor: PixelTheme.neonGreen,
                    padding: 8,
                    onPressed: () {
                      Navigator.of(ctx).pop();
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
    final soldOut = bunker.isShelfSoldOut;
    final nextCost = bunker.nextShelfRevealCost;
    final minsLeft = bunker.traderMinutesLeft();
    final fallenName = bunker.traderFallenStarterId == null
        ? null
        : GameDatabase.starters
            .where((s) => s.id == bunker.traderFallenStarterId)
            .map((s) => s.name)
            .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              soldOut ? 'BOARD CLEARED' : 'NEXT: ${nextCost}C',
              style: AppTheme.retroText(
                color: soldOut ? PixelTheme.textMuted : PixelTheme.chestGold,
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
                          ? 'RESCUE ${fallenName.toUpperCase()}'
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
