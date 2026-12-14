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
      final hasKey = controller.player.keys > 0;
      showDialog(
        context: context,
        builder: (ctx) => EventModal(
          title: 'SEALED FLOOR SAFE',
          message: hasKey
              ? 'Heavy steel safe. Use 1 Master Key for guaranteed Tier 2-3 salvage, or force it open at your own risk.'
              : 'Heavy steel safe. No Master Keys left—you can try forcing the latch open (50% trap risk).',
          confirmText: hasKey
              ? 'USE MASTER KEY (${controller.player.keys})'
              : 'FORCE LOCK (RISKY)',
          cancelText: hasKey ? 'FORCE LOCK (RISKY)' : 'LEAVE',
          accentColor: PixelTheme.warningAmber,
          onConfirm: () {
            Navigator.of(ctx).pop();
            controller.resolveRoomEvent(useKey: hasKey);
          },
          onCancel: () {
            Navigator.of(ctx).pop();
            if (hasKey) {
              controller.resolveRoomEvent(useKey: false);
            }
          },
        ),
      );
    }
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

