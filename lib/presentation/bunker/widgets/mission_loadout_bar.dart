import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';
import '../../../engine/bunker_manager.dart';

/// 5-slot supply loadout bar (`STIM`, `PSY`, `VOD`) for the deploy step.
class MissionLoadoutBar extends StatelessWidget {
  final BunkerManager bunker;
  final int packedStimpaks;
  final int packedPsychos;
  final int packedVodkas;
  final int packedKeys;
  final int packedLockpicks;
  final ValueChanged<int> onStimpaksChanged;
  final ValueChanged<int> onPsychosChanged;
  final ValueChanged<int> onVodkasChanged;
  final ValueChanged<int>? onKeysChanged;
  final ValueChanged<int>? onLockpicksChanged;

  const MissionLoadoutBar({
    super.key,
    required this.bunker,
    required this.packedStimpaks,
    required this.packedPsychos,
    required this.packedVodkas,
    this.packedKeys = 0,
    this.packedLockpicks = 0,
    required this.onStimpaksChanged,
    required this.onPsychosChanged,
    required this.onVodkasChanged,
    this.onKeysChanged,
    this.onLockpicksChanged,
  });

  int get _totalPacked => packedStimpaks + packedPsychos + packedVodkas;
  int get _totalTools => packedKeys + packedLockpicks;

  @override
  Widget build(BuildContext context) {
    final stimStock = bunker.getStashItemCount('c_medkit');
    final psyStock = bunker.getStashItemCount('c_psycho');
    final vodStock = bunker.getStashItemCount('c_vodka');
    final keyStock = bunker.getStashItemCount('c_key');
    final pickStock = bunker.getStashItemCount('c_lockpick');
    final canAddMore = _totalPacked < 5;
    final canAddTool = _totalTools < 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PACKED SUPPLIES (LOST IF QUIT/DEAD)',
              style: AppTheme.retroText(
                color: PixelTheme.warningAmber,
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '$_totalPacked / 5',
              style: AppTheme.retroText(
                color: _totalPacked == 5
                    ? PixelTheme.neonGreen
                    : PixelTheme.elevatorCyan,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            _LoadoutSlotControl(
              label: 'STIM',
              count: packedStimpaks,
              stock: stimStock,
              color: PixelTheme.neonGreen,
              canAddMore: canAddMore,
              onDec: () => onStimpaksChanged(packedStimpaks - 1),
              onInc: () => onStimpaksChanged(packedStimpaks + 1),
            ),
            const SizedBox(width: 6),
            _LoadoutSlotControl(
              label: 'PSY',
              count: packedPsychos,
              stock: psyStock,
              color: PixelTheme.alertRed,
              canAddMore: canAddMore,
              onDec: () => onPsychosChanged(packedPsychos - 1),
              onInc: () => onPsychosChanged(packedPsychos + 1),
            ),
            const SizedBox(width: 6),
            _LoadoutSlotControl(
              label: 'VOD',
              count: packedVodkas,
              stock: vodStock,
              color: PixelTheme.elevatorCyan,
              canAddMore: canAddMore,
              onDec: () => onVodkasChanged(packedVodkas - 1),
              onInc: () => onVodkasChanged(packedVodkas + 1),
            ),
          ],
        ),
        if (onKeysChanged != null && onLockpicksChanged != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                'TOOL BELT ($_totalTools/2):',
                style: AppTheme.retroText(
                  color: PixelTheme.textMuted,
                  fontSize: 8.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 6),
              _LoadoutSlotControl(
                label: 'KEY',
                count: packedKeys,
                stock: keyStock,
                color: PixelTheme.warningAmber,
                canAddMore: canAddTool,
                onDec: () => onKeysChanged!(packedKeys - 1),
                onInc: () => onKeysChanged!(packedKeys + 1),
              ),
              const SizedBox(width: 6),
              _LoadoutSlotControl(
                label: 'PICK',
                count: packedLockpicks,
                stock: pickStock,
                color: PixelTheme.chestGold,
                canAddMore: canAddTool,
                onDec: () => onLockpicksChanged!(packedLockpicks - 1),
                onInc: () => onLockpicksChanged!(packedLockpicks + 1),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LoadoutSlotControl extends StatelessWidget {
  final String label;
  final int count;
  final int stock;
  final Color color;
  final bool canAddMore;
  final VoidCallback onDec;
  final VoidCallback onInc;

  const _LoadoutSlotControl({
    required this.label,
    required this.count,
    required this.stock,
    required this.color,
    required this.canAddMore,
    required this.onDec,
    required this.onInc,
  });

  @override
  Widget build(BuildContext context) {
    final canDec = count > 0;
    final canInc = canAddMore && count < stock;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppTheme.bgBlack,
          border: Border.all(
            color: count > 0 ? color : PixelTheme.borderPixel,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: AppTheme.retroText(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'STK:$stock',
                  style: AppTheme.retroText(
                    color: PixelTheme.textMuted,
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: canDec ? onDec : null,
                    child: Container(
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PixelTheme.roomUnrevealed,
                        border: Border.all(
                          color: canDec
                              ? PixelTheme.textMuted
                              : PixelTheme.borderPixel,
                        ),
                      ),
                      child: Text(
                        '-',
                        style: AppTheme.retroText(
                          color:
                              canDec ? AppTheme.white : PixelTheme.borderPixel,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(
                        color: count > 0 ? color : PixelTheme.borderPixel,
                      ),
                    ),
                  ),
                  child: Text(
                    '$count',
                    style: AppTheme.retroText(
                      color: count > 0 ? color : PixelTheme.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: canInc ? onInc : null,
                    child: Container(
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PixelTheme.roomUnrevealed,
                        border: Border.all(
                          color: canInc
                              ? PixelTheme.neonGreen
                              : PixelTheme.borderPixel,
                        ),
                      ),
                      child: Text(
                        '+',
                        style: AppTheme.retroText(
                          color: canInc
                              ? PixelTheme.neonGreen
                              : PixelTheme.borderPixel,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Portrait-grid scout card used when deploying in narrow/portrait viewports.
class PortraitScoutTile extends StatelessWidget {
  final BunkerManager bunker;
  final ScoutStarter starter;
  final VoidCallback onTap;

  const PortraitScoutTile({
    super.key,
    required this.bunker,
    required this.starter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = bunker.isStarterUnlocked(starter);
    final stats = bunker.statsFor(starter.id);
    final available = unlocked && stats.isAvailable;
    final isSelected = bunker.selectedStarterId == starter.id;
    final borderColor = !available
        ? PixelTheme.borderPixel
        : (isSelected ? PixelTheme.neonGreen : PixelTheme.textMuted);

    return InkWell(
      onTap: available ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? PixelTheme.neonGreen.withValues(alpha: 0.14)
              : AppTheme.bgBlack,
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: ColorFiltered(
                  colorFilter: available
                      ? const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.dst,
                        )
                      : const ColorFilter.mode(
                          Colors.black87,
                          BlendMode.srcATop,
                        ),
                  child: Image.asset(
                    starter.portraitAsset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.none,
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              color: PixelTheme.roomUnrevealed,
              child: Text(
                !unlocked
                    ? '${starter.name} 🔒'
                    : (!stats.isAvailable
                          ? '${stats.condition.name.toUpperCase()} (${stats.recoveryRunsLeft}R)'
                          : starter.name),
                style: AppTheme.retroText(
                  fontSize: 9.5,
                  color: isSelected
                      ? PixelTheme.neonGreen
                      : (available ? AppTheme.white : PixelTheme.warningAmber),
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
