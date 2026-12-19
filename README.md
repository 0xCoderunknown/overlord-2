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
[![Changelog](https://img.shields.io/badge/Changelog-0.0.9-green.svg)](CHANGELOG.md)

**Overlord 2** is a gritty 2D side-cutaway pixel-art dungeon crawler inspired by *Fallout Shelter* and *Dead Cells*.

You're the Overseer of Vault Bunker 42. Pick a mission contract, choose your scout (**Vance**, **Shina**, **Drifter**, **Sentry Bot**, or unlockable **Alley Cat**), and drop into ruined, radiation-soaked pre-war facilities—breach rooms, survive 1v1 ambushes, crack open scrap piles, ride rickety elevators, and take down the apex monstrosity waiting on the roof.

```
                  ┌──────────────┬──────────────┬──────────────┬────────┐
  FLOOR G+1 (TOP) │ [★ BOSS ★]   │  Corridor    │  Generator   │ [ELEV] │
                  ├──────────────┼──────────────┼──────────────┼────────┤
  FLOOR G0 (ENTRY)│ [▶ ENTRANCE] │ [OUTLINE]    │ [UNEXPLORED] │ [ELEV] │
                  ├──────────────┼──────────────┼──────────────┼────────┤
  FLOOR G-1 (BSMT)│  Clinic      │  Office      │  Storage     │ [ELEV] │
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
* **Aggro & Impact:** Enemies step forward when they spot your scout. Scouts and humanoid enemies visibly swap modular guns and melee weapons—guns kick back with muzzle flashes, melee swings pull back and cleave with red slash arcs, Alpha/Boss enemies loom at `1.2×` scale with a pulsing red aura, and floating numbers pop straight off the target (`-14`, `BLOCKED`, `+50`).
* **No Walls of Math:** No cluttered turn banners or combat spreadsheets—just crisp animations and two-way combat banter.
* **Dramatic Knockdowns:** Defeated fighters freeze at `0 HP`, collapse in a 5-part modular animation with archetype spark/dust bursts, and dissolve into a searchable scrap pile.

### 🧰 Direct Scavenging, Rations & 25% Critical Triage
* **Direct-to-Backpack & Auto-Equip Loot:** Tap `[SCRAP PILE]` drops to scavenge. Empty piles flash `EMPTY JUNK` and fade away; superior weapons or armor auto-equip immediately (moving replaced gear into your floating **Backpack**), where you can also inspect items, eat wasteland rations out of combat, or tap to swap gear.
* **Stealthboy Bypass & Events:** Use Stealthboys to slip past non-boss hostile rooms, and breach sealed Floor Safes, Med Cabinets, and Tripwire Traps.
* **Emergency Medkits:** Trauma Medkits stay locked until your scout drops to **25% HP or lower**—pop one at the brink of death to swing a losing duel.

### 🏛️ Vault Bunker 42 (Between Runs)
* **Quest Board & Roster:** View **Characters** (per-scout Level, Runs, Kills, and Condition), **Weapons**, and **Challenges**, then open **`>> QUEST BOARD <<`** to pick a location (`ABANDONED CLINIC`, `INDUSTRIAL DEPOT`, `HAUNTED HOME`, `BLACK-SITE BUNKER`) and deploy.
* **3-Bed Medbay, Scrap Cooking & Permadeath:** Medkits are scarce (`0` if you're out). Flatlining (`INJURED`) or ration poisoning (`SICK`) benches scouts across **3 Medbay beds**—rotate other scouts to heal, spend a rare Medkit, or cook wasteland scrap for a risky mystery shot (`Heal`, `Poison`, or `Fatal Overdose`, requiring **Burial Cloth** from *Haunted Home* to clear the bed).

---

## 👾 Facility Threats & Gear

| Floor Tier | Hostiles | Loot Pool |
|---|---|---|
| **Tier 1 (Ground)** | Mutated Rat (`22 HP`), Feral Hound (`28 HP`) | Staple Gun (`5-9 DMG`), Rebar Club, Phonebook Vest (`2-4 DR`) |
| **Tier 2 (Mid)** | Desperate Scrapper (`36 HP`), Raider Enforcer (`44 HP`) | Pipe Pistol (`9-15 DMG`), Modified Nailgun, Motorcycle Leathers |
| **Tier 3 (Upper)** | Security Drone (`52 HP`), Feral Ghoul Pack (`48 HP`) | Service Rifle (`16-26 DMG`), Plasma Torch, Riot Suit, Power Frame |
| **Tier 4 (Roof Boss)** | **Featherless Turkey** (`75 HP`, martial artist bird), Battlemech, Behemoth | Tier 3 scrap-pile gear + big Gold bounties |

> Full stat tables and formulas: [Bestiary & Loot Compendium](docs/BESTIARY_AND_LOOT.md) · Design notes: [Design Document](docs/DESIGN_DOCUMENT.md)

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
* `lib/engine/` — Procedural building generator, combat math, bunker manager (`bunker_manager.dart`, `bunker_medbay.dart`, `bunker_storage.dart`), and exploration controller (`exploration_controller.dart`, `exploration_combat.dart`, `exploration_inventory.dart`)
* `lib/presentation/` — Bunker screens, cutaway expedition viewport (`BuildingLayoutMetrics`), and pixel room widgets
* `test/` — Engine, bunker economy, and widget tests

---

## 📄 License

Copyright © 2026 0xCoderunknown. Licensed under the MIT License.
