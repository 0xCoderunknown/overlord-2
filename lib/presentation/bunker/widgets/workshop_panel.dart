import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../engine/bunker_manager.dart';
import '../../widgets/terminal/terminal_container.dart';

/// Bunker Workshop panel: spend **Caps** (instant vendor) or **Scrap** (+ optional
/// Medbay materials) to buy/craft Lockpicks, Master Keys, Stimpaks, Vodka, and Psycho.
class WorkshopPanel extends StatelessWidget {
  final BunkerManager bunker;

  const WorkshopPanel({super.key, required this.bunker});

  @override
  Widget build(BuildContext context) {
    return TerminalContainer(
      borderColor: PixelTheme.chestGold,
      padding: const EdgeInsets.all(14),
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
                'WORKSHOP & VENDOR',
                style: AppTheme.retroText(
                  color: PixelTheme.chestGold,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'CAPS: ${bunker.caps}  •  SCRAP: ${bunker.scrap}',
                style: AppTheme.retroText(
                  color: PixelTheme.elevatorCyan,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final r in BunkerWorkshopExtension.recipes) ...[
            _RecipeRow(bunker: bunker, recipe: r),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _RecipeRow extends StatelessWidget {
  final BunkerManager bunker;
  final WorkshopRecipe recipe;

  const _RecipeRow({required this.bunker, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final stock = bunker.getStashItemCount(recipe.itemId);
    final hasMat = recipe.materialId == null ||
        bunker.getStashItemCount(recipe.materialId!) > 0;
    final canBuy = bunker.caps >= recipe.capsCost && stock < 25;
    final canCraft =
        bunker.scrap >= recipe.scrapCost && hasMat && stock < 25;
    final matLabel = switch (recipe.materialId) {
      'med_syringe' => '+1 SYR',
      'med_herb' => '+1 HRB',
      'chem_expired' => '+1 CHM',
      _ => '',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.bgBlack,
        border: Border.all(color: PixelTheme.borderPixel),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.label,
                  style: AppTheme.retroText(
                    color: AppTheme.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'STOCK: $stock',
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
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              backgroundColor:
                  canBuy ? PixelTheme.roomUnrevealed : Colors.transparent,
              side: BorderSide(
                color: canBuy ? PixelTheme.chestGold : PixelTheme.borderPixel,
              ),
              shape: const RoundedRectangleBorder(),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: canBuy ? () => bunker.buySupply(recipe.itemId) : null,
            child: Text(
              'BUY ${recipe.capsCost}C',
              style: AppTheme.retroText(
                color: canBuy ? PixelTheme.chestGold : PixelTheme.borderPixel,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              backgroundColor:
                  canCraft ? PixelTheme.roomUnrevealed : Colors.transparent,
              side: BorderSide(
                color: canCraft ? PixelTheme.neonGreen : PixelTheme.borderPixel,
              ),
              shape: const RoundedRectangleBorder(),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: canCraft ? () => bunker.craftSupply(recipe.itemId) : null,
            child: Text(
              'CRAFT ${recipe.scrapCost}S$matLabel',
              style: AppTheme.retroText(
                color: canCraft ? PixelTheme.neonGreen : PixelTheme.borderPixel,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
