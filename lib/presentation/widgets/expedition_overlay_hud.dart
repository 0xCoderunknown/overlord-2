import 'package:material_ui/material_ui.dart';
import '../../core/pixel_theme.dart';
import '../../domain/models.dart';

/// Floating translucent corner HUD pills overlaid on the full-screen building viewport.
class ExpeditionOverlayHud extends StatelessWidget {
  final ScoutCharacter player;
  final bool canExtract;
  final VoidCallback? onBack;
  final VoidCallback onTapBackpack;
  final VoidCallback onTapMedkit;
  final VoidCallback onTapExtract;

  const ExpeditionOverlayHud({
    super.key,
    required this.player,
    required this.canExtract,
    required this.onTapBackpack,
    required this.onTapMedkit,
    required this.onTapExtract,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final hasItems = player.backpack.isNotEmpty;
    final canHeal = player.canEmergencyHeal;

    return Stack(
      children: [
        // Top-left: Back + Scout Name + Coins + Keys
        Positioned(
          top: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: PixelTheme.pixelBox(
              background: PixelTheme.roomVoid.withValues(alpha: 0.88),
              borderColor: PixelTheme.borderPixel,
              borderWidth: 1.5,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onBack != null) ...[
                  InkWell(
                    onTap: onBack,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.arrow_back,
                        color: PixelTheme.neonGreen,
                        size: 16,
                      ),
                    ),
                  ),
                ],
                Text(
                  player.name.toUpperCase(),
                  style: PixelTheme.pixelStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: PixelTheme.neonGreen,
                  ),
                ),
                if (player.psychoActive) ...[
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 1,
                    ),
                    color: PixelTheme.alertRed,
                    child: Text(
                      'PSY',
                      style: PixelTheme.pixelStyle(
                        fontSize: 7.5,
                        fontWeight: FontWeight.bold,
                        color: PixelTheme.roomVoid,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                Text(
                  'C:${player.gold}',
                  style: PixelTheme.pixelStyle(
                    fontSize: 11,
                    color: PixelTheme.chestGold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'K:${player.keys}',
                  style: PixelTheme.pixelStyle(
                    fontSize: 11,
                    color: PixelTheme.warningAmber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom-right: Backpack + conditional Med + conditional Extract
        Positioned(
          bottom: 8,
          right: 8,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canHeal) ...[
                _OverlayPillButton(
                  icon: Icons.medical_services,
                  label: 'MED +50 (${player.medkits})',
                  color: PixelTheme.elevatorCyan,
                  borderColor: PixelTheme.elevatorCyan,
                  onTap: onTapMedkit,
                ),
                const SizedBox(width: 6),
              ],
              _OverlayPillButton(
                icon: Icons.backpack,
                label: 'BACKPACK (${player.backpack.length})',
                color: hasItems ? PixelTheme.neonGreen : PixelTheme.textLight,
                borderColor:
                    hasItems ? PixelTheme.neonGreen : PixelTheme.borderPixel,
                onTap: onTapBackpack,
              ),
              if (canExtract) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: onTapExtract,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: PixelTheme.pixelBox(
                      background: PixelTheme.neonGreen,
                      borderColor: PixelTheme.neonGreen,
                      borderWidth: 1.5,
                    ),
                    child: Text(
                      'EXTRACT +${player.gold}C',
                      style: PixelTheme.pixelStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: PixelTheme.roomVoid,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _OverlayPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;

  const _OverlayPillButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: PixelTheme.pixelBox(
          background: PixelTheme.roomVoid.withValues(alpha: 0.90),
          borderColor: borderColor,
          borderWidth: 1.5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 6),
            Text(
              label,
              style: PixelTheme.pixelStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
