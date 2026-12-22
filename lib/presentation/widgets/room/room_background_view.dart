import 'package:material_ui/material_ui.dart';
import '../../../core/pixel_theme.dart';
import '../../../domain/models.dart';

class RoomBackgroundView extends StatelessWidget {
  final RoomType roomType;
  final bool isActive;
  final bool isCleared;
  final bool isUnderground;

  const RoomBackgroundView({
    super.key,
    required this.roomType,
    required this.isActive,
    required this.isCleared,
    this.isUnderground = false,
  });

  /// Maps each non-elevator [RoomType] to its custom `720×380` dark cutaway backdrop.
  static String? assetFor(RoomType type) => switch (type) {
        RoomType.entrance => 'assets/images/rooms/entrance.jpg',
        RoomType.corridor => 'assets/images/rooms/corridor.jpg',
        RoomType.office => 'assets/images/rooms/office.jpg',
        RoomType.clinic => 'assets/images/rooms/clinic.jpg',
        RoomType.generator => 'assets/images/rooms/generator.jpg',
        RoomType.storage => 'assets/images/rooms/storage.jpg',
        RoomType.bossChamber => 'assets/images/rooms/boss_chamber.jpg',
        RoomType.elevator => null,
      };

  @override
  Widget build(BuildContext context) {
    final assetPath = assetFor(roomType);
    if (assetPath == null) {
      return Positioned.fill(
        child: CustomPaint(
          painter: _CutawayRoomPainter(
            roomType: roomType,
            isActive: isActive,
            isCleared: isCleared,
          ),
        ),
      );
    }

    final isBossChamber = roomType == RoomType.bossChamber;
    final dimAlpha = isActive ? (isBossChamber ? 0.14 : 0.12) : (isCleared ? 0.42 : 0.64);

    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            assetPath,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.none,
            errorBuilder: (_, _, _) => CustomPaint(
              painter: _CutawayRoomPainter(
                roomType: roomType,
                isActive: isActive,
                isCleared: isCleared,
              ),
            ),
          ),
          // Subtle readability scrim so foreground sprites, HP bars & loot pop
          DecoratedBox(
            decoration: BoxDecoration(
              color: PixelTheme.roomVoid.withValues(alpha: dimAlpha),
            ),
          ),
          // Underground hanging lamp + diffused warm halo into dark corners
          if (isUnderground) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.58),
                  radius: 0.92,
                  colors: [
                    const Color(0xFFFFB300).withValues(alpha: 0.12),
                    const Color(0x00000000),
                    const Color(0xFF04070E).withValues(alpha: isActive ? 0.52 : 0.68),
                  ],
                  stops: const [0.0, 0.36, 1.0],
                ),
              ),
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 2,
                      height: 8,
                      child: ColoredBox(color: Color(0xFF2B313B)),
                    ),
                    SizedBox(
                      width: 14,
                      height: 4,
                      child: ColoredBox(color: Color(0xFF3E4652)),
                    ),
                    SizedBox(
                      width: 6,
                      height: 4,
                      child: ColoredBox(color: Color(0xFFFFD54F)),
                    ),
                  ],
                ),
              ),
            ),
          ],
          // Crisp walking-rail highlight aligned with roomScoutBottom (18px from bottom)
          Positioned(
            left: 0,
            right: 0,
            bottom: 18,
            height: 1.5,
            child: ColoredBox(
              color: (isBossChamber
                      ? PixelTheme.alertRed
                      : const Color(0xFF4A586E))
                  .withValues(alpha: isActive ? 0.55 : 0.25),
            ),
          ),
        ],
      ),
    );
  }
}

class _CutawayRoomPainter extends CustomPainter {
  final RoomType roomType;
  final bool isActive;
  final bool isCleared;

  _CutawayRoomPainter({
    required this.roomType,
    required this.isActive,
    required this.isCleared,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final isBossChamber = roomType == RoomType.bossChamber;

    // 1. Muted, low-contrast modular backwall
    final wallBaseColor = isBossChamber
        ? const Color(0xFF160F14)
        : (isActive ? const Color(0xFF121620) : const Color(0xFF0D1017));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = wallBaseColor,
    );

    // 2. Subtle architectural wall panels
    final panelSeamPaint = Paint()
      ..color = isBossChamber
          ? const Color(0xFF2A151C)
          : (isActive ? const Color(0xFF1B2230) : const Color(0xFF141924))
      ..strokeWidth = 1.5;

    final panelWidth = size.width / 3;
    canvas.drawLine(
      Offset(panelWidth, 14),
      Offset(panelWidth, size.height - 18),
      panelSeamPaint,
    );
    canvas.drawLine(
      Offset(panelWidth * 2, 14),
      Offset(panelWidth * 2, size.height - 18),
      panelSeamPaint,
    );

    // 3. Flat Horizontal Ceiling Girder (Top)
    const ceilingHeight = 14.0;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, ceilingHeight),
      Paint()
        ..color =
            isBossChamber ? const Color(0xFF221319) : const Color(0xFF171D27),
    );
    if (isBossChamber || isActive) {
      final hazardPaint = Paint()
        ..color = isBossChamber
            ? PixelTheme.alertRed.withValues(alpha: 0.6)
            : PixelTheme.warningAmber.withValues(alpha: 0.35)
        ..strokeWidth = 2;
      for (double x = 4; x < size.width - 6; x += 14) {
        canvas.drawLine(
          Offset(x, 2),
          Offset(x + 6, ceilingHeight - 2),
          hazardPaint,
        );
      }
    }

    // 4. Flat Horizontal Floor Slab (Bottom)
    const floorHeight = 18.0;
    final floorTop = size.height - floorHeight;
    canvas.drawRect(
      Rect.fromLTWH(0, floorTop, size.width, floorHeight),
      Paint()..color = const Color(0xFF19202B),
    );
    canvas.drawLine(
      Offset(0, floorTop),
      Offset(size.width, floorTop),
      Paint()
        ..color = const Color(0xFF384458)
        ..strokeWidth = 2,
    );

    // 5. Ambient dim tint for inactive rooms
    if (!isActive) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()
          ..color = PixelTheme.roomVoid.withValues(alpha: isCleared ? 0.35 : 0.6),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CutawayRoomPainter oldDelegate) {
    return oldDelegate.roomType != roomType ||
        oldDelegate.isActive != isActive ||
        oldDelegate.isCleared != isCleared;
  }
}
