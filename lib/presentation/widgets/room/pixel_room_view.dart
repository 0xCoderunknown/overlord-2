import 'package:material_ui/material_ui.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';
import '../../../engine/banter_engine.dart';
import '../../../engine/combat_engine.dart';
import 'building_layout_metrics.dart';
import 'in_room_combat_bar.dart';
import 'rickety_elevator_view.dart';
import 'room_background_view.dart';
import 'room_interior_content.dart';

class PixelRoomView extends StatelessWidget {
  final Room room;
  final bool isActive;
  final bool isMoveTarget;
  final ScoutCharacter player;
  final CombatEngine? combat;
  final bool isShakingHero;
  final bool isShakingEnemy;
  final String? heroDamagePopup;
  final String? enemyDamagePopup;
  final bool isScoutOnLeft;
  final bool isScoutFacingRight;
  final bool isScoutWalking;
  final bool isEnemyAggroed;
  final bool isEnemyLyingOnGround;
  final bool isAttackingEnemy;
  final bool showBossAura;
  final bool canPowerStrike;
  final VoidCallback? onPowerStrike;
  final bool isHeroLyingOnGround;
  final String? scrapBannerText;
  final String? eventLog;
  final BanterExchange? banter;
  final bool isHeroReplyingToBanter;
  final bool hidePendingReveal;
  final bool isUnderground;
  final VoidCallback onTapRoom;
  final VoidCallback onHeal;
  final VoidCallback onSearchScrap;
  final VoidCallback? onTriggerEvent;
  final VoidCallback? onStealth;

  const PixelRoomView({
    super.key,
    required this.room,
    required this.isActive,
    required this.isMoveTarget,
    required this.player,
    required this.combat,
    this.isShakingHero = false,
    this.isShakingEnemy = false,
    this.heroDamagePopup,
    this.enemyDamagePopup,
    this.isScoutOnLeft = true,
    this.isScoutFacingRight = true,
    this.isScoutWalking = false,
    this.isEnemyAggroed = false,
    this.isEnemyLyingOnGround = false,
    this.isAttackingEnemy = false,
    this.showBossAura = false,
    this.canPowerStrike = false,
    this.onPowerStrike,
    this.isHeroLyingOnGround = false,
    this.scrapBannerText,
    this.eventLog,
    this.banter,
    this.isHeroReplyingToBanter = false,
    this.hidePendingReveal = false,
    this.isUnderground = false,
    required this.onTapRoom,
    required this.onHeal,
    required this.onSearchScrap,
    this.onTriggerEvent,
    this.onStealth,
  });

  double get roomWidth => room.isElevator ? 100 : 360;

  @override
  Widget build(BuildContext context) {
    if (room.isElevator && room.state != RoomState.unrevealed) {
      return GestureDetector(
        onTap: isMoveTarget ? onTapRoom : null,
        child: RicketyElevatorView(
          room: room,
          isActive: isActive,
          isMoveTarget: isMoveTarget,
          player: player,
          eventLog: isActive ? eventLog : null,
        ),
      );
    }

    if (room.state == RoomState.unrevealed || hidePendingReveal) {
      return _buildUnrevealedRoom();
    }
    if (room.state == RoomState.outline) {
      return _buildOutlineRoom();
    }
    return _buildRevealedRoom();
  }

