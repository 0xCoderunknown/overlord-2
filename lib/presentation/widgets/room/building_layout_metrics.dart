import 'package:material_ui/material_ui.dart';
import '../../../domain/building_metrics.dart';
import '../../../domain/models.dart';

/// Single source of truth for building room/floor geometry, scout coordinates,
/// and camera target calculation.
class BuildingLayoutMetrics {
  BuildingLayoutMetrics._();

  static const double outerHorizontalPadding = 12.0;
  static const double outerVerticalPadding = 6.0;
  static const double floorLabelWidth = 52.0;
  static const double roomMargin = BuildingMetrics.roomMargin;
  static const double roomStride = BuildingMetrics.roomStride;
  static const double elevatorStride = BuildingMetrics.elevatorStride;
  static const double floorHeight = BuildingMetrics.floorHeight;

  /// Normalized horizontal foot-center anchors (`0.0..1.0`) inside a room's
  /// inner width, sourced from [BuildingMetrics].
  static const double leftCombatantRatio = BuildingMetrics.leftCombatantRatio;
  static const double rightCombatantRatio = BuildingMetrics.rightCombatantRatio;
  static const double centerPropRatio = BuildingMetrics.centerPropRatio;

  /// Fixed visual slot width constraining combatant nameplates so long names
  /// never push a fighter's feet or overflow room borders.
  static const double combatantSlotWidth = 132.0;
  static const double elevatorSlotWidth = 100.0;

  static const double roomScoutBottom = 22.0;
  static const double elevatorScoutBottom = 20.0;

  static double strideFor(Room room) =>
      room.isElevator ? elevatorStride : roomStride;

  static double innerWidthFor(Room room) => strideFor(room) - roomMargin * 2;

  /// Returns the horizontal **foot-center X** relative to the room's inner box
  /// (excluding the `4px` outer margin). Shared by both scout and enemy views.
  static double localSlotCenterX(
    double innerWidth, {
    required bool isOnLeft,
  }) =>
      innerWidth * (isOnLeft ? leftCombatantRatio : rightCombatantRatio);

  /// Returns the fixed horizontal slot width for a room's combatant box.
  static double slotWidthFor(Room room) =>
      room.isElevator ? elevatorSlotWidth : combatantSlotWidth;

  static double roomLeftX(
    List<Room> rooms,
    int roomIndex, {
    bool includeOuterPadding = false,
  }) {
    double x = floorLabelWidth + (includeOuterPadding ? outerHorizontalPadding : 0.0);
    for (int i = 0; i < roomIndex; i++) {
      x += strideFor(rooms[i]);
    }
    return x;
  }

  /// Returns the scout's **foot-center** `(dx, bottom)` in building coordinates.
  static Offset scoutPosition(
    Building building,
    int floorIndex,
    int roomIndex, {
    required bool isScoutOnLeft,
  }) {
    final floors = building.floors;
    final f = floorIndex.clamp(0, floors.length - 1);
    final rooms = floors[f].rooms;
    final r = roomIndex.clamp(0, rooms.length - 1);
    final room = rooms[r];

    final innerLeft = roomLeftX(rooms, r) + roomMargin;
    final innerW = innerWidthFor(room);
    final centerX = innerLeft +
        (room.isElevator
            ? innerW * centerPropRatio
            : localSlotCenterX(innerW, isOnLeft: isScoutOnLeft));

    final bottom = f * floorHeight +
        (room.isElevator ? elevatorScoutBottom : roomScoutBottom);
    return Offset(centerX, bottom);
  }

  /// Determines which side the scout occupies (or would enter from) for [room].
  /// Active rooms use the controller's live [activeScoutOnLeft]; non-active rooms
  /// use their natural entry direction so loot/enemies never flip on entry.
  static bool effectiveScoutOnLeft({
    required Building building,
    required int activeFloor,
    required int activeRoom,
    required bool activeScoutOnLeft,
    required Room room,
  }) {
    if (room.floorIndex == activeFloor && room.roomIndex == activeRoom) {
      return activeScoutOnLeft;
    }
    if (room.floorIndex == activeFloor) {
      return room.roomIndex >= activeRoom;
    }
    final floorRooms = building.floors[room.floorIndex].rooms;
    final elevatorIdx = floorRooms.indexWhere((r) => r.isElevator);
    if (elevatorIdx >= 0) {
      return room.roomIndex >= elevatorIdx;
    }
    return true;
  }

  static Matrix4 computeCameraMatrix({
    required Building building,
    required int floorIndex,
    required int roomIndex,
    required Size viewportSize,
    required Matrix4 currentTransform,
    required bool isFirstFrame,
  }) {
    final floors = building.floors;
    final rooms = floors[floorIndex].rooms;
    final roomX = roomLeftX(rooms, roomIndex, includeOuterPadding: true);
    final activeW = strideFor(rooms[roomIndex]);

    final maxScaleForSides = (viewportSize.width * 0.64) / roomStride;
    final defaultZoom = (viewportSize.height * 0.78 / floorHeight)
        .clamp(1.25, maxScaleForSides.clamp(1.25, 1.55));
    final scale = isFirstFrame
        ? defaultZoom
        : currentTransform.getMaxScaleOnAxis().clamp(0.6, 2.0);

    // Always center-align the active room so left & right neighbors peek in
    final targetX = roomX + activeW / 2;
    final tx = viewportSize.width / 2 - targetX * scale;

    final visualRow = (floors.length - 1) - floorIndex;
    final floorBottomY = outerVerticalPadding + (visualRow + 1) * floorHeight;
    final bottomPadding = floorIndex == 0 ? 6.0 : 16.0;
    final ty = viewportSize.height - bottomPadding - floorBottomY * scale;

    return Matrix4.diagonal3Values(scale, scale, 1.0)
      ..setTranslationRaw(tx, ty, 0.0);
  }
}
