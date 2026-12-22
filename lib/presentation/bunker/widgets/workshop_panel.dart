import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/vault_models.dart';
import '../../../engine/bunker_manager.dart';
import '../../widgets/terminal/pixel_item_icon.dart';
import '../../widgets/terminal/terminal_container.dart';
import 'trader_panel.dart';

/// Vault 42 **Shady Trader (Caps)** & **Workshop (Scrap)** shell.
class WorkshopPanel extends StatefulWidget {
  final BunkerManager bunker;

  const WorkshopPanel({super.key, required this.bunker});

  @override
  State<WorkshopPanel> createState() => _WorkshopPanelState();
}

class _WorkshopPanelState extends State<WorkshopPanel> {
  bool _isTraderTab = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.bunker.ensureTraderHourCurrent();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bunker = widget.bunker;
    return TerminalContainer(
      borderColor:
          _isTraderTab ? PixelTheme.chestGold : PixelTheme.elevatorCyan,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TabPill(
                    label: 'SHADY TRADER • CAPS',
                    selected: _isTraderTab,
                    color: PixelTheme.chestGold,
                    onTap: () => setState(() => _isTraderTab = true),
                  ),
                  const SizedBox(width: 8),
                  _TabPill(
                    label: 'WORKSHOP • SCRAP',
                    selected: !_isTraderTab,
                    color: PixelTheme.elevatorCyan,
                    onTap: () => setState(() => _isTraderTab = false),
                  ),
                ],
              ),
              Text(
                'CAPS: ${bunker.caps}  •  SCRAP: ${bunker.scrap}',
                style: AppTheme.retroText(
                  color: PixelTheme.neonGreen,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_isTraderTab) ...[
            TraderPanel(bunker: bunker),
          ] else ...[
            Text(
              'Spend universal Scrap to craft reliable field supplies anytime.',
              style: AppTheme.retroText(
                color: PixelTheme.textMuted,
                fontSize: 9.5,
              ),
            ),
            const SizedBox(height: 10),
            for (final r in BunkerWorkshopExtension.recipes) ...[
              _WorkshopCard(bunker: bunker, recipe: r),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : AppTheme.bgBlack,
          border: Border.all(
            color: selected ? color : PixelTheme.borderPixel,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.retroText(
            color: selected ? color : PixelTheme.textMuted,
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _WorkshopCard extends StatelessWidget {
  final BunkerManager bunker;
  final WorkshopRecipe recipe;

  const _WorkshopCard({required this.bunker, required this.recipe});

  static String _iconTypeFor(String itemId) => switch (itemId) {
        'c_lockpick' => 'lockpick',
        'c_key' => 'key',
        'c_vodka' => 'vodka',
        'c_psycho' => 'psycho',
        _ => 'medkit',
      };

  static Color _accentFor(String itemId) => switch (itemId) {
        'c_lockpick' => PixelTheme.warningAmber,
        'c_key' => PixelTheme.chestGold,
        'c_vodka' => PixelTheme.elevatorCyan,
        'c_psycho' => PixelTheme.alertRed,
        _ => PixelTheme.neonGreen,
      };

  @override
  Widget build(BuildContext context) {
    final stock = bunker.getStashItemCount(recipe.itemId);
    final isFull = stock >= GameConfig.maxStashQuantity;
    final canAct = !isFull && bunker.scrap >= recipe.scrapCost;
    final accent = _accentFor(recipe.itemId);
    final iconType = _iconTypeFor(recipe.itemId);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.bgBlack,
        border: Border.all(
          color:
              canAct ? accent.withValues(alpha: 0.65) : PixelTheme.borderPixel,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: PixelTheme.roomVoid,
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: iconType == 'medkit'
                ? Image.asset(
                    'assets/images/items/medkit.png',
                    width: 28,
                    height: 28,
                    filterQuality: FilterQuality.none,
                  )
                : PixelItemIcon(type: iconType, color: accent, size: 28),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.label.toUpperCase(),
                  style: AppTheme.retroText(
                    color: AppTheme.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  recipe.effectText,
                  style: AppTheme.retroText(
                    color: PixelTheme.textMuted,
                    fontSize: 9.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'OWNED: $stock/${GameConfig.maxStashQuantity}',
                  style: AppTheme.retroText(
                    color:
                        isFull ? PixelTheme.warningAmber : PixelTheme.neonGreen,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              backgroundColor: canAct
                  ? PixelTheme.elevatorCyan.withValues(alpha: 0.16)
                  : Colors.transparent,
              side: BorderSide(
                color:
                    canAct ? PixelTheme.elevatorCyan : PixelTheme.borderPixel,
              ),
              shape: const RoundedRectangleBorder(),
            ),
            onPressed: canAct ? () => bunker.craftSupply(recipe.itemId) : null,
            child: Text(
              isFull ? 'FULL' : 'CRAFT\n${recipe.scrapCost} SCRAP',
              textAlign: TextAlign.center,
              style: AppTheme.retroText(
                color:
                    canAct ? PixelTheme.elevatorCyan : PixelTheme.borderPixel,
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
