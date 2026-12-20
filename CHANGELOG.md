# OVERLORD 2 // Changelog

All notable player-facing changes and milestones for **Overlord 2** are documented here.
Versioning adheres to `0.0.1`, `0.0.2`, `0.0.3`... format; dates strictly use `DD-MM-YYYY`.

---

## [Unreleased]

- **Consistent Walk Speed:** Fixed scouts moving nearly twice as fast on short return trips and elevator transitions by keeping walking pace locked to actual room distance across every direction.
- **Grounded Combatants & Deploy Layout Fix:** Moved combatant nameplates (`NAME (HP)`) above HP bars and seated contact shadows directly under sprites so scouts, animals, and enemies rest firmly on the floor rail (while floating drones hover above their shadow), and tightened the landscape deploy dossier with safe scrolling to eliminate the bottom overflow on compact phones.
- **Witty Scout-Aware Banter Overhaul:** Kept `Mutated Rat` and `Feral Hound` strictly non-verbal (`"....."` / critter noises) with funny scout reactions, kept `Featherless Turkey`'s deadpan kung-fu boss gags, shifted ghouls to raspy guttural noises, gave `Sentry Bot` and `Alley Cat` their own reply styles, added seed variety to robots/bosses/ghouls, removed hardcoded `"Vance"` and `"roof"` lines, and expanded the in-room banter pill to 2 lines so punchlines never clip.
- **Custom Room Backdrops & VFX Alignment:** Added 7 dark, low-contrast `720×380` pixel-art cutaway room backgrounds (`Entrance`, `Corridor`, `Office`, `Clinic`, `Generator`, `Storage`, `Apex Boss Chamber`) with subtle dimming scrims, crisp walking-rail highlights, and clipped ceiling hazard stripes; aligned muzzle flashes and red slash arcs to measured barrel/claw/jaw anchors inside animated sprite transforms (fixing `Security Drone` firing below its eye instead of its underslung barrel).
- **Room Positioning, Manual Loadout & Scout Avatars:** Centered scouts and enemies on shared mirror-symmetric room slots (`22%` / `78%`) with fixed `120px` slots and ellipsized nameplates so names never spill past room walls; defaulted pre-run `STIM`, `PSY`, and `VOD` loadout counts to `0` (and added the loadout bar in portrait view); replaced legacy OL-1 scout portraits with each character's matching pixel-art avatar (`Vance`, `Shina`, `Drifter`, `Sentry Bot`, `Alley Cat`).

---

## [0.0.9] - 19-12-2026

