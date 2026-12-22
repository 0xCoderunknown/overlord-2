# OVERLORD 2 // Changelog

Notable player-facing changes for **Overlord 2**. Versioning: `0.1.x` · Dates: `DD-MM-YYYY`.
Format: `ADDED` · `FIXED` (includes changes) · `REMOVED`.

---

## [Unreleased]

### ADDED
- 2-tab **`TRADER`** (`MARKET`: 7 essentials with pixel icons incl. `Lockpick 20C` & `Stimpak 50C`; `GAMBLE`: sealed mystery cards with 2.5-turn 3D flip reveal, rarity flashes, `10→20→30→40→50C` escalating board resetting hourly or per run, hourly mission/rescue, `99,999C` cap, overflow-to-Caps conversion).
- Live **`SQUAD STATUS`** HP-bar readout under the Overseer header (with **`CAPS`** + clickable **`CHALLENGES`** badges) and new visual 3-bed **`MEDBAY`** tile (`X/3 IN CARE`) showing scouts below 100% HP/`injured`/`sick`/`addicted` with `1.4s` animated **`INJECT STIMPAK`** and **`DE-ADDICTION KIT`** (`Buffout`) progress bars.
- Persistent scout HP (`savedHp`, `+35%` rest healing per run), system Back-button quit confirmation during missions, `FLAG_KEEP_SCREEN_ON` on Android, underground cage lamps with warm `RadialGradient` halos on `G-1`/`G-2`, **`ARMORY CODEX`** (`WEAPONS | ARMOR`), and **`CHARACTERS`** (`SCOUTS | ENEMIES`).

### FIXED
- Updated the 2×2 hub to **`CHARACTERS` · `ARMORY` · `MEDBAY` · `TRADER`** (moved **`CHALLENGES`** next to **`CAPS`**); trimmed Deploy right pane (dropped bio line, collapsed `STIM`/`PSY`/`VOD`/`KEY`/`PICK` into one compact row) and trimmed redundant **`TRADER`** header text.
- Fixed flatlined scouts showing full HP while **`INJURED`** (now `0/maxHp` ramping proportionally per recovery run via `displayHp()`) and fixed bruised scouts showing full HP in **`CHARACTERS`**, **`MISSION`**, and **`TRADER`** pickers; highlighted food/chem outcomes in **`BACKPACK`** (`red` negative, `green` positive).
- Updated **Shina** starter weapon (`Scrap Nailgun`, `9–14 DMG`) and **Drifter** starter armor (`Reinforced Leather`, `4–7 DR`); added internal rarity-weighted enemy tier spawning and randomized loot (`lootRandom`) on hourly seeded **Trader** missions.
- Tightened loot piles (`22%` base hit rate, `20%` weapon / `12%` armor / `30%` food / `38%` consumable), **Trader** `GAMBLE` odds (`40%` item / `60%` `2–8C` dud), **Drifter** trait (`+10% Loot Chance`), and **Med Cabinets** (`Stimpak` + `Buffout`/`Psycho`/`Vodka`).
- Locked Chrome web runs to the centered `860×420` phone-landscape frame; resized **Mutated Rat** (`56×29`) and **Alley Cat** (`45×48`); lifted **Security Drone** HP bar/nameplate; scaled `EASY` non-boss HP to `0.75×` (max `1` bonus door); and upgraded human banter with deadpan comedy.

### REMOVED
- **Workshop**, old crafting/synthesizer **Medbay** (replaced by the new visual 3-bed **`MEDBAY`** tile), `Scrap` currency, leftover `SYRINGES`/crafting-material drops, and `Burial Cloth` drops — everything now comes from buy, gamble, or find.

---

## [0.1.2] - 22-12-2026

