import 'package:material_ui/material_ui.dart';
import '../../../core/app_theme.dart';
import '../../../domain/vault_models.dart';
import 'pixel_item_icon.dart';
import 'terminal_container.dart';

class ItemGridCard extends StatelessWidget {
  final Item item;
  final VoidCallback? onTap;
  final bool isEquipped;
  final String? actionLabel;
  final Color? actionColor;

  const ItemGridCard({
    super.key,
    required this.item,
    required this.onTap,
    this.isEquipped = false,
    this.actionLabel,
    this.actionColor,
  });

  IconData _getIconForType(String? type) {
    if (type == 'consumable' || type == 'food' || type == 'psycho') {
      return Icons.medical_services;
    }
    if (type == 'stealth') return Icons.visibility_off;
    if (type == 'key') return Icons.vpn_key;
    if (type == 'armor') return Icons.security;
    if (type == 'scrap') return Icons.recycling;
    if (type == 'material' || type == 'burial') return Icons.science;
    return Icons.handyman;
  }

  @override
  Widget build(BuildContext context) {
    String statText = "";
    if (item.type == 'consumable') {
      statText = "HEAL: +50 HP";
    } else if (item.type == 'psycho') {
      statText = "+30% DMG (3R)";
    } else if (item.type == 'vodka') {
      statText = "+30% IMMUN (3R)";
    } else if (item.type == 'buffout') {
      statText = "CURE ADDICT";
    } else if (item.type == 'stealth') {
      statText = "BYPASS";
    } else if (item.type == 'key') {
      statText = "UNLOCK SAFE";
    } else if (item.type == 'food') {
      final risk = item.maxStat ?? 0;
      statText = risk > 0
          ? "+${item.minStat} HP ($risk% SICK)"
          : "+${item.minStat} HP (SAFE)";
    } else if (item.type == 'weapon') {
      statText = "DMG: ${item.minStat}-${item.maxStat}";
    } else if (item.type == 'armor') {
      statText = "DR: ${item.minStat}-${item.maxStat ?? item.minStat}";
    } else if (item.type == 'scrap') {
      statText = "VALUE: ${item.value}";
    } else if (item.type == 'material' || item.type == 'burial') {
      statText = "BUNKER LOOT";
    }

    String imagePath = item.imagePath ?? 'assets/images/items/${item.id}.png';
    Color itemColor = AppTheme.tierColor(item.tier);

    return InkWell(
      onTap: onTap,
      child: TerminalContainer(
        padding: const EdgeInsets.all(8),
        borderColor: isEquipped
            ? AppTheme.alertRed
            : itemColor.withValues(alpha: 0.5),
        borderWidth: isEquipped ? 2.0 : 1.0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              item.name.toUpperCase(),
              style: AppTheme.retroText(
                color: itemColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.none,
                      errorBuilder: (context, error, stackTrace) {
                        if (PixelItemIcon.supports(item.type)) {
                          return PixelItemIcon(
                            type: item.type,
                            color: itemColor,
                            size: 36,
                          );
                        }
                        return Icon(
                          _getIconForType(item.type),
                          color: itemColor.withValues(alpha: 0.8),
                          size: 36,
                        );
                      },
                    ),
                  ),
                  if (item.isStackable && item.quantity > 1)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        color: AppTheme.bgBlack,
                        child: Text(
                          "x${item.quantity}",
                          style: AppTheme.retroText(
                            color: itemColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  if (isEquipped)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        color: AppTheme.alertRed,
                        child: Text(
                          "EQ",
                          style: AppTheme.retroText(
                            color: AppTheme.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  if (!isEquipped && actionLabel != null)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        color: actionColor ?? AppTheme.terminalGreen,
                        child: Text(
                          actionLabel!,
                          style: AppTheme.retroText(
                            color: AppTheme.bgBlack,
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              statText,
              style: AppTheme.retroText(
                color: AppTheme.white.withValues(alpha: 0.7),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

