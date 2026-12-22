# OVERLORD 2 // Changelog

Notable player-facing changes for **Overlord 2**. Versioning: `0.1.x` · Dates: `DD-MM-YYYY`.

---

## [Unreleased]

- **Persistent Scout HP & Infirmary Healing:** Scouts now extract with their remaining HP persisted (`savedHp`) and passively heal `+35% max HP` per run while resting (Medbay Stimpaks restore full HP immediately).
- **Underground Lighting, Armory Codex & Trader Split:** Added hanging cage lamps with warm `RadialGradient` halos and shadowed corners on basement floors (`G-1`/`G-2`), lifted **Security Drone** HP bars/nameplates with hover, upgraded `WEAPONS` to **`ARMORY CODEX`** (`WEAPONS | ARMOR` tabs), and gave **`SHADY TRADER`** its own dedicated screen linked under `QUEST BOARD` (with `RESCUE ACTIVE` indicator).
- **Mystery Shelf Rebalance & `EASY` Tuning:** Rebalanced `40C` mystery slots (`40%` refund, `25%` Lockpick, `25%` rare, `10%` Stimpak) with animated rarity reveals (`★ JACKPOT`, `RARE`, `SUPPLY`, `DUD`), added a Master Key hint to locked safes, scaled `EASY` non-boss enemy HP to `0.75×`, and capped `EASY` to at most `1` locked bonus door.
- **Hub Cleanup, Enemy Roster & Deadpan Banter:** Promoted **`SHADY TRADER`** directly into the Overseer 2×2 hub (replacing the `MEDBAY` tile), stripped the leftover Trader tab from **`WORKSHOP`** so it is a pure Scrap crafting bench, added **`SCOUTS | ENEMIES`** tabs to **`CHARACTERS`** (with stats & descriptions for every enemy and Apex Boss), and upgraded human combat banter with deadpan comedy replies.

---

## [0.1.2] - 22-12-2026

- **Shady Trader (Wasteland & Vault), Hourly Mission & Scout Rescue:** Added the rare in-mission **Field Trader** (`150C` Stimpak markup, escalating `15C → 30C → 60C…` health gamble for Stimpak/Dog Food/nothing, and `1 Stimpak → Mystery Weapon` barter) plus the Vault **Shady Trader** tab (`100C` fixed Stimpak, 5 hourly `40C` tap-to-reveal mystery slots with no weapons, and a seeded **Hourly Trader Mission** paying `2× Stimpak`, `150C`, or `Mystery HP Kit` on top of run loot). Flatlining on the hourly mission turns it into a same-hour **Rescue + Objective** run in the exact same building; unrescued scouts automatically limp back to Medbay recovery on hour rollover.
- **Early-Exit Rule, Scrap-Only Crafting & Guaranteed Locked Payoffs:** Early retreat from the Entrance keeps `Caps` + unused brought-in supplies while forfeiting scavenged physical loot; simplified **Workshop** & **Medbay Synthesizer** (`10 Scrap` → `2× Stimpak`) onto universal `Scrap`; guaranteed `Locked Safe` or `Med Cabinet` payoffs behind every locked bonus door (never locking away a `Field Trader`).

---

## [0.1.1] - 21-12-2026

