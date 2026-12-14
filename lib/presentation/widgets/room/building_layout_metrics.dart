import 'package:material_ui/material_ui.dart';
import '../../../domain/models.dart';

/// Single source of truth for building room/floor geometry, scout coordinates,
/// and camera target calculation.
class BuildingLayoutMetrics {
  BuildingLayoutMetrics._();

  static const double outerHorizontalPadding = 12.0;
  static const double outerVerticalPadding = 6.0;
  static const double floorLabelWidth = 52.0;
  static const double roomStride = 368.0;
  static const double elevatorStride = 108.0;
  static const double floorHeight = 198.0;

  static const double scoutLeftOffset = 18.0;
  static const double scoutRightOffset = 298.0;
  static const double elevatorScoutOffset = 4.0;
  static const double roomScoutBottom = 22.0;
  static const double elevatorScoutBottom = 20.0;

  static double strideFor(Room room) =>
      room.isElevator ? elevatorStride : roomStride;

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

    double left = roomLeftX(rooms, r);
    if (rooms[r].isElevator) {
      left += elevatorScoutOffset;
    } else {
      left += isScoutOnLeft ? scoutLeftOffset : scoutRightOffset;
    }

    final bottom =
        f * floorHeight +
        (rooms[r].isElevator ? elevatorScoutBottom : roomScoutBottom);
    return Offset(left, bottom);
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