  Widget _buildUnrevealedRoom() {
    return Container(
      width: roomWidth,
      height: 190,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: PixelTheme.roomVoid,
        border: Border.all(color: PixelTheme.borderPixel, width: 2),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              room.isElevator ? Icons.swap_vert : Icons.lock,
              color: PixelTheme.borderPixel,
              size: room.isElevator ? 20 : 24,
            ),
            const SizedBox(height: 4),
            Text(
              room.isElevator ? 'SHAFT' : 'UNEXPLORED',
              style: PixelTheme.pixelStyle(
                fontSize: 8,
                color: PixelTheme.borderPixel,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  (IconData, String, Color) _reconBadge(Room rm) {
    if (rm.type == RoomType.bossChamber ||
        (rm.enemy != null && rm.enemy!.isBoss && !rm.enemy!.isDead)) {
      return (Icons.warning_amber, 'APEX THREAT', PixelTheme.alertRed);
    }
    if (rm.hasUnresolvedEnemy) {
      return (Icons.dangerous, 'HOSTILE', PixelTheme.alertRed);
    }
    if (rm.eventType == RoomEventType.lockedSafe && !rm.isEventResolved) {
      return (Icons.inventory_2, 'LOCKED SAFE', PixelTheme.chestGold);
    }
    if (rm.eventType == RoomEventType.medCabinet && !rm.isEventResolved) {
      return (Icons.medical_services, 'MED CABINET', PixelTheme.elevatorCyan);
    }
    if (rm.eventType == RoomEventType.fieldTrader && !rm.isEventResolved) {
      return (Icons.storefront, 'TRADER', PixelTheme.chestGold);
    }
    if (rm.hasUnresolvedEvent) {
      return (Icons.star, 'OBJECTIVE / EVENT', PixelTheme.neonGreen);
    }
    if (rm.hasUnsearchedScrap) {
      return (Icons.search, 'SCRAP / LOOT', PixelTheme.warningAmber);
    }
    return (Icons.visibility, 'EMPTY', PixelTheme.textMuted);
  }

  Widget _buildOutlineRoom() {
    final isBossOutline = room.type == RoomType.bossChamber;
    final isLockedDoor = room.isLocked && !room.isElevator;
    final showRecon = room.isReconPreviewed && !room.isElevator;
    final recon = showRecon ? _reconBadge(room) : null;
    final title = room.isElevator
        ? 'ELEVATOR'
        : (isBossOutline
            ? 'WARNING: APEX'
            : (isLockedDoor ? 'LOCKED DOOR' : 'SECTOR'));
    final titleColor = isBossOutline
        ? PixelTheme.alertRed
        : (isLockedDoor
            ? PixelTheme.warningAmber
            : (isMoveTarget ? PixelTheme.neonGreen : PixelTheme.textMuted));

    return GestureDetector(
      onTap: isMoveTarget ? onTapRoom : null,
      child: Container(
        width: roomWidth,
        height: 190,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: showRecon
              ? Colors.black.withValues(alpha: 0.72)
              : PixelTheme.roomUnrevealed,
          border: Border.all(
            color: isLockedDoor
                ? PixelTheme.warningAmber
                : (showRecon
                    ? recon!.$3.withValues(alpha: 0.85)
                    : (isMoveTarget
                        ? PixelTheme.neonGreen
                        : PixelTheme.roomDiscoveredBorder)),
            width: (isMoveTarget || isLockedDoor || showRecon) ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            if (showRecon)
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.28,
                    child: RoomBackgroundView(
                      roomType: room.type,
                      isActive: false,
                      isCleared: false,
                    ),
                  ),
                ),
              ),
            if (showRecon)
              Positioned(
                top: 6,
                right: 6,
                child: Icon(
                  Icons.visibility,
                  size: 13,
                  color: recon!.$3.withValues(alpha: 0.9),
                ),
              ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    room.isElevator
                        ? Icons.swap_vert
                        : (isLockedDoor
                            ? Icons.lock
                            : (showRecon ? recon!.$1 : Icons.meeting_room)),
                    color: isLockedDoor
                        ? PixelTheme.warningAmber
                        : (showRecon
                            ? recon!.$3
                            : (isMoveTarget
                                ? PixelTheme.neonGreen
                                : PixelTheme.textMuted)),
                    size: 28,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    showRecon ? recon!.$2 : title,
                    style: PixelTheme.pixelStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: showRecon ? recon!.$3 : titleColor,
                    ),
                  ),
                  if (showRecon && isLockedDoor) ...[
                    const SizedBox(height: 2),
                    Text(
                      'LOCKED DOOR',
                      style: PixelTheme.pixelStyle(
                        fontSize: 7.5,
                        color: PixelTheme.warningAmber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  if (isLockedDoor && isMoveTarget) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      color: PixelTheme.warningAmber,
                      child: Text(
                        'BREACH',
                        style: PixelTheme.pixelStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: PixelTheme.roomVoid,
                        ),
                      ),
                    ),
                  ] else if (isMoveTarget) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      color: PixelTheme.neonGreen,
                      child: Text(
                        'ENTER',
                    style: PixelTheme.pixelStyle(fontSize: 8, fontWeight: FontWeight.bold, color: PixelTheme.roomVoid),
                  ),
                ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevealedRoom() {
    final isBossChamber = room.type == RoomType.bossChamber;

    return GestureDetector(
      onTap: isMoveTarget ? onTapRoom : null,
      child: Container(
        width: roomWidth,
        height: 190,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: PixelTheme.roomCleared,
          border: Border.all(
            color: isActive
                ? (isBossChamber ? PixelTheme.alertRed : PixelTheme.neonGreen)
                : (isMoveTarget ? PixelTheme.neonGreen : PixelTheme.borderPixel),
            width: (isActive || isMoveTarget) ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            // Flat horizontal 2D cutaway room background
            RoomBackgroundView(
              roomType: room.type,
              isActive: isActive,
              isCleared: room.state == RoomState.cleared,
              isUnderground: isUnderground,
            ),

            // Room Header Banner
            Positioned(
              top: 4,
              left: 8,
              right: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    color: PixelTheme.roomVoid.withValues(alpha: 0.85),
                    child: Text(
                      isBossChamber ? 'APEX BOSS CHAMBER' : room.type.name.toUpperCase(),
                      style: PixelTheme.pixelStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: isBossChamber
                            ? PixelTheme.alertRed
                            : (isActive || isMoveTarget ? PixelTheme.neonGreen : PixelTheme.textMuted),
                      ),
                    ),
                  ),
                  if (isMoveTarget && !isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      color: PixelTheme.neonGreen,
                      child: Text(
                        'RETURN',
                        style: PixelTheme.pixelStyle(
                          fontSize: 7,
                          fontWeight: FontWeight.bold,
                          color: PixelTheme.roomVoid,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    color: PixelTheme.roomVoid.withValues(alpha: 0.85),
                    child: Text(
                      'F${room.floorIndex + 1}:R${room.roomIndex + 1}',
                      style: PixelTheme.pixelStyle(
                        fontSize: 8,
                        color: PixelTheme.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Combatants or fixed-position room props grounded on flat floor slab (bottom: 18)
            // using the exact same normalized center anchors as the walking scout overlay.
            if (room.scrapPile != null ||
                (room.enemy == null && room.hasUnresolvedEvent))
              Positioned(
                bottom: 18,
                left: 0,
                right: 0,
                child: Center(
                  child: _buildRoomInteriorContent(enemyFacesLeft: true),
                ),
              )
            else if (room.enemy != null)
              Positioned(
                bottom: 18,
                left: BuildingLayoutMetrics.localSlotCenterX(
                      roomWidth,
                      isOnLeft: !isScoutOnLeft,
                    ) -
                    BuildingLayoutMetrics.combatantSlotWidth / 2,
                width: BuildingLayoutMetrics.combatantSlotWidth,
                child: Center(
                  child: _buildRoomInteriorContent(
                    enemyFacesLeft: isScoutOnLeft,
                  ),
                ),
              ),

            // In-Room Emergency Heal / Combat Banter OR Exploration Message
            if (isActive && room.hasUnresolvedEnemy)
              Positioned(
                top: 24,
                left: 10,
                right: 10,
                child: InRoomCombatBar(
                  room: room,
                  player: player,
                  eventLog: eventLog,
                  banter: banter,
                  isHeroReplying: isHeroReplyingToBanter,
                  onHeal: onHeal,
                  onStealth: onStealth,
                ),
              )
            else if (isActive && eventLog != null && eventLog!.isNotEmpty)
              Positioned(
                top: 24,
                left: 10,
                right: 10,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: PixelTheme.roomVoid.withValues(alpha: 0.9),
                      border: Border.all(
                        color: PixelTheme.borderPixel,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      eventLog!,
                      style: PixelTheme.pixelStyle(
                        fontSize: 7,
                        color: PixelTheme.textLight,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomInteriorContent({bool enemyFacesLeft = true}) {
    return RoomInteriorContent(
      room: room,
      isActive: isActive,
      enemyFacesLeft: enemyFacesLeft,
      isShakingEnemy: isShakingEnemy,
      enemyDamagePopup: enemyDamagePopup,
      isEnemyAggroed: isEnemyAggroed,
      isEnemyLyingOnGround: isEnemyLyingOnGround,
      isAttackingEnemy: isAttackingEnemy,
      showBossAura: showBossAura,
      canPowerStrike: canPowerStrike,
      onPowerStrike: onPowerStrike,
      scrapBannerText: scrapBannerText,
      onSearchScrap: onSearchScrap,
      onTriggerEvent: onTriggerEvent,
    );
  }
}