- **Scout Walk Animation & Enemy Fixes:** Added articulated swinging-leg walking for playable scouts and `Desperate Scrapper` (replacing the rigid bouncing glide), fixed `Desperate Scrapper` wrongly displaying as a `Mutated Rat`, speaking animal banter, and counting toward the **Alley Cat** rat-kill unlock, and updated combat banter replies to show the active scout's name instead of always `VANCE:`.
- **Custom Sprites, Modular Weapons & Motion Engine:** Added dark-outlined pixel-art sprites for all enemies, Apex Bosses, and playable scouts on one shared `2 px/unit` grid, plus 5 unarmed humanoid bodies (`Vance`/`Vault Intern`, `Shina`, `Drifter`, `Sentry Bot`, `Desperate Scrapper`) and 7 side-view held weapons (`Staple Gun`, `Pipe Pistol`, `Nailgun`, `Plasma Torch`, `Shotgun`, `Service Rifle`, `Rusted Rebar Club`) wired to both in-room hands and Backpack/Armory cards. Added `SpriteMotionEngine` for melee wind-up→cleave slash arcs, gun kickback recoil/muzzle flashes at the weapon tip, archetype motion, and `1.2×` scale + pulsing red aura on Alpha/Boss enemies.
- **Survival Economy, Chems & Cook-to-Discover:** Added `★`–`★★★★` contract stars, a 5-slot pre-run supply loadout (`Stimpak`, `Psycho`, `Vodka`) deducted on launch and lost on quit/death, a `25`-item Vault stash cap, run-only rations, 3-room `Psycho` (`+30% DMG` + aura) and `Vodka` (`+30% Immunity` + aura) buffs with random addiction (`-10%`), `Buffout` instant addiction cure, and Cook-to-Discover mystery mixes that reveal risks as you test them.
- **Combat Attack Animations:** Added scout weapon recoil + pixel muzzle flash and enemy melee lunge/swing + slash arc animations on every strike, plus delayed boss intro alerts until after the scout enters and the camera pans.
- **Quest Board, Room Polish & Objective HUD:** Fitted the 4 Quest Board contracts into a zero-scroll 2×2 landscape grid with cleaner subtitles, auto-skipped unavailable scouts on deploy, fixed enemy reveal delays and scrap piles flipping sides on room entry, and added a top-right `OBJ` + floor pill to the expedition HUD.
- **Local Save Persistence & Pixel Item Icons:** Wired automatic offline save persistence (`SharedPreferences`) for Caps, Stash, Medbay, Challenges, and Scout stats across restarts, and replaced Material fallback icons for Psycho, Stealthboy, Master Key, and crafting materials with custom `16×16` pixel-art sprites.
- **Half-Speed Movement Pacing:** Halved room-to-room walking and elevator ride speeds with a matching slower stride animation.
- **Backpack Overhaul & Material Protection:** Converted `BackpackSheet` to a full-width 2-pane landscape layout, stacked identical consumables, protected Bunker-only materials (`PASSIVE`) and active Psycho from accidental waste, banked unused pocketed Keys and Stealthboys on extraction, fixed food/item tier colors, and added live scout vitals (`HP`, `MED`, `KEY`, `STEALTH`, `PSYCHO`), in-sheet action feedback, clear action badges (`BELT`, `POCKET`, `INJECT`, combat-aware `EAT`), and `N PACKED` count.

---

## [0.0.8] - 14-12-2026

- **Random Depth & Underground Basements (`G-2` to `G+3`):** Decoupled building size from difficulty (`2–5` random floors per contract, `0–2` subterranean `G-1`/`G-2` levels, starting at `G0`), with Tier 1 favoring scrap (`40%`) and Tier 3 favoring lethal hostiles (`60%`, `2×` bounty).
- **4 Random Mission Objectives:** Missions now roll **Apex Boss Fight**, **Extraction Beacon** (`+40G`), **Survivor Rescue** (`+50G`), or **Supply Cache** (`Gear + Medkit + 25G`).
- **Cross-Room Walking, Physical Elevator & Centered Camera:** Replaced room teleportation with `Curves.linear` walking, blocked diagonal multi-tap cuts, added an `80px` lift car riding between floors (`900ms`/floor, silenced shaft banter), and center-aligned rooms (`1.25×–1.55×` zoom) so both neighbors peek in.
- **5-Part Modular Rigs, Archetype Deaths & Scout Tints:** Sliced `hero.png` and `enemy.png` into 5-part animated rigs with idle breathing, stride, hit flinch, per-scout uniform tints, and 5-part collapse animations with archetype spark/dust bursts (`BOSS CACHE` drops).
- **Loot Anchoring, Auto-Equip & Landscape Backpack:** Fixed adjacent room loot piles flipping horizontally on entry, extended superior gear auto-equipping to locked safes and supply caches, widened `EventModal` (`380px`) with scaled button labels, and expanded `BackpackSheet` (`88%` height, 4-column grid).

---

## [0.0.7] - 30-11-2026

- **Fallout-Style CRT & Landscape Overhaul:** Added global `CrtOverlay` scanlines/vignette and converted the app to Landscape (`860×420` Chrome frame, 2-column `OverseerScreen`, 2-column `SELECT SCOUT TO DEPLOY`, 5-column grids, and compact `38px` `BunkerAppBar`).
- **Quest Board & Haunted Home:** Replaced inline mission cards with a full-screen **Quest Board** featuring loot-focus tags and **Haunted Home** (**Burial Cloth** drops).
- **Full-Screen Infiltration HUD:** Replaced permanent top/bottom bars with floating corner pills (`← SCOUT • C • K`, `BACKPACK`, conditional `MED` / `EXTRACT`), `360×190` rooms, and auto-follow zoom.
- **3-Bed Medbay, Scarce Medkits & Permadeath:** Removed free deployment Medkits, opened the 3-bed Medbay from Day 1 (`MEDKIT SYNTHESIZER [OFFLINE]`), added `INJURED` (`2R`) / `SICK` (`1R`) recovery, mystery scrap-cooking shots (`60%` Heal / `25%` Poison / `15%` Fatal), `Burial Cloth` disposal, and **Vault Intern** anti-softlock fallback.
- **Per-Character Stats, Balance & Idle Banter:** Tracked Level, Runs, and Kills per scout; tuned Tier 1–3 hostiles (`22–52 HP`, `5–19 DMG`) and Apex Bosses (`75–85 HP`, `15–24 DMG`); auto-cleared dialogue after `4s`; and added `60s` idle 4th-wall banter.

