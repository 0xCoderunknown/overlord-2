import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';
import '../../../engine/bunker_manager.dart';

class LandscapeScoutRow extends StatelessWidget {
  final BunkerManager bunker;
  final ScoutStarter starter;
  final VoidCallback? onTap;

  const LandscapeScoutRow({
    super.key,
    required this.bunker,
    required this.starter,
    this.onTap,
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? PixelTheme.neonGreen.withValues(alpha: 0.14)
              : AppTheme.bgBlack,
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              height: 34,
              child: ColorFiltered(
                colorFilter: available
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : const ColorFilter.mode(Colors.black54, BlendMode.srcATop),
                child: Image.asset(
                  starter.portraitAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                starter.name,
                style: AppTheme.retroText(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? PixelTheme.neonGreen
                      : (available ? AppTheme.white : AppTheme.grey),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              !unlocked
                  ? 'LOCKED'
                  : (!stats.isAvailable
                        ? '${stats.condition.name.toUpperCase()} (${stats.recoveryRunsLeft}R)'
                        : '${starter.maxHp}HP • L${stats.level}'),
              style: AppTheme.retroText(
                fontSize: 9.5,
                color: available
                    ? PixelTheme.elevatorCyan
                    : PixelTheme.warningAmber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SelectedScoutDossier extends StatelessWidget {
  final ScoutStarter selected;
  final CharacterStats stats;

  const SelectedScoutDossier({
    super.key,
    required this.selected,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: PixelTheme.roomVoid,
                  border: Border.all(color: PixelTheme.neonGreen),
                ),
                child: Image.asset(
                  selected.portraitAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected.name.toUpperCase(),
                      style: AppTheme.retroText(
                        color: PixelTheme.neonGreen,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${selected.title.toUpperCase()} • ${selected.maxHp} HP',
                      style: AppTheme.retroText(
                        color: PixelTheme.elevatorCyan,
                        fontSize: 9.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'LVL ${stats.level} • ${stats.runs} RUNS • ${stats.kills} KILLS',
                      style: AppTheme.retroText(
                        color: PixelTheme.textMuted,
                        fontSize: 9,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (selected.trait != ScoutTrait.none)
                      Text(
                        '${selected.trait.label}: ${selected.trait.shortEffect}',
                        style: AppTheme.retroText(
                          color: PixelTheme.warningAmber,
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            selected.bio,
            style: AppTheme.retroText(
              color: AppTheme.white,
              fontSize: 9.5,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            color: PixelTheme.roomVoid,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WPN: ${selected.weapon.name} (${selected.weapon.statDescription})',
                  style: AppTheme.retroText(
                    color: PixelTheme.chestGold,
                    fontSize: 9.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'ARM: ${selected.armor.name} (${selected.armor.statDescription})',
                  style: AppTheme.retroText(
                    color: PixelTheme.textMuted,
                    fontSize: 9.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
