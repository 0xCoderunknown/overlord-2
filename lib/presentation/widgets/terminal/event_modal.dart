import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';
import '../../../engine/exploration_controller.dart';
import 'terminal_button.dart';
import 'terminal_container.dart';

class EventModal extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String? cancelText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final Color? accentColor;

  const EventModal({
    super.key,
    required this.title,
    required this.message,
    required this.confirmText,
    this.cancelText,
    required this.onConfirm,
    this.onCancel,
    this.accentColor,
  });

  static void showRoomEvent(
    BuildContext context,
    ExplorationController controller,
  ) {
    final room = controller.currentRoom;
    if (!room.hasUnresolvedEvent) return;

    if (room.eventType == RoomEventType.extractionBeacon ||
        room.eventType == RoomEventType.rescueTarget ||
        room.eventType == RoomEventType.scavengeCache) {
      final (title, msg, btn, color) = switch (room.eventType) {
        RoomEventType.extractionBeacon => (
            'SIGNAL BEACON',
            'Rooftop relay intact. Pop the extraction flare to unlock immediate evacuation (+40 Gold).',
            'POP FLARE & EXTRACT',
            PixelTheme.neonGreen,
          ),
        RoomEventType.rescueTarget => (
            'STRANDED SURVIVOR',
            'A bruised Vault scout is tied to the desk. Untie them and escort them out (+50 Gold).',
            'RESCUE SURVIVOR',
            PixelTheme.neonGreen,
          ),
        _ => (
            'MAIN SUPPLY CACHE',
            'Sealed pre-war supply crate! Crack it open for guaranteed gear, Medkit & +25 Gold.',
            'LOOT CACHE',
            PixelTheme.chestGold,
          ),
      };
      showDialog(
        context: context,
        builder: (ctx) => EventModal(
          title: title,
          message: msg,
          confirmText: btn,
          cancelText: 'WAIT',
          accentColor: color,
          onConfirm: () {
            Navigator.of(ctx).pop();
            controller.resolveRoomEvent();
          },
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      );
      return;
    }

    if (room.eventType == RoomEventType.fieldTrader) {
      showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) {
            final p = controller.player;
            final gambleCost = controller.traderHealthGambleCost;
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 16,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: TerminalContainer(
                  borderColor: PixelTheme.chestGold,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'SHADY FIELD TRADER',
                        textAlign: TextAlign.center,
                        style: AppTheme.retroText(
                          color: PixelTheme.chestGold,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.lastTraderMessage ??
                            '"Low on caps? Dog food\'s cheap. Not saying you\'re a dog... but dog eat dog."',
                        textAlign: TextAlign.center,
                        style: AppTheme.retroText(
                          color: AppTheme.white,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'CAPS: ${p.gold}  •  STIMPAKS: ${p.medkits}',
                        textAlign: TextAlign.center,
                        style: AppTheme.retroText(
                          color: PixelTheme.elevatorCyan,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TerminalButton(
                        text: 'BUY STIMPAK (150 CAPS)',
                        borderColor: PixelTheme.neonGreen,
                        textColor: PixelTheme.neonGreen,
                        padding: 8,
                        onPressed: p.gold >= 150
                            ? () {
                                controller.buyTraderMedkit();
                                setModalState(() {});
                              }
                            : null,
                      ),
                      const SizedBox(height: 6),
                      TerminalButton(
                        text:
                            'GAMBLE HEALTH (${gambleCost}C • 25% STIM / 40% DOG / 35% DUST)',
                        borderColor: PixelTheme.warningAmber,
                        textColor: PixelTheme.warningAmber,
                        padding: 8,
                        onPressed: p.gold >= gambleCost
                            ? () {
                                controller.gambleTraderHealth();
                                setModalState(() {});
                              }
                            : null,
                      ),
                      const SizedBox(height: 6),
                      TerminalButton(
                        text: 'TRADE 1 STIMPAK → MYSTERY WEAPON',
                        borderColor: PixelTheme.alertRed,
                        textColor: PixelTheme.alertRed,
                        padding: 8,
                        onPressed: p.medkits > 0
                            ? () {
                                controller.gambleTraderMysteryWeapon();
                                setModalState(() {});
                              }
                            : null,
                      ),
                      const SizedBox(height: 8),
                      TerminalButton(
                        text: 'LEAVE TRADER',
                        borderColor: AppTheme.grey,
                        textColor: AppTheme.grey,
                        padding: 6,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
      return;
    }

    if (room.eventType == RoomEventType.medCabinet) {
      showDialog(
        context: context,
        builder: (ctx) => EventModal(
          title: 'MEDICAL CABINET',
          message: 'An intact pre-war trauma cabinet hangs on the wall.',
          confirmText: 'SCAVENGE CABINET',
          cancelText: 'LEAVE',
          accentColor: PixelTheme.elevatorCyan,
          onConfirm: () {
            Navigator.of(ctx).pop();
            controller.resolveRoomEvent();
          },
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      );
    } else if (room.eventType == RoomEventType.lockedSafe) {
      showBreachModal(
        context: context,
        title: 'SEALED FLOOR SAFE',
        message:
            'Heavy steel safe. Master Keys turn up rarely on other floors (or craft at the Workshop). Prying risks traps or spoiling loot.',
        player: controller.player,
        onKey: () => controller.resolveRoomEvent(useKey: true),
        onLockpick: () => controller.resolveRoomEvent(useLockpick: true),
        onPry: () => controller.resolveRoomEvent(),
      );
    }
  }

  /// Reusable 3-tier breach dialog for **Locked Safes** and **Locked Doors**:
  /// Master Key (`100%`), Lockpick (`60%`), or Pry Open (`35%` • risky).
  static void showBreachModal({
    required BuildContext context,
    required String title,
    required String message,
    required ScoutCharacter player,
    required VoidCallback onKey,
    required VoidCallback onLockpick,
    required VoidCallback onPry,
  }) {
    final hasKey = player.keys > 0;
    final hasPick = player.lockpicks > 0;
    showDialog(
      context: context,
      builder: (ctx) => Center(
        child: Material(
          color: AppTheme.transparent,
          child: TerminalContainer(
            width: 380,
            padding: const EdgeInsets.all(16),
            borderColor: PixelTheme.warningAmber,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: AppTheme.retroText(
                    color: PixelTheme.warningAmber,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  style: AppTheme.retroText(
                    color: AppTheme.white,
                    fontSize: 11,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                if (hasKey) ...[
                  TerminalButton(
                    text: 'MASTER KEY (${player.keys}) • 100%',
                    borderColor: PixelTheme.neonGreen,
                    textColor: PixelTheme.roomVoid,
                    backgroundColor: PixelTheme.neonGreen,
                    padding: 10,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onKey();
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                if (hasPick) ...[
                  TerminalButton(
                    text: 'LOCKPICK (${player.lockpicks}) • 60%',
                    borderColor: PixelTheme.chestGold,
                    textColor: PixelTheme.chestGold,
                    padding: 10,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onLockpick();
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                Row(
                  children: [
                    Expanded(
                      child: TerminalButton(
                        text: 'PRY OPEN • 35%',
                        borderColor: PixelTheme.alertRed,
                        textColor: PixelTheme.alertRed,
                        padding: 10,
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          onPry();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TerminalButton(
                        text: 'LEAVE',
                        borderColor: PixelTheme.textMuted,
                        textColor: PixelTheme.textMuted,
                        padding: 10,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ),
                  ],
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
    final effectiveColor = accentColor ?? AppTheme.terminalGreen;

    return Center(
      child: Material(
        color: AppTheme.transparent,
        child: TerminalContainer(
          width: 380,
          padding: const EdgeInsets.all(16),
          borderColor: effectiveColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title.toUpperCase(),
                style: AppTheme.retroText(
                  color: effectiveColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Divider(color: effectiveColor.withValues(alpha: 0.4), height: 1),
              const SizedBox(height: 16),
              Text(
                message,
                style: AppTheme.retroText(
                  color: AppTheme.white,
                  fontSize: 12,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  if (cancelText != null) ...[
                    Expanded(
                      child: TerminalButton(
                        text: cancelText!,
                        padding: 10,
                        borderColor: AppTheme.grey,
                        textColor: AppTheme.grey,
                        onPressed: onCancel ?? () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: TerminalButton(
                      text: confirmText,
                      padding: 10,
                      borderColor: effectiveColor,
                      textColor: effectiveColor,
                      onPressed: onConfirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

