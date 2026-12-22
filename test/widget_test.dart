import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overlord_2/data/game_database.dart';
import 'package:overlord_2/domain/models.dart';
import 'package:overlord_2/domain/vault_models.dart';
import 'package:overlord_2/engine/banter_engine.dart';
import 'package:overlord_2/engine/building_generator.dart';
import 'package:overlord_2/engine/bunker_manager.dart';
import 'package:overlord_2/engine/exploration_controller.dart';
import 'package:overlord_2/main.dart';
import 'package:overlord_2/presentation/bunker/facility_screen.dart';
import 'package:overlord_2/presentation/bunker/mission_screen.dart';
import 'package:overlord_2/presentation/bunker/overseer_screen.dart';
import 'package:overlord_2/presentation/bunker/widgets/medbay_beds_panel.dart';
import 'package:overlord_2/presentation/bunker/widgets/workshop_panel.dart';
import 'package:overlord_2/presentation/screens/expedition_screen.dart';
import 'package:overlord_2/presentation/widgets/backpack_sheet.dart';
import 'package:overlord_2/presentation/widgets/building_viewport.dart';
import 'package:overlord_2/presentation/widgets/room/building_layout_metrics.dart';
import 'package:overlord_2/presentation/widgets/room/room_background_view.dart';
import 'package:overlord_2/presentation/widgets/room/room_interior_content.dart';
import 'package:overlord_2/presentation/widgets/room/sprite_catalog.dart';
import 'package:overlord_2/presentation/widgets/room/sprite_motion_engine.dart';
import 'package:overlord_2/presentation/widgets/room/weapon_catalog.dart';

