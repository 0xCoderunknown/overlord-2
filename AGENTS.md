# OVERLORD 2 — AI Operating Constitution

> **100% AI-Developed & AI-Maintained.** Read this file before planning, analyzing, or modifying code.  
> **App:** Overlord 2 (2D Pixel-Art Building Expedition Crawler) | **Stack:** Flutter / Dart `^3.14.0` / `material_ui` / `ChangeNotifier` (100% Offline)  
> **Docs:** `docs/DESIGN_DOCUMENT.md` | `docs/BESTIARY_AND_LOOT.md` | `docs/OVERLORD_IMPORT_MANIFEST.md`

---

## 1. Core Directives & Constraints

1. **100% Offline & Privacy:** Never add network packages (`http`, `dio`, analytics, ads), Google Fonts runtime downloads (use `'monospace'`), or `INTERNET` Android permissions.
2. **Pixel Aesthetic:** Render pixel art with `FilterQuality.none`. Preserve room states: `unrevealed`, `outline`, `active`, `cleared`.
3. **UI Imports:** Strictly `package:material_ui/material_ui.dart` in presentation; never `package:flutter/material.dart`.
4. **Targets & Verification:** Manual web runs target Chrome (`flutter run -d chrome`). Automated checks use `flutter analyze` and `flutter test`.
5. **Indian Date Format (`DD-MM-YYYY`):** All human-facing dates in UI, logs, `CHANGELOG.md`, and docs must use `DD-MM-YYYY` (or `DD-MM-YY`). Never `YYYY-MM-DD` or `MM/DD/YYYY`.
6. **Git, Versioning & Changelog:**
   - Never autonomously `git commit`, `git push`, deploy, or bump versions in `pubspec.yaml`, `CHANGELOG.md`, or `README.md` unless explicitly commanded.
   - Log only significant player-facing gameplay/UI changes under `## [Unreleased]` in `CHANGELOG.md` (no internal refactors, line counts, or test runs). Merge minor fixes and tweaks into concise, high-signal bullets so critical changes stay prominent.
7. **Creative Ownership:** Answer pure design questions cleanly first; otherwise prototype and iterate directly in the working tree while keeping offline purity, `flutter analyze`, and `flutter test` green.
8. **No Bandaid Fixes:** Avoid quick workarounds or duplicated constants. When a cleaner structural fix or small redesign would be more durable, briefly propose it and ask the user first before implementing it (execute cleanly once approved).

---

## 2. Core Gameplay Invariants

- **Fog of War & Backtracking:** Unexplored rooms stay blacked out; clearing reveals adjacent outlines and unlocks free backtracking to elevators.
- **Vertical Transit & Boss:** Elevators connect floors; Apex Boss Chamber spawns on the top floor furthest from the elevator.
- **Auto-Battler & Death Cadence:** 1v1 duels auto-resolve with 1.0s pre-strike announcements; defeated units freeze 0.5s at 0 HP, collapse via 5-part modular rig (`1.0s`), then become searchable scrap piles.
- **Combat Banter:** `BanterEngine` + `BanterDatabase` drive round-scaled exchanges (no 3-round cap); animals emit non-verbal critter noises/hisses.
- **Emergency Heal & Stealthboy:** Emergency `MED` prompt locks until Scout HP $\le 25\%$ max vitality; backpack Stimpaks heal `50%` max HP anytime below full and auto-clear the prompt. Stealthboys bypass non-boss hostile rooms.
- **Direct Scavenging:** Scrap piles add loot directly to `ScoutCharacter.backpack` (no keep/scrap prompt); empty junk shows a quip + `EMPTY JUNK`.
- **HUD, Viewport & Bunker:** `ExpeditionOverlayHud` (floating corner pills: `← SCOUT • C • K`, `BACKPACK`, conditional `MED` / `EXTRACT`) + `BuildingViewport` (`360×190` rooms, `368×198` strides in `BuildingLayoutMetrics`, center-aligned `1.25×–1.55×` zoom) drive the expedition UI; `OverseerScreen` opens `MissionScreen`, the clickable `CHALLENGES` badge next to `CAPS`, and the 2×2 hub (`CharactersScreen`, `WeaponsScreen`, `MedbayScreen`, `TraderScreen`). Web runs wrap in an `860×420` landscape frame with auto-follow camera.

---

## 3. Architecture & Layer Rules

- **`domain/` (`models.dart`, `vault_models.dart`, `building_metrics.dart`):** Pure Dart only (`dart:*` + `domain/`). Never import Flutter, `engine/`, `data/`, or `presentation/`.
- **`data/` (`game_database.dart`, `banter_database.dart`, `vault_archive/`):** Static datasets (`dart:*` + `domain/`). Never hardcode large content pools in `engine/` or `presentation/`.
- **`engine/`:** Pure engines (`BanterEngine`, `BuildingGenerator`, `CombatEngine`) use `dart:*`, `domain/`, `data/` only. Reactive controllers (`ExplorationController` + `exploration_combat.dart` / `exploration_inventory.dart`, `BunkerManager` + `bunker_trader.dart`) may import `package:flutter/foundation.dart` solely for `ChangeNotifier`. Never import `presentation/` or `material_ui`.
- **`presentation/` (`bunker/`, `screens/`, `widgets/` including `room/` with `BuildingLayoutMetrics`, `SpriteCatalog`, `WeaponCatalog`, `SpriteMotionEngine`, `WalkSplitCache`, `WholeBodySpriteView`, `whole_body_painters.dart`, `terminal/`, `expedition_overlay_hud.dart`, `building_viewport.dart`, `backpack_sheet.dart`):** Keep files modular (`< 400` lines target).

---

## 4. Verification & Token Efficiency

- **Token & Context Efficiency:**
  - Search with `Select-String` / `rg` and read only needed line ranges. Do **not** inspect `../overlord-game` unless explicitly asked or updating `docs/OVERLORD_IMPORT_MANIFEST.md`.
  - Run targeted tests during iteration; run the full gate once after final code edits (skip Flutter runs on pure doc edits).
- **Mandatory Gate (after code/test edits):** Support seeded RNG for deterministic engine tests; never use `skip:` or weaken assertions. Run `flutter analyze` (0 issues) and `flutter test` (100% passing).
