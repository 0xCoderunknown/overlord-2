import 'package:material_ui/material_ui.dart';
import '../../core/pixel_theme.dart';
import '../../engine/exploration_controller.dart';
import 'room/pixel_room_view.dart';

class BuildingViewport extends StatelessWidget {
  final ExplorationController controller;
  final TransformationController transformController;
  final void Function(Size size) onViewportSize;
  final VoidCallback onOpenRoomEvent;

  const BuildingViewport({
    super.key,
    required this.controller,
    required this.transformController,
    required this.onViewportSize,
    required this.onOpenRoomEvent,
  });

  @override
  Widget build(BuildContext context) {
    final reversedFloors = controller.building.floors.reversed.toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        onViewportSize(Size(constraints.maxWidth, constraints.maxHeight));

        return InteractiveViewer(
          transformationController: transformController,
          constrained: false,
          boundaryMargin: const EdgeInsets.all(220),
          minScale: 0.6,
          maxScale: 2.0,
          child: Container(
            color: PixelTheme.roomVoid,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: reversedFloors.map((floor) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 190,
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: PixelTheme.roomUnrevealed,
                        border: Border.all(color: PixelTheme.borderPixel),
                      ),
                      child: Center(
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: Text(
                            controller.building.floorLabel(floor.floorIndex),
                            style: PixelTheme.pixelStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color:
                                  floor.floorIndex ==
                                      controller.currentFloorIndex
                                  ? PixelTheme.neonGreen
                                  : PixelTheme.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ...floor.rooms.map((room) {
                      final isActive =
                          room.floorIndex == controller.currentFloorIndex &&
                          room.roomIndex == controller.currentRoomIndex;
                      final isMoveTarget = controller.canMoveTo(
                        room.floorIndex,
                        room.roomIndex,
                      );

                      return PixelRoomView(
                        room: room,
                        isActive: isActive,
                        isMoveTarget: isMoveTarget,
                        player: controller.player,
                        combat: controller.activeCombat,
                        isShakingHero: controller.isShakingHero,
                        isShakingEnemy: controller.isShakingEnemy,
                        heroDamagePopup: controller.heroDamagePopup,
                        enemyDamagePopup: controller.enemyDamagePopup,
                        isScoutOnLeft: controller.isScoutOnLeft,
                        isScoutFacingRight: controller.isScoutFacingRight,
                        isEnemyAggroed: controller.isEnemyAggroed,
                        isEnemyLyingOnGround: controller.isEnemyLyingOnGround,
                        isHeroLyingOnGround: controller.isHeroLyingOnGround,
                        scrapBannerText:
                            isActive ? controller.scrapBannerText : null,
                        eventLog: isActive ? controller.lastEventLog : null,
                        banter: isActive ? controller.activeBanter : null,
                        isHeroReplyingToBanter:
                            isActive && controller.isHeroReplyingToBanter,
                        onTapRoom: () =>
                            controller.moveTo(room.floorIndex, room.roomIndex),
                        onHeal: () => controller.useMedkit(),
                        onSearchScrap: () => controller.searchScrapPile(),
                        onTriggerEvent: onOpenRoomEvent,
                        onStealth: () => controller.useStealthboy(),
                      );
                    }),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
