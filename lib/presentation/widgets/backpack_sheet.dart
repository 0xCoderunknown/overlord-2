import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../core/pixel_theme.dart';
import '../../domain/models.dart';
import '../../domain/vault_models.dart';
import 'backpack_equipped_card.dart';
import 'terminal/item_grid_card.dart';

class BackpackSheet extends StatefulWidget {
  final ScoutCharacter player;
  final void Function(int index) onUseOrEquip;
  final VoidCallback? onAutoEquip;
  final bool inCombat;
  final Listenable? listenable;
  final bool Function()? isInCombat;
  final String? Function()? statusLog;
  final bool Function()? hasReconTarget;

  const BackpackSheet({
    super.key,
    required this.player,
    required this.onUseOrEquip,
    this.onAutoEquip,
    this.inCombat = false,
    this.listenable,
    this.isInCombat,
    this.statusLog,
    this.hasReconTarget,
  });

  @override
  State<BackpackSheet> createState() => _BackpackSheetState();
}

class _BackpackSheetState extends State<BackpackSheet> {
  @override
  void initState() {
    super.initState();
    widget.listenable?.addListener(_onUpdate);
  }

  @override
  void dispose() {
    widget.listenable?.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  void _refreshIfUnbound() {
    if (widget.listenable == null && mounted) setState(() {});
  }

  static bool _isBetter(EquipmentItem candidate, EquipmentItem current) {
    final newAvg = (candidate.minStat + candidate.maxStat) / 2.0;
    final curAvg = (current.minStat + current.maxStat) / 2.0;
    return newAvg > curAvg ||
        (newAvg == curAvg && candidate.maxStat > current.maxStat);
  }

  static List<_BackpackEntry> _groupItems(List<EquipmentItem> items) {
    final entries = <_BackpackEntry>[];
    final stackIndexById = <String, int>{};
    for (int i = 0; i < items.length; i++) {
      final eq = items[i];
      if (eq.isConsumable) {
        final existing = stackIndexById[eq.id];
        if (existing != null) {
          entries[existing].count++;
          continue;
        }
        stackIndexById[eq.id] = entries.length;
      }
      entries.add(_BackpackEntry(item: eq, firstIndex: i, count: 1));
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    final items = player.backpack;
    final effectiveInCombat = widget.isInCombat?.call() ?? widget.inCombat;
    final logText = widget.statusLog?.call();
    final equippedWpn = Item.fromEquipmentItem(player.equippedWeapon);
    final equippedArm = Item.fromEquipmentItem(player.equippedArmor);

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.90,
      decoration: const BoxDecoration(
        color: AppTheme.bgDark,
        border: Border(
          top: BorderSide(color: AppTheme.green, width: 2),
          left: BorderSide(color: AppTheme.green, width: 2),
          right: BorderSide(color: AppTheme.green, width: 2),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                Text(
                  'EQUIPMENT & BACKPACK',
                  style: AppTheme.retroText(
                    color: AppTheme.green,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      'HP: ${player.currentHp}/${player.maxHp}  |  STIM: ${player.medkits}  |  PSY: ${player.psychos}  |  VOD: ${player.vodkas}  |  KEY: ${player.keys}${player.psychoActive ? '  |  PSY(${player.psychoRoomsLeft} RM)' : ''}${player.vodkaActive ? '  |  VOD(${player.vodkaRoomsLeft} RM)' : ''}${player.isAddicted ? '  |  ADDICTED' : ''}',
                      style: AppTheme.retroText(
                        color: player.currentHp <= (player.maxHp * 0.25).ceil()
                            ? AppTheme.alertRed
                            : PixelTheme.warningAmber,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  icon: const Icon(Icons.close, color: AppTheme.green, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(color: AppTheme.green, height: 1, thickness: 2),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Pane: Equipped Loadout + Auto-Equip + Status Log
                Expanded(
                  flex: 36,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    color: AppTheme.panelDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '[ EQUIPPED ]',
                              style: AppTheme.retroText(
                                color: AppTheme.green,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (widget.onAutoEquip != null &&
                                items.any(
                                  (i) =>
                                      (i.isWeapon &&
                                          _isBetter(i, player.equippedWeapon)) ||
                                      (i.isArmor &&
                                          _isBetter(i, player.equippedArmor)),
                                ))
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: PixelTheme.neonGreen,
                                  shape: const RoundedRectangleBorder(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () {
                                  widget.onAutoEquip!();
                                  _refreshIfUnbound();
                                },
                                child: Text(
                                  'AUTO-EQUIP',
                                  style: PixelTheme.pixelStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                    color: PixelTheme.roomVoid,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(child: BackpackEquippedCard(item: equippedWpn)),
                        const SizedBox(height: 8),
                        Expanded(child: BackpackEquippedCard(item: equippedArm)),
                        if (logText != null && logText.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Builder(
                            builder: (_) {
                              final lower = logText.toLowerCase();
                              final isBad = lower.contains('terrible idea') ||
                                  lower.contains('addicted') ||
                                  lower.contains('trap') ||
                                  lower.contains('lost ') ||
                                  lower.contains('wasted') ||
                                  lower.contains('-');
                              final isGood = !isBad &&
                                  (lower.contains('+') ||
                                      lower.contains('good enough') ||
                                      lower.contains('immune'));
                              final accent = isBad
                                  ? PixelTheme.alertRed
                                  : (isGood
                                      ? PixelTheme.neonGreen
                                      : AppTheme.terminalGreen);
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isBad
                                      ? PixelTheme.alertRed
                                          .withValues(alpha: 0.14)
                                      : (isGood
                                          ? PixelTheme.neonGreen
                                              .withValues(alpha: 0.10)
                                          : AppTheme.bgBlack),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.8),
                                    width: isBad ? 1.5 : 1,
                                  ),
                                ),
                                child: Text(
                                  logText,
                                  style: AppTheme.retroText(
                                    color: isBad
                                        ? PixelTheme.alertRed
                                        : (isGood
                                            ? PixelTheme.neonGreen
                                            : AppTheme.white),
                                    fontSize: 10,
                                    fontWeight: isBad
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(
                  color: AppTheme.green,
                  width: 1,
                  thickness: 2,
                ),
                // Right Pane: Scavenged Backpack Grid
                Expanded(
                  flex: 64,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '[ BACKPACK — TAP ITEM ]',
                                style: AppTheme.retroText(
                                  color: AppTheme.green,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${items.length} PACKED',
                              style: AppTheme.retroText(
                                color: AppTheme.green,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: items.isEmpty
                            ? Center(
                                child: Text(
                                  'NO LOOT ACQUIRED YET.',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.retroText(
                                    color: AppTheme.grey,
                                    fontSize: 13,
                                    letterSpacing: 1,
                                  ),
                                ),
                              )
                            : Builder(
                                builder: (context) {
                                  final entries = _groupItems(items);
                                  return GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      2,
                                      12,
                                      10,
                                    ),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      childAspectRatio: 1.05,
                                      crossAxisSpacing: 8,
                                      mainAxisSpacing: 8,
                                    ),
                                    itemCount: entries.length,
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            final eq = entry.item;
                            final vaultItem = Item.fromEquipmentItem(
                              eq,
                              quantity: entry.count,
                            );
                            final isMaterial = eq.isConsumable &&
                                (eq.consumableEffect ==
                                        ConsumableEffect.material ||
                                    eq.consumableEffect ==
                                        ConsumableEffect.buffout ||
                                    eq.consumableEffect == null);
                            final isFood = eq.isConsumable &&
                                eq.consumableEffect == ConsumableEffect.food;
                            final isHeal = eq.isConsumable &&
                                eq.consumableEffect == ConsumableEffect.heal;
                            final isPsycho = eq.isConsumable &&
                                eq.consumableEffect == ConsumableEffect.psycho;
                            final isVodka = eq.isConsumable &&
                                eq.consumableEffect == ConsumableEffect.vodka;
                            final isRecon = eq.isConsumable &&
                                eq.consumableEffect == ConsumableEffect.recon;
                            final isBeltGear = eq.isConsumable &&
                                (eq.consumableEffect ==
                                        ConsumableEffect.stealth ||
                                    eq.consumableEffect ==
                                        ConsumableEffect.key ||
                                    eq.consumableEffect ==
                                        ConsumableEffect.lockpick);

                            final String actionLabel;
                            final Color actionColor;
                            if (isMaterial) {
                              actionLabel = 'PASSIVE';
                              actionColor = PixelTheme.warningAmber;
                            } else if (isFood) {
                              actionLabel = 'EAT';
                              actionColor = effectiveInCombat
                                  ? AppTheme.grey
                                  : PixelTheme.neonGreen;
                            } else if (isHeal) {
                              final atFullHp = player.currentHp >= player.maxHp;
                              actionLabel = atFullHp ? 'FULL' : 'HEAL';
                              actionColor = atFullHp
                                  ? AppTheme.grey
                                  : PixelTheme.neonGreen;
                            } else if (isPsycho) {
                              actionLabel =
                                  player.psychoActive ? 'ACTIVE' : 'INJECT';
                              actionColor = player.psychoActive
                                  ? AppTheme.grey
                                  : PixelTheme.neonGreen;
                            } else if (isVodka) {
                              actionLabel =
                                  player.vodkaActive ? 'ACTIVE' : 'DRINK';
                              actionColor = player.vodkaActive
                                  ? AppTheme.grey
                                  : PixelTheme.elevatorCyan;
                            } else if (isRecon) {
                              actionLabel = 'PEEK';
                              actionColor = PixelTheme.elevatorCyan;
                            } else if (isBeltGear) {
                              actionLabel = 'POCKET';
                              actionColor = PixelTheme.elevatorCyan;
                            } else {
                              actionLabel = 'EQUIP';
                              actionColor = PixelTheme.neonGreen;
                            }

                            final needsInspect = isFood ||
                                isPsycho ||
                                isVodka ||
                                isRecon ||
                                isHeal;
                            final canTap = actionLabel != 'PASSIVE' &&
                                actionLabel != 'FULL' &&
                                actionLabel != 'ACTIVE';
                            return ItemGridCard(
                              item: vaultItem,
                              actionLabel: actionLabel,
                              actionColor: actionColor,
                              onTap: canTap
                                  ? () {
                                      if (needsInspect) {
                                        _showInspectDialog(
                                          context: context,
                                          eq: eq,
                                          actionLabel: actionLabel,
                                          actionColor: actionColor,
                                          itemIndex: entry.firstIndex,
                                          blockedInCombat:
                                              isFood && effectiveInCombat,
                                        );
                                      } else {
                                        widget.onUseOrEquip(entry.firstIndex);
                                        _refreshIfUnbound();
                                      }
                                    }
                                  : null,
                            );
                          },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showInspectDialog({
    required BuildContext context,
    required EquipmentItem eq,
    required String actionLabel,
    required Color actionColor,
    required int itemIndex,
    required bool blockedInCombat,
  }) {
    final isRecon = eq.consumableEffect == ConsumableEffect.recon;
    final reconEmpty =
        isRecon && widget.hasReconTarget != null && !widget.hasReconTarget!();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: PixelTheme.roomVoid,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: PixelTheme.borderPixel, width: 1.5),
        ),
        title: Text(
          eq.name.toUpperCase(),
          style: PixelTheme.pixelStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: actionColor,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eq.description.isNotEmpty
                  ? eq.description
                  : 'Unlabeled wasteland item. Use at your own risk.',
              style: PixelTheme.pixelStyle(
                fontSize: 10,
                color: PixelTheme.textLight,
              ),
            ),
            if (reconEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'WARNING: No unexplored or locked room adjacent. Drinking now will waste it!',
                style: PixelTheme.pixelStyle(
                  fontSize: 9.5,
                  color: PixelTheme.alertRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (blockedInCombat) ...[
              const SizedBox(height: 8),
              Text(
                'Cannot eat rations mid-combat.',
                style: PixelTheme.pixelStyle(
                  fontSize: 9.5,
                  color: PixelTheme.warningAmber,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'SKIP',
              style: PixelTheme.pixelStyle(
                color: PixelTheme.textMuted,
                fontSize: 10,
              ),
            ),
          ),
          TextButton(
            onPressed: blockedInCombat
                ? null
                : () {
                    Navigator.of(ctx).pop();
                    widget.onUseOrEquip(itemIndex);
                    _refreshIfUnbound();
                  },
            child: Text(
              reconEmpty ? 'WASTE IT' : actionLabel,
              style: PixelTheme.pixelStyle(
                color: blockedInCombat
                    ? PixelTheme.textMuted
                    : (reconEmpty ? PixelTheme.alertRed : actionColor),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackpackEntry {
  final EquipmentItem item;
  final int firstIndex;
  int count;

  _BackpackEntry({
    required this.item,
    required this.firstIndex,
    required this.count,
  });
}