### ADDED
- **Field Trader** (`150C` Stimpak, escalating `15→30→60C…` health gamble, `1 Stimpak → Mystery Weapon`) and Vault **Shady Trader** hourly seeded mission + same-hour **Rescue** run (auto-recovers to Medbay on rollover).
- Early-exit rule from Entrance keeping `Caps` + unused brought-in supplies (forfeiting scavenged loot).

### FIXED
- Guaranteed `Locked Safe` or `Med Cabinet` payoffs behind every locked bonus door (never locking away a `Field Trader`).
- Simplified **Medbay Synthesizer** (`10 Scrap` → `2× Stimpak`) onto universal `Scrap`.

---

## [0.1.1] - 21-12-2026

### ADDED
- Universal `Scrap`, `Makeshift Lockpick` (`60%`), `2`-slot `KEY`/`PICK` Tool Belt (`0`-default, banked on extract), 3-tier **Locked Safe** breaching (`Key 100%`, `Lockpick 60%`, `PRY 35%`), and optional **Locked Bonus Doors** with `BREACH` prompts.
- `10 kVA Cattle Prod` starter for Sentry Bot (poke + cyan zap VFX), `CRIT!`/`PEST!`/`DODGE!`/`ROBOT IMMUNE` popups, milestone-gated `MEDIUM`/`HARD`/`DEATH` contracts, unarmed enemy lunges, per-weapon motion profiles, and guaranteed minimum loot/sustain rooms.

### FIXED
- Backpack Stimpaks heal `50% max HP` anytime below full and auto-clear the `≤25%` emergency prompt; Apex Boss aura softened to an intro-only glow.
- Fixed all-basement objective overwrite, Medbay double-unlock/free-craft/infinite-claim exploits, dead scouts moving/healing, `STIM +50%` labels, safe/cache basement depth & `Plasma Torch` unlock gating, `ConsumableEffect` Vault round-trips, abandon-mission warnings, and compact-screen overflows.
- Shrunk and elevated **Security Drone** (`42×44`) and expanded low-HP banter into non-repeating per-fight pools.

### REMOVED
- Empty-room walk-in traps (traps only trigger on world scrap piles, locked safes, and failed door pries) and free starting Master Key.

---

## [0.1.0] - 20-12-2026

### ADDED
- **Core Crawler & World:** Procedural multi-floor cutaway building (`G-2`–`G+3`, `2–5` floors, `0–2` basements from `G0`), fog of war, physical elevator car, auto-follow zoom (`1.25×–1.55×`), cleared-room backtracking, and 4 random objectives (**Apex Boss**, **Extraction Beacon**, **Survivor Rescue**, **Supply Cache**).
- **Combat, Banter & Sprites:** Auto-battler with DR armor, `1.0s` pre-strike telegraph, aggro step, articulated walk & collapse rigs, custom pixel-art sprites for all scouts, enemies, bosses, props, and 7 dark cutaway room backdrops, modular held weapons with aligned muzzle/slash/thrust VFX, `1.2×` boss scale, scout-aware sequential banter (incl. binary/hex/assembly robot channel & *I, Robot*/CAPTCHA jokes), and `60s` idle 4th-wall quips.
- **Bunker, Roster & Economy:** Landscape CRT-styled Vault Command Center (`Characters`, `Weapons`, `Challenges`, `Medbay`), 5 starters (**Vance**, **Shina**, **Drifter**, **Sentry Bot**, unlockable **Alley Cat**) with passive traits and per-scout stats, 2×2 **Quest Board** (`EASY` / `MEDIUM` / `HARD` / `DEATH`, incl. *Haunted Home*), 5-slot loadout, 2-pane `BackpackSheet` (`25`-item stash cap), `Stealthboy`, `Floor Safes`, `Med Cabinets`, `Tripwires`, `Psycho`/`Vodka` + `Buffout`, `3`-bed Medbay with mystery cooking & `Vault Intern` fallback, and offline `SharedPreferences` save persistence.

*(Consolidated pre-`0.1.0` milestones `0.0.1`–`0.0.9` into `0.1.0`.)*
