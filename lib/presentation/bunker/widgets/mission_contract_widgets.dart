import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../data/game_database.dart';
import '../../../domain/models.dart';
import '../../../engine/bunker_manager.dart';

class MissionContractBoard extends StatelessWidget {
  final ValueChanged<ExpeditionContract> onSelectContract;
  final BunkerManager? bunkerManager;

  const MissionContractBoard({
    super.key,
    required this.onSelectContract,
    this.bunkerManager,
  });

  static Color hazardColor(int level) => switch (level) {
        >= 4 => AppTheme.alertRed,
        3 => AppTheme.orangeAccent,
        2 => PixelTheme.warningAmber,
        _ => PixelTheme.neonGreen,
      };

  static String hazardLabel(int level) => switch (level) {
        >= 4 => 'DEATH',
        3 => 'HARD',
        2 => 'MEDIUM',
        _ => 'EASY',
      };

  @override
  Widget build(BuildContext context) {
    final contracts = GameDatabase.contracts;
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildContractCard(contracts[0])),
                const SizedBox(width: 10),
                Expanded(child: _buildContractCard(contracts[1])),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildContractCard(contracts[2])),
                const SizedBox(width: 10),
                Expanded(child: _buildContractCard(contracts[3])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContractCard(ExpeditionContract contract) {
    final unlocked = bunkerManager?.isContractUnlocked(contract) ?? true;
    final lockReason = unlocked
        ? ''
        : (bunkerManager?.contractLockReason(contract) ?? 'LOCKED');
    final color = unlocked ? hazardColor(contract.hazardLevel) : AppTheme.grey;
    final label = hazardLabel(contract.hazardLevel);

    return InkWell(
      onTap: unlocked ? () => onSelectContract(contract) : null,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.bgBlack,
          border: Border.all(
            color: unlocked ? color : PixelTheme.borderPixel,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                border: Border.all(color: color),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTheme.retroText(
                      color: color,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '★' * contract.hazardLevel,
                    style: AppTheme.retroText(
                      color: color,
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    contract.title,
                    style: AppTheme.retroText(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    unlocked
                        ? contract.subtitle.toUpperCase()
                        : 'LOCKED: $lockReason',
                    style: AppTheme.retroText(
                      color: unlocked ? AppTheme.grey : PixelTheme.warningAmber,
                      fontSize: 10,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (unlocked && contract.lootFocus.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      'LOOT: ${contract.lootFocus}',
                      style: AppTheme.retroText(
                        color: PixelTheme.elevatorCyan,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              unlocked ? Icons.chevron_right : Icons.lock,
              color: unlocked ? color : PixelTheme.borderPixel,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
