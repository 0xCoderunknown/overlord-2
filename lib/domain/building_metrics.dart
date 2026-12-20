/// Pure-Dart single source of truth for building room dimensions and
/// normalized combatant/prop horizontal anchors.
///
/// Imported by both `engine/` (`ExplorationController` walk-speed math) and
/// `presentation/` (`BuildingLayoutMetrics` rendering) so speed and visual
/// slot positions can never drift apart.
class BuildingMetrics {
  BuildingMetrics._();

  static const double roomMargin = 4.0;
  static const double roomStride = 368.0;
  static const double elevatorStride = 108.0;
  static const double floorHeight = 198.0;

  static const double roomInnerWidth = roomStride - roomMargin * 2;
  static const double elevatorInnerWidth = elevatorStride - roomMargin * 2;

  /// Normalized horizontal foot-center anchors (`0.0..1.0`) inside a room's
  /// inner width. Mirror-symmetric around `0.50`.
  static const double leftCombatantRatio = 0.22;
  static const double rightCombatantRatio = 1.0 - leftCombatantRatio;
  static const double centerPropRatio = 0.50;
}