void main() {
  testWidgets('Overlord 2 renders Overseer Command Deck and launches expedition', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Overlord2App());
    await tester.pumpAndSettle();

    // Verify Overseer Hub is displayed
    expect(find.byType(OverseerScreen), findsOneWidget);
    expect(find.textContaining('VAULT COMMAND CENTER'), findsOneWidget);
    expect(find.text('CHARACTERS'), findsOneWidget);
    expect(find.text('WEAPONS'), findsOneWidget);
    expect(find.text('WORKSHOP'), findsOneWidget);
    expect(find.text('MEDBAY'), findsOneWidget);
    expect(find.textContaining('CHALLENGES'), findsOneWidget);

    // Open Quest Board -> Select Location -> Select Scout -> Deploy
    await tester.ensureVisible(find.text('>> QUEST BOARD <<'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('>> QUEST BOARD <<'));
    await tester.pumpAndSettle();

    expect(find.text('QUEST BOARD'), findsOneWidget);
    expect(find.text('HAUNTED HOME'), findsOneWidget);

    await tester.tap(find.text('ABANDONED CLINIC'));
    await tester.pumpAndSettle();

    expect(find.text('SELECT SCOUT TO DEPLOY'), findsOneWidget);
    await tester.tap(find.text('Shina'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('>> DEPLOY SHINA <<'));
    await tester.pumpAndSettle();

    // Confirm the pre-launch triage warning when deploying with 0 Stimpaks
    expect(find.text('⚠ 0 STIMPAKS PACKED'), findsOneWidget);
    await tester.tap(find.text('DEPLOY ANYWAY'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Verify Expedition screen is launched with Shina and prominent Backpack dock
    expect(find.byType(ExpeditionScreen), findsOneWidget);
    expect(find.text('SHINA'), findsOneWidget);
    expect(find.textContaining('BACKPACK (0)'), findsOneWidget);
    expect(find.text('G0'), findsOneWidget);

    // Open Backpack sheet and verify gear, vitals, and packed counter render
    await tester.tap(find.textContaining('BACKPACK (0)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('EQUIPMENT & BACKPACK'), findsOneWidget);
    expect(find.textContaining('HP:'), findsOneWidget);
    expect(find.text('0 PACKED'), findsOneWidget);
  });

  testWidgets('FacilityScreen renders Medbay beds and crafting materials', (
    WidgetTester tester,
  ) async {
    final bunker = BunkerManager();
    await tester.pumpWidget(
      MaterialApp(
        home: FacilityScreen(bunkerManager: bunker),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MEDICAL BAY'), findsOneWidget);
    expect(find.byType(MedbayBedsPanel), findsOneWidget);
  });

  testWidgets('MissionScreen renders 2x2 Quest Board without scroll and opens Scout step', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(860, 420);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final bunker = BunkerManager();
    await tester.pumpWidget(
      MaterialApp(home: MissionScreen(bunkerManager: bunker)),
    );
    await tester.pumpAndSettle();

    expect(find.text('QUEST BOARD'), findsOneWidget);
    expect(find.text('ABANDONED CLINIC'), findsOneWidget);
    expect(find.text('INDUSTRIAL DEPOT'), findsOneWidget);
    expect(find.text('HAUNTED HOME'), findsOneWidget);
    expect(find.text('BLACK-SITE BUNKER'), findsOneWidget);

    // HAUNTED HOME is locked on a fresh bunker; ABANDONED CLINIC is always open.
    expect(find.textContaining('LOCKED: DEFEAT 1 APEX BOSS'), findsOneWidget);
    await tester.tap(find.text('ABANDONED CLINIC'));
    await tester.pumpAndSettle();

    expect(find.text('SELECT SCOUT TO DEPLOY'), findsOneWidget);
    expect(find.text('>> DEPLOY VANCE <<'), findsOneWidget);
  });

  testWidgets('BackpackSheet stacks consumables and renders PASSIVE, POCKET, and EQUIP badges', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(860, 420);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final keyItem = GameDatabase.consumables.firstWhere((c) => c.id == 'c_key');
    final weapon = GameDatabase.getWeaponsByTier(1).first;
    final player = ScoutCharacter(
      name: 'Vance',
      backpack: [
        GameDatabase.burialCloth,
        GameDatabase.burialCloth,
        keyItem,
        weapon,
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BackpackSheet(
            player: player,
            onUseOrEquip: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4 PACKED'), findsOneWidget);
    expect(find.text('x2'), findsOneWidget);
    expect(find.text('PASSIVE'), findsOneWidget);
    expect(find.text('POCKET'), findsOneWidget);
    expect(find.text('EQUIP'), findsOneWidget);
  });

  test('SpriteCatalog maps every starter and enemy to an existing asset file', () {
    for (final starter in GameDatabase.starters) {
      final spec = SpriteCatalog.forHero(ScoutCharacter(name: starter.name));
      expect(File(spec.assetPath).existsSync(), isTrue, reason: starter.name);
      expect(
        starter.portraitAsset,
        spec.assetPath,
        reason: '${starter.name} portrait should match in-room sprite',
      );
    }
    final intern = SpriteCatalog.forHero(ScoutCharacter(name: 'Vault Intern'));
    expect(File(intern.assetPath).existsSync(), isTrue);

    final allEnemies = [
      ...GameDatabase.getTier1Enemies(),
      ...GameDatabase.getTier2Enemies(),
      ...GameDatabase.getTier3Enemies(),
      ...GameDatabase.getApexBosses(),
    ];
    final expectedEnemyAssets = {
      'Mutated Rat': 'assets/images/enemies/mutated_rat.png',
      'Feral Hound': 'assets/images/enemies/feral_hound.png',
      'Desperate Scrapper': 'assets/images/enemies/scrapper_body.png',
      'Raider Enforcer': 'assets/images/enemies/raider_body.png',
      'Security Drone': 'assets/images/enemies/security_drone.png',
      'Feral Ghoul': 'assets/images/enemies/feral_ghoul.png',
      'Featherless Turkey': 'assets/images/enemies/featherless_turkey.png',
      'Pre-War Battlemech': 'assets/images/enemies/battlemech.png',
      'Irradiated Behemoth': 'assets/images/enemies/behemoth.png',
    };
    for (final enemy in allEnemies) {
      final spec = SpriteCatalog.forEnemy(enemy);
      expect(File(spec.assetPath).existsSync(), isTrue, reason: enemy.name);
      expect(
        spec.assetPath,
        expectedEnemyAssets[enemy.name],
        reason: '${enemy.name} mapped to wrong sprite',
      );
    }

    final scrapper = GameDatabase.getTier2Enemies().first;
    expect(scrapper.kind, EnemyKind.scrapper);
    expect(BanterEngine.classify(scrapper), EnemySpeakerKind.human);
    expect(
      BanterEngine.classify(GameDatabase.getTier1Enemies().first),
      EnemySpeakerKind.animal,
    );
  });

  test('WeaponCatalog distinguishes ranged guns from melee weapons', () {
    for (final tier in [1, 2, 3]) {
      for (final w in GameDatabase.getWeaponsByTier(
        tier,
        unlockedIds: {'unlock_bat'},
      )) {
        final expectedRanged = switch (w.id) {
          'w_rebar' || 'w_nail_bat' => false,
          _ => true,
        };
        expect(
          WeaponCatalog.isRangedWeapon(w),
          expectedRanged,
          reason: '${w.id} (${w.name})',
        );
        final held = WeaponCatalog.forEquipment(w);
        expect(held, isNotNull, reason: '${w.id} missing held weapon');
        expect(
          File(held!.assetPath).existsSync(),
          isTrue,
          reason: held.assetPath,
        );
      }
    }
    for (final starter in GameDatabase.starters) {
      final held = WeaponCatalog.forEquipment(starter.weapon);
      if (held != null) {
        expect(File(held.assetPath).existsSync(), isTrue, reason: starter.name);
      }
    }
    expect(WeaponCatalog.isRangedForEnemy(GameDatabase.getTier1Enemies().first), isFalse);
    expect(WeaponCatalog.isRangedForEnemy(GameDatabase.getTier2Enemies()[1]), isTrue);
    expect(WeaponCatalog.isRangedForEnemy(GameDatabase.getTier3Enemies().first), isTrue);
  });

  test('Item.fromEquipmentItem wires weapon UI cards to real weapon sprites', () {
    for (final tier in [1, 2, 3]) {
      for (final w in GameDatabase.getWeaponsByTier(
        tier,
        unlockedIds: {'unlock_bat'},
      )) {
        final item = Item.fromEquipmentItem(w);
        expect(item.imagePath, isNotNull, reason: w.id);
        expect(
          item.imagePath!.startsWith('assets/images/weapons/'),
          isTrue,
          reason: '${w.id} -> ${item.imagePath}',
        );
        expect(File(item.imagePath!).existsSync(), isTrue, reason: item.imagePath);
      }
    }
  });

  test('SpriteMotionEngine produces melee wind-up/cleave and ranged recoil VFX', () {
    final windup = SpriteMotionEngine.attackEnvelope(progress: 0.20, isRanged: false);
    final cleave = SpriteMotionEngine.attackEnvelope(progress: 0.56, isRanged: false);
    expect(windup, lessThan(0.0));
    expect(cleave, closeTo(1.0, 0.01));

    final meleeWindupPose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.wholeBody,
      spriteHeight: 62,
      idleValue: 0.0,
      walkValue: 0.0,
      attackProgress: 0.15,
      deathValue: 0.0,
      isWalking: false,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: false,
      hasAura: false,
    );
    expect(meleeWindupPose.showAttackVfx, isFalse);

    final meleeSlashPose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.wholeBody,
      spriteHeight: 62,
      idleValue: 0.0,
      walkValue: 0.0,
      attackProgress: 0.45,
      deathValue: 0.0,
      isWalking: false,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: false,
      hasAura: false,
    );
    expect(meleeSlashPose.showAttackVfx, isTrue);

    final gunKickPose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.wholeBody,
      spriteHeight: 62,
      idleValue: 0.0,
      walkValue: 0.0,
      attackProgress: 0.15,
      deathValue: 0.0,
      isWalking: false,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: true,
      hasAura: true,
    );
    expect(gunKickPose.showAttackVfx, isTrue);
    expect(gunKickPose.weaponRecoilX, lessThan(0.0));
    expect(gunKickPose.auraAlpha, greaterThan(0.0));

    final walkPose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.wholeBody,
      spriteHeight: 62,
      idleValue: 0.0,
      walkValue: 0.25,
      attackProgress: 0.0,
      deathValue: 0.0,
      isWalking: true,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: true,
      hasAura: false,
      hasSplitLegs: true,
    );
    expect(walkPose.backLegAngle, lessThan(0.0));
    expect(walkPose.frontLegAngle, greaterThan(0.0));
    expect(walkPose.backLegAngle, closeTo(-walkPose.frontLegAngle, 0.001));

    final idleSplitPose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.wholeBody,
      spriteHeight: 62,
      idleValue: 0.25,
      walkValue: 0.25,
      attackProgress: 0.0,
      deathValue: 0.0,
      isWalking: false,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: true,
      hasAura: false,
      hasSplitLegs: true,
    );
    expect(idleSplitPose.backLegAngle, 0.0);
    expect(idleSplitPose.frontLegAngle, 0.0);
  });

  test('BuildingLayoutMetrics keeps left and right combatant slots symmetric inside room bounds', () {
    const innerW = BuildingLayoutMetrics.roomStride -
        BuildingLayoutMetrics.roomMargin * 2;
    final leftCenter =
        BuildingLayoutMetrics.localSlotCenterX(innerW, isOnLeft: true);
    final rightCenter =
        BuildingLayoutMetrics.localSlotCenterX(innerW, isOnLeft: false);

    expect(leftCenter + rightCenter, closeTo(innerW, 0.001));

    final halfSlot = BuildingLayoutMetrics.combatantSlotWidth / 2;
    expect(leftCenter - halfSlot, greaterThanOrEqualTo(12.0));
    expect(rightCenter + halfSlot, lessThanOrEqualTo(innerW - 12.0));
  });

  test('SpriteCatalog defines valid attackOrigin anchors for non-modular units', () {
    final nonModularEnemies = [
      ...GameDatabase.getTier1Enemies(),
      ...GameDatabase.getTier3Enemies(),
      ...GameDatabase.getApexBosses(),
    ];
    for (final enemy in nonModularEnemies) {
      final spec = SpriteCatalog.forEnemy(enemy);
      expect(spec.attackOrigin, isNotNull, reason: enemy.name);
      expect(spec.attackOrigin!.dx, inInclusiveRange(0.0, 1.0), reason: enemy.name);
      expect(spec.attackOrigin!.dy, inInclusiveRange(0.0, 1.0), reason: enemy.name);
    }

    final drone = GameDatabase.getTier3Enemies().first;
    final droneSpec = SpriteCatalog.forEnemy(drone);
    expect(droneSpec.attackOrigin!.dy, greaterThan(0.85));

    final catSpec = SpriteCatalog.forHero(ScoutCharacter(name: 'Alley Cat'));
    expect(catSpec.attackOrigin, isNotNull);
  });

  test('Cattle Prod uses thrust poke motion with cyan flash VFX', () {
    final prod = WeaponCatalog.batteryArc;
    expect(prod.isRanged, isFalse);
    expect(prod.isThrust, isTrue);
    expect(prod.flashColor, isNotNull);

    final swingPose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.heavy,
      spriteHeight: 66,
      idleValue: 0.0,
      walkValue: 0.0,
      attackProgress: 0.50,
      deathValue: 0.0,
      isWalking: false,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: false,
      hasAura: false,
    );
    final pokePose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.heavy,
      spriteHeight: 66,
      idleValue: 0.0,
      walkValue: 0.0,
      attackProgress: 0.50,
      deathValue: 0.0,
      isWalking: false,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: false,
      hasAura: false,
      isThrust: true,
    );
    expect(pokePose.weaponRecoilX, greaterThan(swingPose.weaponRecoilX));
    expect(pokePose.weaponAngleDelta.abs(), lessThan(swingPose.weaponAngleDelta.abs()));
  });

  test('RoomBackgroundView maps every non-elevator RoomType to an existing backdrop', () {
    for (final type in RoomType.values) {
      final path = RoomBackgroundView.assetFor(type);
      if (type == RoomType.elevator) {
        expect(path, isNull);
      } else {
        expect(path, isNotNull, reason: type.name);
        expect(File(path!).existsSync(), isTrue, reason: path);
      }
    }
  });

  test('ExplorationController keeps constant visual walk speed on return trips', () {
    final building = Building(
      id: 'b_walk_speed',
      name: 'Walk Speed Test',
      floors: [
        Floor(
          floorIndex: 0,
          rooms: [
            Room(
              floorIndex: 0,
              roomIndex: 0,
              type: RoomType.entrance,
              contentType: ContentType.empty,
              state: RoomState.active,
            ),
            Room(
              floorIndex: 0,
              roomIndex: 1,
              type: RoomType.corridor,
              contentType: ContentType.empty,
              state: RoomState.outline,
            ),
            Room(
              floorIndex: 0,
              roomIndex: 2,
              type: RoomType.elevator,
              contentType: ContentType.empty,
              state: RoomState.outline,
            ),
          ],
        ),
      ],
    );
    final controller = ExplorationController(
      building: building,
      player: ScoutCharacter(name: 'Vance'),
      buildingGenerator: BuildingGenerator(),
    );
    addTearDown(controller.dispose);

    final startX = BuildingLayoutMetrics.scoutPosition(
      building,
      0,
      0,
      isScoutOnLeft: true,
    ).dx;
    expect(controller.moveTo(0, 1), isTrue);
    final forwardX = BuildingLayoutMetrics.scoutPosition(
      building,
      0,
      1,
      isScoutOnLeft: controller.isScoutOnLeft,
    ).dx;
    final forwardSpeed = (forwardX - startX).abs() / controller.walkDurationMs;

    expect(controller.moveTo(0, 0), isTrue);
    final returnX = BuildingLayoutMetrics.scoutPosition(
      building,
      0,
      0,
      isScoutOnLeft: controller.isScoutOnLeft,
    ).dx;
    final returnSpeed = (returnX - forwardX).abs() / controller.walkDurationMs;

    // Return trip must match forward walk speed within rounding tolerance.
    expect(returnSpeed, closeTo(forwardSpeed, 0.005));
  });

  test('RoomInteriorContent maps every prop and event to an existing sprite file', () {
    expect(File(RoomInteriorContent.scrapPileAsset).existsSync(), isTrue);
    expect(File(RoomInteriorContent.bossCacheAsset).existsSync(), isTrue);
    for (final ev in RoomEventType.values) {
      final path = RoomInteriorContent.assetForEvent(ev);
      expect(File(path).existsSync(), isTrue, reason: '${ev.name} -> $path');
    }
  });

  testWidgets('Adjacent locked bonus door shows BREACH and opens breach modal', (
    WidgetTester tester,
  ) async {
    final lockedRoom = Room(
      floorIndex: 0,
      roomIndex: 1,
      type: RoomType.storage,
      contentType: ContentType.scrap,
      scrapPile: ScrapPile(id: 'locked_s1', containedItem: null),
      state: RoomState.outline,
      isLocked: true,
    );
    final building = Building(
      id: 'b_locked_ui',
      name: 'Locked UI Test',
      floors: [
        Floor(
          floorIndex: 0,
          rooms: [
            Room(
              floorIndex: 0,
              roomIndex: 0,
              type: RoomType.entrance,
              contentType: ContentType.empty,
              state: RoomState.active,
            ),
            lockedRoom,
          ],
        ),
      ],
    );
    final controller = ExplorationController(
      building: building,
      player: ScoutCharacter(name: 'Vance'),
    );
    addTearDown(controller.dispose);

    expect(controller.canMoveTo(0, 1), isFalse);
    expect(controller.canInteractWith(0, 1), isTrue);

    final tc = TransformationController();
    addTearDown(tc.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildingViewport(
            controller: controller,
            transformController: tc,
            onViewportSize: (_) {},
            onOpenRoomEvent: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('LOCKED DOOR'), findsOneWidget);
    expect(find.text('BREACH'), findsOneWidget);

    await tester.tap(find.text('LOCKED DOOR'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('LOCKED BONUS DOOR'), findsOneWidget);
  });

  testWidgets('WorkshopPanel switches between SHADY TRADER and WORKSHOP tabs cleanly', (
    WidgetTester tester,
  ) async {
    final bunker = BunkerManager();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: WorkshopPanel(bunker: bunker)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SHADY TRADER • CAPS'), findsOneWidget);
    expect(find.text('WORKSHOP • SCRAP'), findsOneWidget);
    expect(find.textContaining('100 CAPS'), findsOneWidget);
    expect(find.textContaining('TAP • 40 CAPS'), findsNWidgets(5));
    expect(find.text('HOURLY TRADER MISSION'), findsOneWidget);

    await tester.tap(find.text('WORKSHOP • SCRAP'));
    await tester.pumpAndSettle();

    expect(find.textContaining('CRAFT'), findsWidgets);
    expect(find.textContaining('SCRAP'), findsWidgets);
  });

  test('SecurityDrone is smaller/higher and unarmed lunge differs from static', () {
    final droneSpec = SpriteCatalog.forEnemy(
      GameDatabase.getTier3Enemies().first,
    );
    expect(droneSpec.width, 42);
    expect(droneSpec.height, 44);

    final hoverPose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.floating,
      spriteHeight: 44,
      idleValue: 0.0,
      walkValue: 0.0,
      attackProgress: 0.0,
      deathValue: 0.0,
      isWalking: false,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: true,
      hasAura: false,
    );
    expect(hoverPose.offsetY, lessThanOrEqualTo(-17.0));

    final lungePose = SpriteMotionEngine.evaluate(
      mode: SpriteAnimMode.quadruped,
      spriteHeight: 40,
      idleValue: 0.0,
      walkValue: 0.0,
      attackProgress: 0.50,
      deathValue: 0.0,
      isWalking: false,
      isShaking: false,
      isLyingOnGround: false,
      isRanged: false,
      hasAura: false,
      isUnarmedLunge: true,
    );
    expect(lungePose.offsetX, greaterThan(12.0));
  });
}
