import 'dart:math';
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
import '../widgets/room/building_layout_metrics.dart';
import '../widgets/terminal/event_modal.dart';

class ExpeditionScreen extends StatefulWidget {
  final BunkerManager? bunkerManager;
  final ExpeditionContract? contract;
  final int packedStimpaks;
  final int packedPsychos;
  final int packedVodkas;
  final int packedKeys;
  final int packedLockpicks;
  final int? seed;
  final bool isTraderMission;
  final String? fallenScoutId;
  final int? fallenScoutFloor;
  final int? fallenScoutRoom;

  const ExpeditionScreen({
    super.key,
    this.bunkerManager,
    this.contract,
    this.packedStimpaks = 0,
    this.packedPsychos = 0,
    this.packedVodkas = 0,
    this.packedKeys = 0,
    this.packedLockpicks = 0,
    this.seed,
    this.isTraderMission = false,
    this.fallenScoutId,
    this.fallenScoutFloor,
    this.fallenScoutRoom,
  });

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
    final generator = BuildingGenerator(
      random: widget.seed != null ? Random(widget.seed!) : null,
      lootRandom: widget.seed != null ? Random() : null,
    );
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
    final player =
        widget.bunkerManager?.deployExpeditionScout(
          stimpaks: widget.packedStimpaks,
          psychos: widget.packedPsychos,
          vodkas: widget.packedVodkas,
          keys: widget.packedKeys,
          lockpicks: widget.packedLockpicks,
        ) ??
        ScoutCharacter(name: 'Vance');