---

## [0.0.6] - 27-11-2026

- **Vault Command Center, Multi-Scout Roster & Codexes:** Redesigned `OverseerScreen` with a 2×2 hub (`CHARACTERS`, `WEAPONS`, `CHALLENGES`, `MEDBAY`) and 5 starters (**Vance**, **Shina**, **Drifter**, **Sentry Bot**, unlockable **Alley Cat**), plus `WeaponsScreen` and `ChallengesScreen`.
- **Auto-Follow Camera & Wasteland Rations:** Added smooth camera tracking across rooms/floors and out-of-combat rations (*Purified Water*, *Canned Dog Food*, *Rad-Radish*, *Dirty Water*, *Spoiled Canned Meat*) with one-tap backpack auto-equip.
- **Call-and-Response Banter & Indoor Lore:** Sequential enemy→scout banter (`2.0s` → `1.4s`) without a 3-round cap, faction-matched taunts (animals, ghouls, robots, *Borderlands*-style bosses), and room-type ambient lore.

---

## [0.0.5] - 25-11-2026

- **Bunker ↔ Expedition Loop & Contracts:** Added 3-tier contracts (**Abandoned Clinic**, **Industrial Depot**, **Black-Site Bunker**), live loadout deployment, Boss/Airlock extraction banking Caps/supplies/Medkits, and loot loss on flatline.
- **Visual Backpack & Stealthboy Bypass:** Added `BackpackSheet` with equipped gear cards and an in-room **STEALTH** button to bypass non-boss hostiles.
- **Room Events & Apex Boss Placement:** Seeded **Floor Safes** (Master Keys or risky prying), **Medical Cabinets** (Medkits + crafting reagents), and **Tripwire Traps**; placed the Apex Boss furthest from the top-floor elevator with a `⚠ APEX THREAT DETECTED ⚠` alert.

---

## [0.0.4] - 25-11-2026

- **In-Room Combat HUD & Popups:** Added overhead HP bars, extended floating damage/block/heal popups (`850ms`), removed redundant turn-banner clutter, and added first-person scout banter with `EMPTY JUNK` scrap alerts.
- **Unified Rarity & Liquidation:** Standardized tier rarity colors and Armory Stash sell-value previews (`1` Cap minimum).

---

## [0.0.3] - 24-11-2026

- **Three-Stage Death Cadence & Emergency Triage:** Added `0.5s` 0-HP freeze → `1.0s` knockdown → `[SCRAP PILE]` dissolution, and gated Emergency Medkits behind `≤ 25%` HP.
- **Bunker Meta-Layer:** Integrated `OverseerScreen`, `MarketScreen`, `StashScreen` (50 slots), `FacilityScreen` (10K Caps Medbay + Medkit synthesis), offline item/character sprites, and static bestiary/lore databases.

---

## [0.0.2] - 23-11-2026

- **Combat Cadence & Facing:** Added `1.0s` pre-strike turn anticipation, `12–15px` enemy aggro step, dynamic 1v1 facing based on entry direction, and cleared-room backtracking + elevator return traversal.

---

## [0.0.1] - 23-11-2026

- **Procedural 2D Building Crawler:** Launched multi-floor cutaway facility generator with fog of war, `InteractiveViewer` pan/zoom, rickety elevator shaft, auto-battler with hit shake/flash/DR armor, direct scrap-pile scavenging, and 4-tier bestiary (*Featherless Turkey*, *Pre-War Battlemech*, *Irradiated Behemoth*).
