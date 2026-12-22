import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../data/game_database.dart';
import '../../../domain/vault_models.dart';
import '../../../engine/bunker_manager.dart';
import '../../screens/expedition_screen.dart';
import '../../widgets/terminal/terminal_button.dart';
import '../../widgets/terminal/terminal_container.dart';

/// Vault 42 **Shady Trader** tab:
/// - Fixed `100C` Stimpak (cheaper than `150C` wasteland markup)
/// - 5-slot hourly paid tap-to-reveal mystery shelf (`40C`, no weapons)
/// - Seeded hourly Trader Mission (+ same-hour Fallen Scout Rescue)
class TraderPanel extends StatelessWidget {
  final BunkerManager bunker;

  const TraderPanel({super.key, required this.bunker});

  static Color _slotRarityColor(TraderShelfSlot slot) => switch (slot.itemId) {
        'c_medkit' => PixelTheme.chestGold,
        'c_psycho' || 'c_vodka' || 'c_key' => PixelTheme.elevatorCyan,
        'c_lockpick' => PixelTheme.neonGreen,
        _ => AppTheme.grey,
      };

  static String _slotRarityTag(TraderShelfSlot slot) => switch (slot.itemId) {
        'c_medkit' => '★ JACKPOT',
        'c_psycho' || 'c_vodka' || 'c_key' => 'RARE',
        'c_lockpick' => 'SUPPLY',
        _ => 'DUD',
      };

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
      // Anti-softlock: allow an expendable Vault Intern when no other scout is free.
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
                    text: 'DEPLOY ${scout.name.toUpperCase()} (${scout.maxHp} HP)',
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
    final minsLeft = bunker.traderMinutesLeft();
    final stimStock = bunker.getStashItemCount('c_medkit');
    final canBuyStim = bunker.caps >= BunkerTraderExtension.bunkerStimpakCost &&
        stimStock < GameConfig.maxStashQuantity;
    final fallenName = bunker.traderFallenStarterId == null
        ? null
        : GameDatabase.starters
            .where((s) => s.id == bunker.traderFallenStarterId)
            .map((s) => s.name)
            .firstOrNull;
    final floorHint = bunker.traderFallenFloor != null
        ? ' • SOS F${bunker.traderFallenFloor! + 1}'
        : '';
    final rewardLabel = bunker.hourlyTraderRewardType.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bunker.traderFeedback != null) ...[
          Text(
            bunker.traderFeedback!,
            style: AppTheme.retroText(
              color: PixelTheme.warningAmber,
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
        ],
        // 1. Fixed 100C Stimpak (cheaper than 150C field markup)
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.bgBlack,
            border: Border.all(
              color: canBuyStim ? PixelTheme.neonGreen : PixelTheme.borderPixel,
            ),
          ),
          child: Row(
            children: [
              Image.asset(
                'assets/images/items/medkit.png',
                width: 30,
                height: 30,
                filterQuality: FilterQuality.none,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STIMPAK (VAULT RATE)',
                      style: AppTheme.retroText(
                        color: AppTheme.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Heals 50% max HP • 150C in the field • OWNED: $stimStock',
                      style: AppTheme.retroText(
                        color: PixelTheme.textMuted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  side: BorderSide(
                    color: canBuyStim
                        ? PixelTheme.neonGreen
                        : PixelTheme.borderPixel,
                  ),
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: canBuyStim
                    ? () => bunker.buyBunkerTraderStimpak()
                    : null,
                child: Text(
                  'BUY\n100 CAPS',
                  textAlign: TextAlign.center,
                  style: AppTheme.retroText(
                    color: canBuyStim
                        ? PixelTheme.neonGreen
                        : PixelTheme.borderPixel,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // 2. 5-Slot Hourly Mystery Shelf (40C reveal)
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              'MYSTERY SHELF (40C TO REVEAL • NO WEAPONS)',
              style: AppTheme.retroText(
                color: PixelTheme.chestGold,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'REFRESHES IN ${minsLeft}m',
              style: AppTheme.retroText(
                color: PixelTheme.textMuted,
                fontSize: 9,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final slot in slots)
              InkWell(
                onTap: (!slot.revealed &&
                        bunker.caps >= BunkerTraderExtension.shelfRevealCost)
                    ? () => bunker.revealTraderShelfSlot(slot.index)
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  width: 112,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: slot.revealed
                        ? _slotRarityColor(slot).withValues(alpha: 0.14)
                        : AppTheme.bgBlack,
                    border: Border.all(
                      width: slot.revealed ? 1.5 : 1,
                      color: slot.revealed
                          ? _slotRarityColor(slot)
                          : (bunker.caps >=
                                  BunkerTraderExtension.shelfRevealCost
                              ? PixelTheme.warningAmber
                              : PixelTheme.borderPixel),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        slot.revealed ? _slotRarityTag(slot) : '???',
                        style: AppTheme.retroText(
                          color: slot.revealed
                              ? _slotRarityColor(slot)
                              : PixelTheme.warningAmber,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        slot.revealed ? slot.label : 'TAP • 40 CAPS',
                        textAlign: TextAlign.center,
                        style: AppTheme.retroText(
                          color: slot.revealed
                              ? AppTheme.white
                              : PixelTheme.textMuted,
                          fontSize: 8.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        // 3. Hourly Seeded Trader Mission (+ Rescue)
        Container(
          padding: const EdgeInsets.all(10),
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
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bunker.traderMissionDone
                          ? 'BONUS CLAIMED • NEXT CONTRACT IN ${minsLeft}m'
                          : 'BONUS REWARD: $rewardLabel',
                      style: AppTheme.retroText(
                        color: PixelTheme.elevatorCyan,
                        fontSize: 9.5,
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
