import 'package:material_ui/material_ui.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';
import 'room_enemy_view.dart';

class RoomInteriorContent extends StatelessWidget {
  final Room room;
  final bool isActive;
  final bool enemyFacesLeft;
  final bool isShakingEnemy;
  final String? enemyDamagePopup;
  final bool isEnemyAggroed;
  final bool isEnemyLyingOnGround;
  final bool isAttackingEnemy;
  final String? scrapBannerText;
  final VoidCallback onSearchScrap;
  final VoidCallback? onTriggerEvent;

  const RoomInteriorContent({
    super.key,
    required this.room,
    required this.isActive,
    required this.enemyFacesLeft,
    required this.isShakingEnemy,
    this.enemyDamagePopup,
    required this.isEnemyAggroed,
    required this.isEnemyLyingOnGround,
    this.isAttackingEnemy = false,
    this.scrapBannerText,
    required this.onSearchScrap,
    this.onTriggerEvent,
  });

  @override
  Widget build(BuildContext context) {
    if (room.scrapPile != null) {
      final scrap = room.scrapPile!;
      final isBossLoot = room.type == RoomType.bossChamber;
      final activeColor =
          isBossLoot ? PixelTheme.warningAmber : PixelTheme.chestGold;
      return GestureDetector(
        onTap: (isActive && !scrap.isSearched) ? onSearchScrap : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isActive && scrapBannerText != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                color: PixelTheme.roomVoid.withValues(alpha: 0.95),
                child: Text(
                  scrapBannerText!,
                  style: PixelTheme.pixelStyle(
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                    color: PixelTheme.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 2),
            ],
            Icon(
              isBossLoot ? Icons.workspace_premium : Icons.hardware,
              color: scrap.isSearched ? PixelTheme.borderPixel : activeColor,
              size: isBossLoot ? 36 : 32,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: PixelTheme.roomVoid.withValues(alpha: 0.9),
              child: Text(
                scrap.isSearched
                    ? 'CLEARED SCRAP'
                    : (isBossLoot ? 'BOSS CACHE' : 'TAP TO SEARCH'),
                style: PixelTheme.pixelStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                  color: scrap.isSearched ? PixelTheme.borderPixel : activeColor,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (room.enemy != null) {
      return RoomEnemyView(
        enemy: room.enemy!,
        isShaking: isShakingEnemy,
        damagePopup: enemyDamagePopup,
        facesLeft: enemyFacesLeft,
        isAggroed: isEnemyAggroed,
        isLyingOnGround: isEnemyLyingOnGround,
        isAttacking: isAttackingEnemy,
      );
    }

    if (room.hasUnresolvedEvent) {
      final (icon, label, color) = switch (room.eventType) {
        RoomEventType.lockedSafe => (
            Icons.lock,
            'OPEN SAFE',
            PixelTheme.warningAmber,
          ),
        RoomEventType.extractionBeacon => (
            Icons.cell_tower,
            'SIGNAL BEACON',
            PixelTheme.neonGreen,
          ),
        RoomEventType.rescueTarget => (
            Icons.person_pin,
            'RESCUE SURVIVOR',
            PixelTheme.neonGreen,
          ),
        RoomEventType.scavengeCache => (
            Icons.inventory_2,
            'SUPPLY CACHE',
            PixelTheme.chestGold,
          ),
        _ => (
            Icons.medical_services,
            'MED CABINET',
            PixelTheme.elevatorCyan,
          ),
      };
      return GestureDetector(
        onTap: isActive ? onTriggerEvent : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: PixelTheme.roomVoid.withValues(alpha: 0.9),
              child: Text(
                label,
                style: PixelTheme.pixelStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox(width: 48);
  }
}
