import 'package:material_ui/material_ui.dart';
import '../../core/pixel_theme.dart';
import '../../domain/models.dart';
import '../../engine/exploration_controller.dart';
import 'room/building_layout_metrics.dart';
import 'room/pixel_room_view.dart';
import 'room/room_hero_view.dart';
import 'terminal/event_modal.dart';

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
            padding: const EdgeInsets.symmetric(
              horizontal: BuildingLayoutMetrics.outerHorizontalPadding,
              vertical: BuildingLayoutMetrics.outerVerticalPadding,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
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
                          final isInTransit =
                              controller.isScoutWalking ||
                              controller.isRidingElevator;
                          final isMoveTarget =
                              !isInTransit &&
                              controller.canInteractWith(
                                room.floorIndex,
                                room.roomIndex,
                              );
                          final hidePendingReveal =
                              isInTransit &&
                              room.state == RoomState.outline &&
                              ((room.floorIndex ==
                                          controller.currentFloorIndex &&
                                      (room.roomIndex -
                                                  controller.currentRoomIndex)
                                              .abs() ==
                                          1) ||
                                  (room.isElevator &&
                                      (room.floorIndex -
                                                  controller.currentFloorIndex)
                                              .abs() ==
                                          1));

                          final roomScoutOnLeft =
                              BuildingLayoutMetrics.effectiveScoutOnLeft(
                            building: controller.building,
                            activeFloor: controller.currentFloorIndex,
                            activeRoom: controller.currentRoomIndex,
                            activeScoutOnLeft: controller.isScoutOnLeft,
                            room: room,
                          );

                          return PixelRoomView(
                            room: room,
                            isActive: isActive,
                            isMoveTarget: isMoveTarget,
                            isUnderground: room.floorIndex <
                                controller.building.groundFloorIndex,
                            player: controller.player,
                            combat: isActive ? controller.activeCombat : null,
                            isShakingHero:
                                isActive && controller.isShakingHero,
                            isShakingEnemy:
                                isActive && controller.isShakingEnemy,
                            heroDamagePopup:
                                isActive ? controller.heroDamagePopup : null,
                            enemyDamagePopup:
                                isActive ? controller.enemyDamagePopup : null,
                            isScoutOnLeft: roomScoutOnLeft,
                            isScoutFacingRight: controller.isScoutFacingRight,
                            isScoutWalking: isActive && controller.isScoutWalking,
                            isEnemyAggroed:
                                isActive && controller.isEnemyAggroed,
                            isEnemyLyingOnGround:
                                isActive && controller.isEnemyLyingOnGround,
                            isAttackingEnemy:
                                isActive && controller.isAttackingEnemy,
                            showBossAura:
                                isActive && controller.isBossIntroActive,
                            canPowerStrike:
                                isActive && controller.canTriggerPowerStrike,
                            onPowerStrike: () =>
                                controller.triggerPowerStrike(),
                            isHeroLyingOnGround:
                                isActive && controller.isHeroLyingOnGround,
                            scrapBannerText:
                                isActive ? controller.scrapBannerText : null,
                            eventLog: isActive ? controller.lastEventLog : null,
                            banter: isActive ? controller.activeBanter : null,
                            isHeroReplyingToBanter:
                                isActive && controller.isHeroReplyingToBanter,
                            hidePendingReveal: hidePendingReveal,
                            onTapRoom: () {
                              if (!controller.canInteractWith(
                                room.floorIndex,
                                room.roomIndex,
                              )) {
                                return;
                              }
                              if (!controller.isScoutWalking &&
                                  !controller.isRidingElevator) {
                                if (room.isLocked) {
                                  EventModal.showBreachModal(
                                    context: context,
                                    title: 'LOCKED BONUS DOOR',
                                    message:
                                        'Optional reinforced side room. Breach with a Master Key (100%), Lockpick (60%), or pry open (35%).',
                                    player: controller.player,
                                    onKey: () {
                                      if (controller.unlockDoor(
                                        room.floorIndex,
                                        room.roomIndex,
                                        useKey: true,
                                      )) {
                                        controller.moveTo(
                                          room.floorIndex,
                                          room.roomIndex,
                                        );
                                      }
                                    },
                                    onLockpick: () {
                                      if (controller.unlockDoor(
                                        room.floorIndex,
                                        room.roomIndex,
                                        useLockpick: true,
                                      )) {
                                        controller.moveTo(
                                          room.floorIndex,
                                          room.roomIndex,
                                        );
                                      }
                                    },
                                    onPry: () {
                                      if (controller.unlockDoor(
                                        room.floorIndex,
                                        room.roomIndex,
                                      )) {
                                        controller.moveTo(
                                          room.floorIndex,
                                          room.roomIndex,
                                        );
                                      }
                                    },
                                  );
                                } else {
                                  controller.moveTo(
                                    room.floorIndex,
                                    room.roomIndex,
                                  );
                                }
                              }
                            },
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
                _buildWalkingScoutOverlay(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWalkingScoutOverlay() {
    final floors = controller.building.floors;
    final f = controller.currentFloorIndex.clamp(0, floors.length - 1);
    final rooms = floors[f].rooms;
    final r = controller.currentRoomIndex.clamp(0, rooms.length - 1);

    final room = rooms[r];
    final centerPos = BuildingLayoutMetrics.scoutPosition(
      controller.building,
      f,
      r,
      isScoutOnLeft: controller.isScoutOnLeft,
    );
    final slotWidth = BuildingLayoutMetrics.slotWidthFor(room);

    final isMoving = controller.isScoutWalking || controller.isRidingElevator;

    return AnimatedPositioned(
      duration: Duration(
        milliseconds: isMoving ? controller.walkDurationMs : 250,
      ),
      curve: Curves.linear,
      left: centerPos.dx - slotWidth / 2,
      bottom: centerPos.dy,
      child: IgnorePointer(
        child: SizedBox(
          width: slotWidth,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RoomHeroView(
                  player: controller.player,
                  isShaking: controller.isShakingHero,
                  damagePopup: controller.heroDamagePopup,
                  facesRight: controller.isScoutFacingRight,
                  isLyingOnGround: controller.isHeroLyingOnGround,
                  isWalking: controller.isScoutWalking,
                  isAttacking: controller.isAttackingHero,
                ),
                if (controller.isRidingElevator)
                  Container(
                    width: 80,
                    height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F2532),
                    border: Border.all(color: PixelTheme.warningAmber),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