- **Scrap Economy, Workshop, Lockpicks & Locked Doors:** Added universal `Scrap` (persisted + earned from extracted gear), `Makeshift Lockpick` (`60%`), a dedicated **Workshop & Vendor** room in the Overseer 2×2 hub (`CHALLENGES` moved to a clickable header badge beside `CAPS`/`SCRAP`; buy with Caps or craft with Scrap/materials), a `2`-slot `KEY`/`PICK` Tool Belt on deploy (`0`-default, banked on extraction; no more free starting key), 3-tier **Locked Safe** breaching (`Master Key 100%`, `Lockpick 60%`, `PRY 35%` risking traps or spoiled loot), and rare **Locked Bonus Doors** on optional dead-end rooms.
- **10 kVA Cattle Prod, Stimpak & Boss Aura Fixes:** Turned Sentry Bot's starter into the `10 kVA Cattle Prod` (forward poke + cyan zap flash), made backpack Stimpaks heal `50% max HP` anytime below full (guarded at `100%`, auto-clearing the `≤25%` emergency prompt), and changed the Apex Boss aura to a soft radial glow shown only during the intro announcement.
- **Objective Spawning, Locked Doors & Stability Fixes:** Fixed all-basement buildings (`G0` + `G-1`) overwriting the Apex Boss/objective with the `ENTRANCE`, made adjacent **Locked Bonus Doors** tappable with a `BREACH` prompt, blocked Medbay double-unlock/free-craft/infinite-claim exploits and gated debug buttons, prevented dead scouts from self-healing or moving, aligned safe/cache loot with basement depth and unlocks (including gating `Plasma Torch` behind `APEX SURVIVOR`), fixed `STIM +50%` HUD/item labels, unified Vault stash lookups onto `GameDatabase`, preserved all `ConsumableEffect` types across Vault round-trips, expanded abandon-mission warnings to cover all loot/gold/tools, and hardened compact-screen layouts against overflow.
- **Combat Feel, Progression Gates, Traps & Workshop Redo:** Removed empty-room walk-in traps (traps only trigger on world scrap piles, locked safes, and failed door pries), expanded low-HP banter into non-repeating per-fight pools, shrunk and elevated **Security Drone** (`42×44`), added `CRIT!`/`PEST!`/`DODGE!`/`ROBOT IMMUNE` trait feedback popups, gated `MEDIUM`/`HARD`/`DEATH` contracts behind milestones, added unarmed enemy lunge attacks, per-weapon motion profiles, and archetype-specific death collapses, redesigned **Market & Workshop** into clean `MARKET • CAPS` / `WORKSHOP • SCRAP` tabs with icons and full material names, and guaranteed minimum loot/sustain rooms per mission.

---

## [0.1.0] - 20-12-2026

- **Custom Props, Events, Melee Weapons & Modular Raider:** Replaced all in-room Material icons with 7 custom pixel-art sprites (`Scrap Pile`, `Boss Cache`, `Locked Safe`, `Med Cabinet`, `Extraction Beacon`, `Rescue Survivor`, `Supply Cache`), upgraded `Raider Enforcer` to a modular unarmed body carrying a shotgun, added dedicated `Nail-Studded Bat`, `Heavy Lead Pipe`, and `Car Battery Arc Prod` sprites, and tied scrap-room tripwires directly to searching the pile with a combined trap + loot/empty message.
- **Scout Traits, Haunted Pool & Difficulty Ladder:** Added passive traits per scout (`Vance` crit, `Shina` dodge, `Drifter` scrap luck, `Sentry Bot` sickness immunity, `Alley Cat` `+30%` vs rats/hounds), a `0 STIMPAKS PACKED` pre-launch warning, eerie beast/ghoul-only *Haunted Home* spawns, and an `EASY` (`1×`) / `MEDIUM` (`1×`) / `HARD` (`2×`) / `DEATH` (`3×`) Quest Board.
- **Banter Overhaul & Robot Channel:** Non-verbal rats/hounds, guttural ghouls, deadpan kung-fu turkey, distinct `Alley Cat` / `Sentry Bot` voices (plus a secret binary/hex/assembly channel for `Sentry Bot` vs robots and *I, Robot*/CAPTCHA jokes), weapon-neutral human replies, 2-line banter pills, and `Feral Ghoul Pack` → `Feral Ghoul`.
- **Economy & Loot Fixes:** Fixed free infinite Psycho at `0` stock, wired slain-enemy drops to respect unlocks, *Haunted Home* `Burial Cloth`, and `EASY` tier caps, aligned basement loot tiers with enemy depth, raised consumable drops (`15%` → `25%`), and buffed risky food heals (`Dog Food +12`, `Rad-Radish +18`, `Dirty Water +16`, `Spoiled Meat +25 HP`).
- **Room Backdrops, Grounding & VFX:** Added 7 dark cutaway backdrops with clipped hazard stripes and rail highlights, aligned attack VFX to real weapon/claw/jaw anchors, grounded sprites over contact shadows by moving `NAME (HP)` above HP bars, widened nameplates (`132px`), and fixed symmetric slots + matching scout avatars.
- **Walk Speed & Deploy Layout:** Locked walking speed to room distance across all directions, defaulted pre-run `STIM`/`PSY`/`VOD` counts to `0` (also shown in portrait), and fixed the compact-landscape deploy dossier overflow.

---

## [0.0.9] - 19-12-2026