    final fallenName = widget.fallenScoutId == null
        ? null
        : GameDatabase.starters
            .where((s) => s.id == widget.fallenScoutId)
            .map((s) => s.name)
            .firstOrNull;
    _controller = ExplorationController(
      building: building,
      player: player,
      buildingGenerator: generator,
      fallenScoutToRescueName: fallenName,
      fallenScoutFloor: widget.fallenScoutFloor,
      fallenScoutRoom: widget.fallenScoutRoom,
      isTraderMission: widget.isTraderMission,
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
    final isEarlyExit = !_controller.isObjectiveComplete;
    int keep(int current, int initial) =>
        isEarlyExit ? (current < initial ? current : initial) : current;
    final keepMeds = isEarlyExit
        ? keep(
            player.medkits,
            _controller.initialMedkits + _controller.purchasedTraderMedkits,
          )
        : player.medkits;
    widget.bunkerManager?.completeExpedition(
      goldEarned: player.gold,
      lootedItems: isEarlyExit ? const [] : player.backpack,
      unusedMedkits: keepMeds,
      unusedPsychos: keep(player.psychos, _controller.initialPsychos),
      unusedVodkas: keep(player.vodkas, _controller.initialVodkas),
      unusedKeys: keep(player.keys, _controller.initialKeys),
      unusedLockpicks: keep(player.lockpicks, _controller.initialLockpicks),
      unusedStealthboys:
          keep(player.stealthboys, _controller.initialStealthboys),
      survived: true,
      earlyExit: isEarlyExit,
      remainingHp: player.currentHp,
      caughtSickness: player.caughtSickness,
      becameAddicted: player.isAddicted,
      kills: _controller.sessionKills,
      ratKills: _controller.sessionRatsKilled,
      bossKills: _controller.sessionBossesKilled,
      doorsBreachedThisRun: _controller.sessionDoorsBreached,
      powerStrikesThisRun: _controller.sessionPowerStrikes,
      reconUsedThisRun: _controller.sessionReconUsed,
      survivedLowHp:
          player.currentHp <= (player.maxHp * 0.25).ceil(),
    );
    if (_controller.fallenScoutRescued && widget.fallenScoutId != null) {
      widget.bunkerManager?.clearTraderFallenScout(widget.fallenScoutId!);
    }
    if (widget.isTraderMission && _controller.isObjectiveComplete) {
      widget.bunkerManager?.claimHourlyTraderReward();
    }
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
    if (r < 0 || r >= floors[f].rooms.length) return;

    final isFirstFrame = _lastCamFloor == null;
    _lastCamFloor = f;
    _lastCamRoom = r;

    final targetMatrix = BuildingLayoutMetrics.computeCameraMatrix(
      building: _controller.building,
      floorIndex: f,
      roomIndex: r,
      viewportSize: _viewportSize,
      currentTransform: _transformController.value,
      isFirstFrame: isFirstFrame,
    );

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

  String _objectiveLabel() {
    switch (_controller.building.objectiveType) {
      case MissionObjectiveType.boss:
        return 'APEX BOSS';
      case MissionObjectiveType.extraction:
        return 'BEACON';
      case MissionObjectiveType.rescue:
        return 'RESCUE';
      case MissionObjectiveType.scavenge:
        return 'CACHE';
    }
  }

  void _confirmAbandon() {
    final p = _controller.player;
    final hasAtRisk =
        p.medkits + p.psychos + p.vodkas + p.keys + p.lockpicks + p.stealthboys >
                0 ||
            p.backpack.isNotEmpty ||
            p.gold > 0;
    if (!hasAtRisk) {
      Navigator.of(context).pop();
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: PixelTheme.roomVoid,
        title: Text(
          'ABANDON MISSION?',
          style: PixelTheme.pixelStyle(
            color: PixelTheme.alertRed,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Packed supplies and scavenged loot will be lost if you quit before extracting.',
          style: PixelTheme.pixelStyle(
            color: PixelTheme.textLight,
            fontSize: 10.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'STAY',
              style: PixelTheme.pixelStyle(color: PixelTheme.neonGreen),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: Text(
              'ABANDON',
              style: PixelTheme.pixelStyle(color: PixelTheme.alertRed),
            ),
          ),
        ],
      ),
    );
  }

  void _openBackpack() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.94,
      ),
      backgroundColor: Colors.transparent,
      builder: (_) => BackpackSheet(
        player: _controller.player,
        onUseOrEquip: (idx) => _controller.equipFromBackpack(idx),
        onAutoEquip: () => _controller.autoEquipBest(),
        hasReconTarget: () => _controller.nextReconTarget() != null,
        inCombat: _controller.activeCombat?.status == CombatStatus.inProgress,
        listenable: _controller,
        isInCombat: () =>
            _controller.activeCombat?.status == CombatStatus.inProgress,
        statusLog: () => _controller.lastEventLog,
      ),
    );
  }

  void _openRoomEventModal() => EventModal.showRoomEvent(context, _controller);

  void _restart() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    setState(() {
      _startNewExpedition();
    });
  }

  @override
  Widget build(BuildContext context) {
    final player = _controller.player;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (!Navigator.of(context).canPop()) return;
        if (player.isDead && _controller.isDefeatScreenVisible) {
          Navigator.of(context).pop();
          return;
        }
        _confirmAbandon();
      },
      child: Scaffold(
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
                          objectiveLabel: _objectiveLabel(),
                          isObjectiveComplete: _controller.isObjectiveComplete,
                          floorLabel: _controller.building.floorLabel(
                            _controller.currentFloorIndex,
                          ),
                          onBack: Navigator.of(context).canPop()
                              ? _confirmAbandon
                              : null,
                          onTapBackpack: _openBackpack,
                          onTapMedkit: () => _controller.useMedkit(),
                          onTapPsycho: () => _controller.activatePsycho(),
                          onTapVodka: () => _controller.activateVodka(),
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
          // Clear rescued scout FIRST so a subsequent death by the rescuer
          // does not overwrite and orphan the original fallen scout.
          if (_controller.fallenScoutRescued && widget.fallenScoutId != null) {
            widget.bunkerManager!.clearTraderFallenScout(widget.fallenScoutId!);
          }
          if (widget.isTraderMission &&
              _controller.player.name != 'Vault Intern') {
            widget.bunkerManager!.recordTraderFallenScout(
              starterId: widget.bunkerManager!.selectedStarterId,
              floor: _controller.currentFloorIndex,
              room: _controller.currentRoomIndex,
            );
          }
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
