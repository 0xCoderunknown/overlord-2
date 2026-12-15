import 'package:material_ui/material_ui.dart';
import '../../core/app_theme.dart';
import '../../domain/vault_models.dart';

/// Compact horizontal loadout card for the equipped weapon or armor slot.
class BackpackEquippedCard extends StatelessWidget {
  final Item item;

  const BackpackEquippedCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final tierColor = AppTheme.tierColor(item.tier);
    final statText = item.type == 'weapon'
        ? 'DMG: ${item.minStat}-${item.maxStat}'
        : 'DR: ${item.minStat}-${item.maxStat}';
    final imagePath = item.imagePath ?? 'assets/images/items/${item.id}.png';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgBlack,
        border: Border.all(color: AppTheme.terminalGreen, width: 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
              errorBuilder: (context, error, stackTrace) => Icon(
                item.type == 'weapon' ? Icons.handyman : Icons.security,
                color: tierColor.withValues(alpha: 0.8),
                size: 32,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name.toUpperCase(),
                  style: AppTheme.retroText(
                    color: tierColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  statText,
                  style: AppTheme.retroText(
                    color: AppTheme.terminalGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