- **Walk Rig & Scrapper Fix:** Articulated swinging-leg walking for scouts and `Desperate Scrapper`; fixed `Desperate Scrapper` displaying/speaking as a `Mutated Rat` and counting toward `Alley Cat`'s rat-kill unlock; active scout name shown in banter replies.
- **Custom Sprites & Modular Weapons:** Pixel-art sprites for all enemies, bosses, and scouts, 5 unarmed humanoid bodies, and 7 side-view held weapons wired to hands and cards; melee wind-up/cleave slash arcs, gun kickback/muzzle flashes, and `1.2×` scale + red aura on bosses.
- **Survival Economy & Chems:** Contract stars, 5-slot pre-run loadout (`Stimpak`, `Psycho`, `Vodka`), `25`-item stash cap, run-only rations, 3-room `Psycho`/`Vodka` buffs with addiction risk, `Buffout` cure, and Cook-to-Discover mystery mixes.
- **Quest Board, Save & HUD:** Zero-scroll 2×2 Quest Board, auto-skip unavailable scouts, delayed boss intro alerts, top-right `OBJ` + floor pill, offline save persistence, pixel item icons, and half-speed movement pacing.
- **Backpack Overhaul:** 2-pane landscape layout, stacked consumables, protected crafting materials & active Psycho, pocketed Key/Stealthboy banking, live vitals, and `BELT` / `POCKET` / `INJECT` / `EAT` badges.

---

## [0.0.8] - 14-12-2026

- **Random Depth & Basements (`G-2`–`G+3`):** `2–5` random floors with `0–2` underground levels starting at `G0`; 4 random objectives (**Apex Boss**, **Extraction Beacon**, **Survivor Rescue**, **Supply Cache**).
- **Walking, Elevator & Camera:** Smooth cross-room walking, physical elevator car (`G0`↔floors), and center-aligned zoom (`1.25×–1.55×`).
- **Modular Rigs & Loot Polish:** Animated articulated collapse deaths with archetype sparks (`BOSS CACHE`), fixed loot flipping, auto-equip on safes/caches, and wider `EventModal`.

---

## [0.0.7] - 30-11-2026

- **CRT & Landscape Overhaul:** Global scanline/vignette overlay, landscape layout, floating corner HUD pills, full-screen **Quest Board**, and **Haunted Home** (`Burial Cloth` drops).
- **3-Bed Medbay & Permadeath:** Scarce Medkits, `INJURED`/`SICK` recovery beds, risky mystery scrap-cooking, `Burial Cloth` disposal, and **Vault Intern** anti-softlock fallback.
- **Scout Stats & Balance:** Per-scout Level/Runs/Kills, tuned enemy/boss HP & DMG, `4s` dialogue auto-clear, and `60s` idle 4th-wall banter.

---

## [0.0.6] - 27-11-2026

- **Vault Command Center & Roster:** 2×2 hub (`Characters`, `Weapons`, `Challenges`, `Medbay`), 5 starters (**Vance**, **Shina**, **Drifter**, **Sentry Bot**, unlockable **Alley Cat**), auto-follow camera, wasteland rations, sequential faction banter, and room-type ambient lore.

---

## [0.0.5] - 25-11-2026

- **Bunker ↔ Expedition Loop:** Tiered contracts, extraction banking, loot loss on flatline, visual **Backpack**, **Stealthboy** room bypass, **Floor Safes**, **Med Cabinets**, **Tripwires**, and top-floor **Apex Boss** placement.

---

## [0.0.4] - 25-11-2026

- **In-Room Combat HUD:** Overhead HP bars, floating damage/block/heal popups, `EMPTY JUNK` scrap alerts, unified rarity colors, and stash sell-value previews.

---

## [0.0.3] - 24-11-2026

- **Death Cadence & Bunker Layer:** `0.5s` freeze → `1.0s` knockdown → `[SCRAP PILE]`, `≤ 25%` HP emergency Medkit lock, Overseer/Market/Stash/Medbay screens, and offline sprites.

---

## [0.0.2] - 23-11-2026

- **Combat Feel & Navigation:** `1.0s` pre-strike telegraph, enemy aggro step, entry-based 1v1 facing, and cleared-room backtracking + elevator return.

---

## [0.0.1] - 23-11-2026

- **Initial Playable Crawler:** Procedural multi-floor cutaway building, fog of war, elevator shaft, auto-battler with DR armor, direct scrap-pile scavenging, and 4-tier bestiary (*Featherless Turkey*, *Pre-War Battlemech*, *Irradiated Behemoth*).
