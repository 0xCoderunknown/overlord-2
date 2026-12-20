import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../data/game_database.dart';
import '../../../domain/models.dart';
import '../../../engine/bunker_manager.dart';
import '../../widgets/terminal/terminal_button.dart';
import '../../widgets/terminal/terminal_container.dart';

class MedbayBedsPanel extends StatefulWidget {
  final BunkerManager bunker;

  const MedbayBedsPanel({super.key, required this.bunker});

  @override
  State<MedbayBedsPanel> createState() => _MedbayBedsPanelState();
}

class _MedbayBedsPanelState extends State<MedbayBedsPanel> {
  String? _lastShotNote;

  void _cookMix(String mixId, String starterId, String scoutName) {
    final outcome = widget.bunker.cookAndInjectMysteryMix(mixId, starterId);
    if (outcome == null) return;
    setState(() {
      _lastShotNote = switch (outcome) {
        MysteryShotOutcome.heal =>
          '${scoutName.toUpperCase()} HEALED BY MYSTERY MIX!',
        MysteryShotOutcome.poison =>
          '${scoutName.toUpperCase()} POISONED! (+2 RECOVERY RUNS)',
        MysteryShotOutcome.fatal =>
          '${scoutName.toUpperCase()} DIED ON THE TABLE! BURIAL CLOTH NEEDED.',
      };
    });
  }

  void _showMysteryMixPicker(String starterId, String scoutName) {
    final bunker = widget.bunker;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        backgroundColor: PixelTheme.roomVoid,
        title: Text(
          'COOK MYSTERY MIX (${scoutName.toUpperCase()})',
          style: AppTheme.retroText(
            color: PixelTheme.warningAmber,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final mix in GameDatabase.mysteryMixes) ...[
                Builder(
                  builder: (_) {
                    final qty = bunker.getStashItemCount(mix.ingredientId);
                    final canUse = qty > 0;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.bgBlack,
                        border: Border.all(
                          color: canUse
                              ? PixelTheme.warningAmber
                              : PixelTheme.borderPixel,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${mix.name.toUpperCase()} (STOCK: $qty)',
                                  style: AppTheme.retroText(
                                    color: canUse
                                        ? PixelTheme.warningAmber
                                        : AppTheme.grey,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  bunker.describeMysteryMix(mix),
                                  style: AppTheme.retroText(
                                    color: PixelTheme.textLight,
                                    fontSize: 9.5,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          TerminalButton(
                            text: '[ INJECT ]',
                            padding: 6,
                            borderColor: canUse
                                ? PixelTheme.neonGreen
                                : AppTheme.grey,
                            textColor: canUse
                                ? PixelTheme.neonGreen
                                : AppTheme.grey,
                            onPressed: canUse
                                ? () {
                                    Navigator.of(ctx).pop();
                                    _cookMix(mix.id, starterId, scoutName);
                                  }
                                : null,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'CANCEL',
              style: AppTheme.retroText(color: AppTheme.grey, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bunker = widget.bunker;
    final occupants = bunker.medbayOccupantIds;
    final medkitCount = bunker.getStashItemCount('c_medkit');
    final buffoutCount = bunker.getStashItemCount('c_buffout');
    final scrapCount = bunker.totalCookingMaterialsCount;
    final clothCount = bunker.getStashItemCount(GameDatabase.burialCloth.id);

    return TerminalContainer(
      borderColor: occupants.isNotEmpty
          ? PixelTheme.warningAmber
          : PixelTheme.borderPixel,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'RECOVERY BEDS (${bunker.occupiedMedbayBeds}/${BunkerManager.maxMedbayBeds})',
                style: AppTheme.retroText(
                  color: occupants.isNotEmpty
                      ? PixelTheme.warningAmber
                      : PixelTheme.elevatorCyan,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'STIM: $medkitCount • BUFF: $buffoutCount • SCRAP: $scrapCount • CLOTH: $clothCount',
                style: AppTheme.retroText(
                  color: AppTheme.terminalGreen,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          if (_lastShotNote != null) ...[
            const SizedBox(height: 6),
            Text(
              _lastShotNote!,
              style: AppTheme.retroText(
                color: PixelTheme.warningAmber,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          const SizedBox(height: 8),
          if (occupants.isEmpty)
            Text(
              'All 3 beds clear. Injured/sick scouts recover 1 run per expedition, or risk cooking scrap.',
              style: AppTheme.retroText(color: AppTheme.grey, fontSize: 11),
            )
          else
            ...occupants.map((id) {
              final starter = GameDatabase.starters.firstWhere(
                (s) => s.id == id,
                orElse: () => GameDatabase.starters.first,
              );
              final stats = bunker.statsFor(id);
              final isDead = stats.condition == ScoutCondition.dead;
              final isAddicted = stats.condition == ScoutCondition.addicted;
              final canCure = !isDead && !isAddicted && medkitCount > 0;
              final canBuffout = isAddicted && buffoutCount > 0;
              final canCook = !isDead && scrapCount > 0;
              final canBury = isDead && clothCount > 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isDead
                            ? '${starter.name.toUpperCase()} — DEAD (BLOCKING BED)'
                            : '${starter.name.toUpperCase()} — ${stats.condition.name.toUpperCase()} (${stats.recoveryRunsLeft}R)',
                        style: AppTheme.retroText(
                          color: isDead
                              ? PixelTheme.alertRed
                              : PixelTheme.warningAmber,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    if (isDead)
                      TerminalButton(
                        text: '[ BURY (1 CLOTH) ]',
                        padding: 6,
                        borderColor:
                            canBury ? PixelTheme.elevatorCyan : AppTheme.grey,
                        textColor:
                            canBury ? PixelTheme.elevatorCyan : AppTheme.grey,
                        onPressed: canBury
                            ? () => bunker.buryScoutWithCloth(id)
                            : null,
                      )
                    else ...[
                      if (isAddicted) ...[
                        TerminalButton(
                          text: '[ BUFFOUT ]',
                          padding: 6,
                          borderColor: canBuffout
                              ? PixelTheme.elevatorCyan
                              : AppTheme.grey,
                          textColor: canBuffout
                              ? PixelTheme.elevatorCyan
                              : AppTheme.grey,
                          onPressed: canBuffout
                              ? () => bunker.cureAddictionWithBuffout(id)
                              : null,
                        ),
                        const SizedBox(width: 6),
                      ],
                      TerminalButton(
                        text: '[ MIX & INJECT ]',
                        padding: 6,
                        borderColor:
                            canCook ? PixelTheme.warningAmber : AppTheme.grey,
                        textColor:
                            canCook ? PixelTheme.warningAmber : AppTheme.grey,
                        onPressed: canCook
                            ? () => _showMysteryMixPicker(id, starter.name)
                            : null,
                      ),
                      const SizedBox(width: 6),
                      if (!isAddicted)
                        TerminalButton(
                          text: '[ STIMPAK ]',
                          padding: 6,
                          borderColor:
                              canCure ? PixelTheme.neonGreen : AppTheme.grey,
                          textColor:
                              canCure ? PixelTheme.neonGreen : AppTheme.grey,
                          onPressed: canCure
                              ? () => bunker.treatScoutInMedbay(id)
                              : null,
                        ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
