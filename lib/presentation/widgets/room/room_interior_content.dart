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
  final bool showBossAura;
  final bool canPowerStrike;
  final VoidCallback? onPowerStrike;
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
    this.showBossAura = false,
    this.canPowerStrike = false,
    this.onPowerStrike,
    this.scrapBannerText,
    required this.onSearchScrap,
    this.onTriggerEvent,
  });

  static String assetForEvent(RoomEventType? type) => switch (type) {
        RoomEventType.lockedSafe => 'assets/images/props/locked_safe.png',
        RoomEventType.extractionBeacon =>
          'assets/images/props/extraction_beacon.png',
        RoomEventType.rescueTarget => 'assets/images/props/rescue_survivor.png',
        RoomEventType.fieldTrader => 'assets/images/props/rescue_survivor.png',
        RoomEventType.scavengeCache => 'assets/images/props/supply_cache.png',
        _ => 'assets/images/props/med_cabinet.png',
      };

  static const String scrapPileAsset = 'assets/images/props/scrap_pile.png';
  static const String bossCacheAsset = 'assets/images/props/boss_cache.png';

  @override
  Widget build(BuildContext context) {
    if (room.scrapPile != null) {
      final scrap = room.scrapPile!;
      final isBossLoot = room.type == RoomType.bossChamber;
      final activeColor =
          isBossLoot ? PixelTheme.warningAmber : PixelTheme.chestGold;
      final asset = isBossLoot ? bossCacheAsset : scrapPileAsset;
      final spriteW = isBossLoot ? 60.0 : 69.0;
      final spriteH = isBossLoot ? 34.0 : 34.0;

      Widget propImg = Image.asset(
        asset,
        width: spriteW,
        height: spriteH,
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        filterQuality: FilterQuality.none,
      );
      if (scrap.isSearched) {
        propImg = Opacity(opacity: 0.40, child: propImg);
      }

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
            const SizedBox(height: 2),
            propImg,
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
        showBossAura: showBossAura,
        canPowerStrike: canPowerStrike,
        onPowerStrike: onPowerStrike,
      );
    }

    if (room.hasUnresolvedEvent) {
      final (label, color, w, h) = switch (room.eventType) {
        RoomEventType.lockedSafe => (
            'OPEN SAFE',
            PixelTheme.warningAmber,
            32.5,
            37.0,
          ),
        RoomEventType.extractionBeacon => (
            'SIGNAL BEACON',
            PixelTheme.neonGreen,
            38.0,
            54.0,
          ),
        RoomEventType.rescueTarget => (
            'RESCUE SURVIVOR',
            PixelTheme.neonGreen,
            45.0,
            48.0,
          ),
        RoomEventType.fieldTrader => (
            'FIELD TRADER',
            PixelTheme.chestGold,
            45.0,
            48.0,
          ),
        RoomEventType.scavengeCache => (
            'SUPPLY CACHE',
            PixelTheme.chestGold,
            37.5,
            40.0,
          ),
        _ => (
            'MED CABINET',
            PixelTheme.elevatorCyan,
            34.5,
            36.0,
          ),
      };
      return GestureDetector(
        onTap: isActive ? onTriggerEvent : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
            const SizedBox(height: 2),
            Image.asset(
              assetForEvent(room.eventType),
              width: w,
              height: h,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.none,
              color: room.eventType == RoomEventType.fieldTrader
                  ? PixelTheme.chestGold.withValues(alpha: 0.72)
                  : null,
              colorBlendMode: room.eventType == RoomEventType.fieldTrader
                  ? BlendMode.modulate
                  : null,
            ),
          ],
        ),
      );
    }

    return const SizedBox(width: 48);
  }
}
