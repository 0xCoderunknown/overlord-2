import 'package:material_ui/material_ui.dart';

import '../../core/pixel_theme.dart';
import '../../data/game_database.dart';
import '../../domain/models.dart';
import '../../engine/building_generator.dart';
import '../../engine/bunker_manager.dart';
import '../../engine/combat_engine.dart';
import '../../engine/exploration_controller.dart';
import '../widgets/backpack_sheet.dart';
import '../widgets/building_viewport.dart';
import '../widgets/expedition_defeat_view.dart';
import '../widgets/expedition_overlay_hud.dart';
import '../widgets/terminal/event_modal.dart';

class ExpeditionScreen extends StatefulWidget {
  final BunkerManager? bunkerManager;
  final ExpeditionContract? contract;

  const ExpeditionScreen({super.key, this.bunkerManager, this.contract});

  @override
  State<ExpeditionScreen> createState() => _ExpeditionScreenState();
}

class _ExpeditionScreenState extends State<ExpeditionScreen>
    with SingleTickerProviderStateMixin {
  late ExplorationController _controller;
  final TransformationController _transformController =
      TransformationController();
  late final AnimationController _cameraAnimController;
  Animation<Matrix4>? _cameraAnimation;
  Size _viewportSize = Size.zero;
  int? _lastCamFloor;
  int? _lastCamRoom;

  @override
  void initState() {
    super.initState();
    _cameraAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(() {
        if (_cameraAnimation != null) {
          _transformController.value = _cameraAnimation!.value;
        }
      });
    _startNewExpedition();
  }

  @override
  void reassemble() {
    super.reassemble();
    _lastCamFloor = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _centerCameraOnActiveRoom(animate: false);
    });
  }

  void _startNewExpedition() {
    final activeContract = widget.contract ?? GameDatabase.contracts[1];
    final generator = BuildingGenerator();
    final building = generator.generateBuilding(
      name: activeContract.title,
      floorCount: activeContract.floorCount,
      minFloors: activeContract.minFloors,
      maxFloors: activeContract.maxFloors,
      roomsPerFloor: activeContract.roomsPerFloor,
      elevatorColumn: activeContract.roomsPerFloor - 1,
      enemyChance: activeContract.enemyChance,
      scrapChance: activeContract.scrapChance,
      bountyMultiplier: activeContract.bountyMultiplier,
      maxLootTier: activeContract.hazardLevel,
      maxBasements: 2,
      unlockedIds: widget.bunkerManager?.unlockedIds ?? const {},
      isHaunted: activeContract.id == 'contract_haunted',
    );
    final player = widget.bunkerManager?.deployExpeditionScout() ??
        ScoutCharacter(name: 'Vance');

    _controller = ExplorationController(
      building: building,
      player: player,
      buildingGenerator: generator,
    );
    _controller.addListener(_onControllerUpdate);
    _lastCamFloor = null;
    _lastCamRoom = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _centerCameraOnActiveRoom(animate: false);
    });
  }

  void _extractToBunker() {
    final player = _controller.player;
    widget.bunkerManager?.completeExpedition(
      goldEarned: player.gold,
      lootedItems: player.backpack,
      unusedMedkits: player.medkits,
      survived: true,
      caughtSickness: player.caughtSickness,
      kills: _controller.sessionKills,
      ratKills: _controller.sessionRatsKilled,
      bossKills: _controller.sessionBossesKilled,
    );
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _restart();
    }
  }

  void _onControllerUpdate() {
    setState(() {});
    if (!_controller.isScoutWalking &&
        !_controller.isRidingElevator &&
        (_lastCamFloor != _controller.currentFloorIndex ||
            _lastCamRoom != _controller.currentRoomIndex)) {
      _centerCameraOnActiveRoom(animate: true);
    }
  }

  void _centerCameraOnActiveRoom({bool animate = true}) {
    if (_viewportSize == Size.zero) return;
    final floors = _controller.building.floors;
    final f = _controller.currentFloorIndex;
    final r = _controller.currentRoomIndex;
    if (f < 0 || f >= floors.length) return;
    final rooms = floors[f].rooms;
    if (r < 0 || r >= rooms.length) return;

    final isFirstFrame = _lastCamFloor == null;
    final prevFloor = _lastCamFloor;
    final prevRoom = _lastCamRoom;
    _lastCamFloor = f;
    _lastCamRoom = r;

    double roomX = 12.0 + 52.0;
    for (int i = 0; i < r; i++) {
      roomX += rooms[i].isElevator ? 108.0 : 368.0;
    }
    final activeW = rooms[r].isElevator ? 108.0 : 368.0;

    final maxScaleForTapGap = (_viewportSize.width * 0.72) / 368.0;
    final defaultZoom = (_viewportSize.height * 0.78 / 198.0)
        .clamp(1.25, maxScaleForTapGap.clamp(1.25, 1.75));
    final scale = isFirstFrame
        ? defaultZoom
        : _transformController.value.getMaxScaleOnAxis().clamp(0.6, 2.0);

    // Directional lead: leave ~38%+ open space toward the next room
    final bool lookRight;
    if (r == 0) {
      lookRight = true;
    } else if (r == rooms.length - 1 || rooms[r].isElevator) {
      lookRight = false;
    } else if (prevFloor == f && prevRoom != null && r < prevRoom) {
      lookRight = false;
    } else {
      lookRight = true;
    }

    final tx = lookRight
        ? 12.0 - roomX * scale
        : _viewportSize.width - 12.0 - (roomX + activeW) * scale;

    final visualRow = (floors.length - 1) - f;
    final floorBottomY = 6.0 + (visualRow + 1) * 198.0;
    final bottomPadding = f == 0 ? 6.0 : 16.0;
    final ty = _viewportSize.height - bottomPadding - floorBottomY * scale;

    final targetMatrix = Matrix4.diagonal3Values(scale, scale, 1.0)
      ..setTranslationRaw(tx, ty, 0.0);

    if (!animate) {
      _cameraAnimController.stop();
      _transformController.value = targetMatrix;
      return;
    }

    _cameraAnimation = Matrix4Tween(
      begin: _transformController.value,
      end: targetMatrix,
    ).animate(
      CurvedAnimation(
        parent: _cameraAnimController,
        curve: Curves.easeOutCubic,
      ),
    );
    _cameraAnimController.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    _cameraAnimController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _openBackpack() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BackpackSheet(
        player: _controller.player,
        onUseOrEquip: (idx) => _controller.equipFromBackpack(idx),
        onAutoEquip: () => _controller.autoEquipBest(),
        inCombat: _controller.activeCombat?.status == CombatStatus.inProgress,
      ),
    );
  }

  void _openRoomEventModal() {
    final room = _controller.currentRoom;
    if (!room.hasUnresolvedEvent) return;

    if (room.eventType == RoomEventType.extractionBeacon ||
        room.eventType == RoomEventType.rescueTarget ||
        room.eventType == RoomEventType.scavengeCache) {
      final (title, msg, btn, color) = switch (room.eventType) {
        RoomEventType.extractionBeacon => (
            'SIGNAL BEACON',
            'Rooftop relay intact. Pop the extraction flare to unlock immediate evacuation (+40 Gold).',
            'POP FLARE & EXTRACT',
            PixelTheme.neonGreen,
          ),
        RoomEventType.rescueTarget => (
            'STRANDED SURVIVOR',
            'A bruised Vault scout is tied to the desk. Untie them and escort them out (+50 Gold).',
            'RESCUE SURVIVOR',
            PixelTheme.neonGreen,
          ),
        _ => (
            'MAIN SUPPLY CACHE',
            'Sealed pre-war supply crate! Crack it open for guaranteed gear, Medkit & +25 Gold.',
            'LOOT CACHE',
            PixelTheme.chestGold,
          ),
      };
      showDialog(
        context: context,
        builder: (ctx) => EventModal(
          title: title,
          message: msg,
          confirmText: btn,
          cancelText: 'WAIT',
          accentColor: color,
          onConfirm: () {
            Navigator.of(ctx).pop();
            _controller.resolveRoomEvent();
          },
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      );
      return;
    }

    if (room.eventType == RoomEventType.medCabinet) {
      showDialog(
        context: context,
        builder: (ctx) => EventModal(
          title: 'MEDICAL CABINET',
          message: 'An intact pre-war trauma cabinet hangs on the wall.',
          confirmText: 'SCAVENGE CABINET',
          cancelText: 'LEAVE',
          accentColor: PixelTheme.elevatorCyan,
          onConfirm: () {
            Navigator.of(ctx).pop();
            _controller.resolveRoomEvent();
          },
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      );
    } else if (room.eventType == RoomEventType.lockedSafe) {
      final hasKey = _controller.player.keys > 0;
      showDialog(
        context: context,
        builder: (ctx) => EventModal(
          title: 'SEALED FLOOR SAFE',
          message: hasKey
              ? 'Heavy steel safe. Use 1 Master Key for guaranteed Tier 2-3 salvage, or force it open at your own risk.'
              : 'Heavy steel safe. No Master Keys left—you can try forcing the latch open (50% trap risk).',
          confirmText: hasKey
              ? 'USE MASTER KEY (${_controller.player.keys})'
              : 'FORCE LOCK (RISKY)',
          cancelText: hasKey ? 'FORCE LOCK (RISKY)' : 'LEAVE',
          accentColor: PixelTheme.warningAmber,
          onConfirm: () {
            Navigator.of(ctx).pop();
            _controller.resolveRoomEvent(useKey: hasKey);
          },
          onCancel: () {
            Navigator.of(ctx).pop();
            if (hasKey) {
              _controller.resolveRoomEvent(useKey: false);
            }
          },
        ),
      );
    }
  }

  void _restart() {
    _controller.removeListener(_onControllerUpdate);
    setState(() {
      _startNewExpedition();
    });
  }

  @override
  Widget build(BuildContext context) {
    final player = _controller.player;

    return Scaffold(
      backgroundColor: PixelTheme.background,
      body: SafeArea(
        left: false,
        right: false,
        child: Stack(
          children: [
            (player.isDead && _controller.isDefeatScreenVisible)
                ? _buildDefeatView()
                : Stack(
                    children: [
                      Positioned.fill(
                        child: BuildingViewport(
                          controller: _controller,
                          transformController: _transformController,
                          onViewportSize: (newSize) {
                            if (_viewportSize != newSize) {
                              _viewportSize = newSize;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted && _lastCamFloor == null) {
                                  _centerCameraOnActiveRoom(animate: false);
                                }
                              });
                            }
                          },
                          onOpenRoomEvent: _openRoomEventModal,
                        ),
                      ),
                      Positioned.fill(
                        child: ExpeditionOverlayHud(
                          player: player,
                          canExtract: _controller.canExtract,
                          onBack: Navigator.of(context).canPop()
                              ? () => Navigator.of(context).pop()
                              : null,
                          onTapBackpack: _openBackpack,
                          onTapMedkit: () => _controller.useMedkit(),
                          onTapExtract: _extractToBunker,
                        ),
                      ),
                    ],
                  ),
            if (_controller.isBossIntroActive)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: PixelTheme.alertRed, width: 4),
                      color: PixelTheme.alertRed.withValues(alpha: 0.12),
                    ),
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.only(top: 16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      color: PixelTheme.alertRed,
                      child: Text(
                        '⚠ APEX THREAT DETECTED ⚠',
                        style: PixelTheme.pixelStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: PixelTheme.roomVoid,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefeatView() {
    return ExpeditionDefeatView(
      floorIndex: _controller.currentFloorIndex,
      roomIndex: _controller.currentRoomIndex,
      hasBunker: widget.bunkerManager != null,
      onConfirm: () {
        if (widget.bunkerManager != null && Navigator.of(context).canPop()) {
          widget.bunkerManager!.completeExpedition(
            goldEarned: 0,
            lootedItems: const [],
            unusedMedkits: 0,
            survived: false,
            caughtSickness: _controller.player.caughtSickness,
            kills: _controller.sessionKills,
            ratKills: _controller.sessionRatsKilled,
            bossKills: _controller.sessionBossesKilled,
          );
          Navigator.of(context).pop();
        } else {
          _restart();
        }
      },
    );
  }
}
