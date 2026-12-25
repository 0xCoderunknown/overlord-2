# OVERLORD 2 🏢⚔️

```
  ██████╗ ██╗   ██╗███████╗██████╗ ██╗      ██████╗ ██████╗ ██████╗     ██████╗ 
 ██╔═══██╗██║   ██║██╔════╝██╔══██╗██║     ██╔═══██╗██╔══██╗██╔══██╗    ╚════██╗
 ██║   ██║██║   ██║█████╗  ██████╔╝██║     ██║   ██║██████╔╝██║  ██║     █████╔╝
 ██║   ██║╚██╗ ██╔╝██╔══╝  ██╔══██╗██║     ██║   ██║██╔══██╗██║  ██║    ██╔═══╝ 
 ╚██████╔╝ ╚████╔╝ ███████╗██║  ██║███████╗╚██████╔╝██║  ██║██████╔╝    ███████╗
  ╚═════╝   ╚═══╝  ╚══════╝╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═╝  ╚═╝╚═════╝     ╚══════╝
      [ 2D PIXEL-ART FACILITY EXPEDITION CRAWLER // VAULT BUNKER 42 ]
```

[![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?logo=flutter)](https://flutter.dev)
[![Target: Chrome](https://img.shields.io/badge/Web-Google%20Chrome-4285F4?logo=googlechrome)](https://www.google.com/chrome/)
[![Target: Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)](https://www.android.com)
[![Privacy](https://img.shields.io/badge/100%25%20Offline-Zero%20Trackers-brightgreen)](#-100-offline--zero-bloat)
[![Changelog](https://img.shields.io/badge/Changelog-0.2.0-green.svg)](CHANGELOG.md)

**Overlord 2** is a gritty 2D side-cutaway pixel-art dungeon crawler inspired by *Fallout Shelter* and *Dead Cells*.

You're the Overseer of Vault Bunker 42. Pick a mission contract, choose your scout (**Vance**, **Shina**, **Drifter**, **Sentry Bot**, or unlockable **Alley Cat**), and drop into ruined, radiation-soaked pre-war facilities—breach rooms, survive 1v1 ambushes, crack open scrap piles, ride rickety elevators, and take down the apex monstrosity waiting on the roof.

```
                  ┌──────────────┬──────────────┬──────────────┬────────┐
  FLOOR 1         │ [UNEXPLORED] │ [UNEXPLORED] │ [UNEXPLORED] │ [ELEV] │
                  ├──────────────┼──────────────┼──────────────┼────────┤
  G0 (ENTRY)      │ [> ENTRANCE] │ [RECON:SAFE] │ [OUTLINE]    │ [ELEV] │
                  ├──────────────┼──────────────┼──────────────┼────────┤
  G-1 (BASEMENT)  │ [UNEXPLORED] │ [LOCKED]     │ [CLEARED]    │ [ELEV] │
                  └──────────────┴──────────────┴──────────────┴────────┘
```

---

## 🎮 How It Plays

### 🏢 One Living Cutaway Building
No split minimaps or detached battle arenas. Everything happens right inside the building cross-section:
* **Auto-Follow Camera & Breach:** The camera smoothly tracks your scout as you move between rooms and floors (with free manual pan/zoom anytime). Tap glowing doorways (`ENTER`) to push into the fog of war.
* **Backtrack Through Cleared Rooms:** Hostile rooms lock down until the fight is over. Once cleared, walk freely back (`RETURN`) to reach the rickety elevator shaft (`BOARD`) and climb to the next floor.
* **Eyes on the Action:** Your HP bar sits right over your scout's head, enemy HP bars sit over theirs, and sequential two-way banter and room observations appear right inside the room.

### ⚔️ Snappy 1v1 Room Duels
* **Aggro & Impact:** Enemies step forward when they spot your scout. Scouts and humanoid enemies visibly swap modular guns and melee weapons—guns kick back with muzzle flashes, melee swings cleave with slash arcs, Alpha/Boss enemies loom at `1.2×` scale with an intro-only threat flash, and floating numbers pop straight off the target (`-14`, `CRIT!`, `DODGE!`, `POWER`).
* **Hidden `POWER STRIKE`:** Landing a secret `5–8` strikes across rooms arms a manual **`POWER STRIKE`** button (carryable into a Boss fight) for **`2.0×–3.5×`** random damage before re-rolling.
* **No Walls of Math:** No cluttered turn banners or combat spreadsheets—just crisp animations and two-way combat banter.
* **Dramatic Knockdowns:** Defeated fighters freeze at `0 HP`, collapse in a 5-part modular animation with archetype spark/dust bursts, and dissolve into a searchable scrap pile.

### 🧰 Direct Scavenging, Rations & 25% Critical Triage
* **Tap-to-Inspect Loot & Recon:** Tap `[SCRAP PILE]` drops to scavenge straight into your floating **Backpack** (empty piles flash `EMPTY JUNK`). Tapping food, Stimpaks, Psycho, Vodka, or wasteland-only **`Optic Recon Vials`** opens a quick inspect card with clues and `SKIP` vs use buttons.
* **Stealth, Breaching & Events:** Use **Stealthboys** to bypass non-boss hostiles, breach locked safes and bonus doors (`Key 100%`, `Lockpick 60%`, `PRY 35%`), and peek ahead into adjacent/locked rooms in dark shadow with **Optic Recon Vials**.
* **Stimpaks & Emergency Triage:** Backpack **Stimpaks** heal `50% max HP` anytime below full (auto-clearing the `≤25%` emergency prompt when critical).

### 🏛️ Vault Bunker 42 (Between Runs)
* **2×2 Command Hub:** Open **`CHARACTERS`** (`SCOUTS | ENEMIES`), **`ARMORY`** (`WEAPONS | ARMOR`), **`MEDBAY`**, and **`TRADER`**, click the **`CHALLENGES`** badge next to **`CAPS`**, check live **`SQUAD STATUS`** HP bars, or hit **`>> QUEST BOARD <<`** (`EASY` / `MEDIUM` / `HARD` / `DEATH`).
* **3-Bed Medbay & 2-Tab Trader:** Scouts below 100% HP, `INJURED`, `SICK`, or `ADDICTED` occupy **3 visual Medbay beds** for persistent HP rest healing (`+35%` per run) or animated `Stimpak` / `De-Addiction Kit` (`Buffout`) injections. The **Trader** splits into **`MARKET`** (7 essentials) and **`GAMBLE • MISSION`** (escalating mystery cards + hourly seeded contracts & rescues).

---

## 👾 Facility Threats & Gear

| Floor Tier | Hostiles | Loot Pool |
|---|---|---|
| **Tier 1 (Ground)** | Mutated Rat (`22 HP`), Feral Hound (`28 HP`) | Staple Gun (`5-9 DMG`), Rebar Club, Phonebook Vest (`2-4 DR`) |
| **Tier 2 (Mid)** | Desperate Scrapper (`36 HP`), Raider Enforcer (`44 HP`) | Pipe Pistol (`9-15 DMG`), Modified Nailgun, Motorcycle Leathers |
| **Tier 3 (Upper)** | Security Drone (`52 HP`), Feral Ghoul (`48 HP`) | Service Rifle (`16-26 DMG`), Plasma Torch, Riot Suit, Power Frame |
| **Tier 4 (Roof Boss)** | **Featherless Turkey** (`75 HP`, martial artist bird), Battlemech, Behemoth | Tier 3 scrap-pile gear + big Gold bounties |

> Base stats shown above. `EASY` scales HP/DMG down (`0.75×/0.80×` non-boss, `0.85×` boss), while `HARD` (`1.10×`) and `DEATH` (`1.20×`) scale up. Full tables: [Bestiary & Loot Compendium](docs/BESTIARY_AND_LOOT.md) · Design notes: [Design Document](docs/DESIGN_DOCUMENT.md)

---

## 🔒 100% Offline & Zero Bloat

* **No Network Calls:** Zero `http`, `dio`, analytics, telemetry, or ads.
* **System Monospace Font:** Built-in `'monospace'` only—no runtime Google Fonts downloads.
* **Zero Internet Permissions:** Safe, self-contained local play with automatic offline save persistence.

---

## 🚀 Run Locally

Requires [Flutter SDK](https://docs.flutter.dev) (`3.50+` / Dart `3.14+`) and **Google Chrome** for web runs.

```powershell
# Play in Google Chrome
flutter run -d chrome

# Static analysis & automated tests
flutter analyze
flutter test
```

### Project Layout
* `lib/domain/` — Pure Dart models (`models.dart`, `vault_models.dart`, `weapon_visual.dart`)
* `lib/data/` — Bestiary, gear tables, and Vault archive datasets
* `lib/engine/` — Procedural building generator, combat math, bunker manager (`bunker_manager.dart`, `bunker_trader.dart`, `bunker_storage.dart`), and exploration controller (`exploration_controller.dart`, `exploration_combat.dart`, `exploration_inventory.dart`)
* `lib/presentation/` — Bunker screens, cutaway expedition viewport (`BuildingLayoutMetrics`), and pixel room widgets
* `test/` — Engine, bunker economy, and widget tests

---

## 📄 License

Copyright © 2026 0xCoderunknown. Licensed under the MIT License.
