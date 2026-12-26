# OVERLORD 2 // Changelog

Notable player-facing changes for **Overlord 2**. Versioning: `0.2.x` · Dates: `DD-MM-YYYY`.
Format: `ADDED` · `FIXED` (includes changes) · `REMOVED`.

---

## [Unreleased]

### ADDED
- **7-challenge feat unlock ladder:** start with **Vance** (legacy saves keep scouts you've already run) and unlock **Shina** (`≤25% HP` extract), **Drifter** (`5` door breaches), **Sentry Bot** (`5` `POWER STRIKE`s), **Alley Cat** (`15` rats), **Buffout** open-scrap drops (cure `1` addiction in Medbay), **Nail-Studded Bat**, and **Plasma Torch**.
- **Fake Rescue Ambush:** untying a survivor has a **`20%`** chance (`35%` on **Trader** missions) to turn into an ambush fight (`+25` bonus bounty; extraction stays locked until cleared).
- **Rigged Trader Mission Crate:** hourly mystery contract reward is now a `25/25/25/25` scam roll (`2× Stimpak`, `1× Stimpak`, `1 Cap`, or `-10 HP` blast clamped to `1 HP`).

### FIXED
- Rebalanced **`ABANDONED CLINIC` (`EASY`)** for livelier runs (`55%` hostiles / `30%` scrap, fewer empty hallways) and gated rare chem drops (`Stimpak`, `Vodka`, `Psycho`, `Recon`, `Buffout`) by difficulty (`12%` `EASY`, `35%` `MEDIUM`, `55%` `HARD`/`DEATH`).
- Removed leftover `Burial Cloth` copy from **`HAUNTED HOME`**.
- Moved the tappable **`POWER STRIKE`** prompt directly above the active enemy's HP bar (no longer sits beside `BACKPACK`).
- Fixed defeated enemies arcing out of the room on death — bodies now collapse in place on the floor rail where the scrap pile spawns.
- Slowed room-to-room walking (`1.8s → 2.4s`/room, steady pace on multi-room backtracks) and gave **Sentry Bot** a heavier, slower stride.

---

## [0.2.0] - 25-12-2026

### ADDED
- **`Optic Recon Vial`** (wasteland-only eye-burner): 1-time shadow-peek into the next unexplored or locked room (keeps lock icon on locked doors). Drink it facing a cleared wall and it's wasted.
- Cross-room hidden **`POWER STRIKE`**: silently charges over a random `5–8` hits, stays armed until you tap it (even into a Boss fight), and unleashes **`2.0×–3.5×`** damage before re-rolling.
- **`BACKPACK` Tap-to-Inspect:** food, Stimpaks, Psycho, Vodka, and Optic Recon Vials now show item clues/warnings with **`SKIP`** vs use buttons before you swallow industrial regret.
- 2-tab **`TRADER`** with boxed CRT toggle buttons (`MARKET`: 7 essentials with pixel icons incl. `Lockpick 20C` & `Stimpak 50C`; `GAMBLE • MISSION` / red `GAMBLE • RESCUE!`: sealed mystery cards with smooth 3D flip reveal, custom scalloped Vault bottle-cap dud icons, `10→20→30→40→50C` escalating board, **`BOARD CLEARED`** state, live reset timer, inline feedback strip, `Vault Intern` deploy warning, hourly mission/rescue, `99,999C` cap, overflow-to-Caps conversion).
- Live **`SQUAD STATUS`** HP bars under the Overseer header (with **`CAPS`** + clickable **`CHALLENGES`** badges) and a new visual 3-bed **`MEDBAY`** (`X/3 IN CARE`) with `1.4s` animated **`INJECT STIMPAK`** and **`DE-ADDICTION KIT`** (`Buffout`) progress bars.
- Persistent scout HP across runs (`+35%` rest healing per run), system Back-button quit confirmation during missions, screen wake-lock on Android, custom **Vault 42** pixel-art launcher icon with dark CRT splash screen, underground cage lamps with warm halos on `G-1`/`G-2`, **`ARMORY CODEX`** (`WEAPONS | ARMOR`), and **`CHARACTERS`** (`SCOUTS | ENEMIES`).

### FIXED
- Reorganized the 2×2 hub to **`CHARACTERS` · `ARMORY` · `MEDBAY` · `TRADER`** (moved **`CHALLENGES`** next to **`CAPS`**); trimmed Deploy right pane (dropped bio line, collapsed supplies into one compact row) and trimmed redundant **`TRADER`** header text.
- Fixed flatlined scouts reporting full HP while **`INJURED`** (now `0/maxHP`, recovering across runs), bruised scouts showing full HP in **`CHARACTERS`**, **`MISSION`**, and **`TRADER`** pickers, and missing **Alley Cat** claw icon; color-coded food/chem outcomes in **`BACKPACK`** (`red` negative, `green` positive) and renamed ambiguous `3R` room timers to **`3 RM`**.
- Upgraded **Shina** starter weapon (`Scrap Nailgun`, `9–14 DMG`) and **Drifter** starter armor (`Reinforced Leather`, `4–7 DR`); added hidden rarity-weighted enemy spawning, difficulty HP/DMG scaling (`EASY` `0.75×/0.80×` non-boss & `0.85×` boss, `HARD` `1.10×`, `DEATH` `1.20×`), smoothed *Haunted Home* Ghoul ramp (`0%→15%→45%`), and fresh loot rolls on hourly **Trader** missions.
- Stripped the floor hint from Trader rescue banners so rescues stay blind like every other contract.
- Tightened loot piles (`22%` base hit rate, `20%` weapon / `12%` armor / `30%` food / `38%` consumable), **Trader** `GAMBLE` odds (`40%` item / `60%` `2–8C` dud), **Drifter** trait (`+10% Loot Chance`), and **Med Cabinets** (`Stimpak` + `Buffout`/`Psycho`/`Vodka`).
- Centered Chrome web runs in an `860×420` phone-landscape frame; resized **Mutated Rat** (`56×29`) and **Alley Cat** (`45×48`); lifted **Security Drone** HP bar/nameplate; capped `EASY` to max `1` bonus door; and upgraded human banter with deadpan comedy.

### REMOVED
- **Workshop**, the old AI Medkit Synthesizer (Overseer sold it to pay the bills—replaced by a 3-bed rickety OPD **`MEDBAY`**), `Scrap` currency, leftover `SYRINGES`/crafting-material drops, and `Burial Cloth` drops. Everything now comes from buy, gamble, or find.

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
