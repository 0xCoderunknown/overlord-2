# OVERLORD 2 // Game Design Blueprint

> **DOCUMENT ID:** `OV2-GDD-001`  
> **DATE:** 16-12-2026  
> **STATUS:** ACTIVE DEVELOPMENT (LANDSCAPE ANDROID & CHROME WEB)

---

## 🏢 1. High-Level Concept

**Overlord 2** is a **Landscape 2D Side-Cutaway Building Dungeon Crawler**, fusing the quest loop of *Fallout Shelter* with the 2D pixel aesthetic and room progression of *Dead Cells*.

* **Premise ("Broke Overseer"):** The Overseer blew the budget on the sequel, so Vault 42 has no fancy armory or free Medkit handouts—scouts deploy with makeshift junk, eat questionable wasteland rations to survive, and risk back-alley Medbay injections between runs.
* **Landscape Presentation:** Fullscreen landscape on wide desktop/Chrome (with `860×420` fallback for narrow windows) and landscape Android orientation, using `BuildingViewport` (`360×190` rooms, `368×198` strides in `BuildingLayoutMetrics`, center-aligned `1.25×–1.55×` zoom) and floating corner pills (`ExpeditionOverlayHud`) so the active room and both adjacent rooms are visible and tappable side-by-side.

```
   ┌───────────┬─────────┬──────────┬────────┐  [G+1 / OBJECTIVE]
   │ [★ BOSS ★]│  Room   │  Room    │ [ELEV] │
   ├───────────┼─────────┼──────────┼────────┤  [G0: ENTRANCE]
   │[▶ ENTRANCE]│[OUTLINE]│ [HIDDEN] │ [ELEV] │
   ├───────────┼─────────┼──────────┼────────┤  [G-1: BASEMENT]
   │   Room    │  Room   │  Room    │ [ELEV] │
   └───────────┴─────────┴──────────┴────────┘
```

---

## 🔁 2. Core Exploration & Bunker Loop

1. **Quest Board & Scout Selection**:
   - `OverseerScreen` (2-column landscape Command Deck) opens `MissionScreen` (**Quest Board**) to pick a location (`Abandoned Clinic`, `Industrial Depot`, `Haunted Home`, `Black-Site Bunker`), then pick an available scout and drop into `G0`'s Entrance.
   - **Building Scale:** `2–5` random floors × `4` rooms per floor (`8–20` rooms, mixing `0–2` subterranean `G-1`/`G-2` floors with above-ground levels) decoupled from contract difficulty.
   - **Default-Gear & 5-Slot Pre-Run Loadout:** Scouts deploy with their default weapon & armor, plus up to **5 packed supplies** chosen before launch across **Stimpak**, **Psycho**, and **Vodka** from Vault stock (capped at `25` per item in Vault). Packed items are deducted immediately on launch—lost if you quit or flatline, returned if unused on extraction.
   - **T1–T4 Star Progression:** Missions show `★`–`★★★★` ratings. T1–T2 are beginner-friendly and survivable without Stimpaks; T3–T4 require real supply preparation.
2. **Room Encounters, Chems & Scarce Survival**:
   - **Primary Objective & Push-Your-Luck Extraction:** Each mission spawns 1 of 4 random objectives (*Apex Boss*, *Extraction Beacon*, *Survivor Rescue*, or *Supply Cache*). Completing it lets you extract safely—or push deeper for extra kills and salvage, risking flatlining (`0%` loot banked).
   - **Psycho & Vodka (3-Room Buffs + Addiction):**
     - **Psycho:** Grants a pulsing glow aura and **`+30%` damage** for the next **3 room transitions** (including empty backtracking rooms), with a random non-zero chance of **Addiction** (`-10%` damage in-run and persisted on return).
     - **Vodka:** Grants **`+30%` immunity** (`-30%` incoming enemy damage + blocks food sickness) for the next **3 room transitions**, with a random non-zero chance of **Addiction** (`+10%` incoming damage).
   - **Run-Only Food vs. Extracted Supplies:** Rations (*Dog Food*, *Rad-Radish*, etc.) are consumed in-mission only and are never banked on extraction. Only Caps, Crafting Materials, **Stimpaks**, **Psycho**, **Buffout**, and **Vodka** extract into Vault stock (hard cap `25` each).
   - **Hostiles & Drops:** 1v1 auto-battler with `1.0s` pre-strike cadence, sequential two-way banter (`BanterEngine`), 5-part modular collapse, and searchable scrap piles (superior weapons/armor auto-equip; empty junk shows a quip). Dialogue lines auto-clear after `4s`, and `60s` of idle time triggers 4th-wall banter.
   - **Prying vs. Keys:** Using a **Master Key** opens safes cleanly (`0%` trap risk). **Prying open** rolls a flat `50%` success vs `4–7` snap-back damage.
   - **Scarce Medkits & Rations:** Eating sketchy wasteland rations (*Rad-Radish*, *Dirty Water*, *Spoiled Canned Meat*) can trigger food poisoning (`caughtSickness`).
   - **Events & Lore:** Empty rooms seed indoor lore plus interactive Floor Safes, Medical Cabinets, and Tripwire Traps (`EventModal`).
3. **5-Part Modular Rig (*Dead Cells*-Inspired Movement)**:
   - Smooth floor-slab walk transitions and a **5-part modular rig** (`2 legs`, `1 body`, `1 head`, `1 weapon arm`) animated via `Transform.rotate` and `Transform.translate`.
4. **3-Bed Medbay, Buffout, Cook-to-Discover & Permadeath**:
   - **Post-Run Recovery:** Flatlining benches a scout as `INJURED` (`2` runs); ration sickness benches them as `SICK` (`1` run); chem addiction benches them as `ADDICTED` (`2` runs), occupying 1 of **3 Medbay beds** (`maxMedbayBeds = 3`). Completing a run with another scout ticks down recovery by `1`.
   - **Instant Triage (`Stimpak` / `Buffout`) vs. Cook-to-Discover Mixes:** Spend `1` **Stimpak** to cure `INJURED`/`SICK`, or `1` **Buffout** to instantly cure **Addiction**. Alternatively, cook scavenged materials into named **Mystery Mixes** (*Ceramic Mix*, *Amber Vial*, *Sludge Shot*)—injecting reveals what the mix actually does, and any witnessed side effects/risks are permanently appended to that mix's description.
   - **Corpse Disposal (`Burial Cloth`):** Dead scouts permanently lock their Medbay bed until wrapped with `1 Burial Cloth` (looted in **Haunted Home**).
   - **Anti-Softlock:** If every unlocked scout is dead or recovering, an expendable **Vault Intern** (`70 HP`) deploys so the player is never stuck.

---

## 💰 3. Progression, Locations & Stats

- **Per-Character Progression (`CharacterStats`)**:
  - Each scout tracks **Runs**, **Kills**, **Level** (`1 + kills ~/ 5`), and **Condition** (`healthy`, `injured`, `sick`, `dead`) independently. Extracting banks Caps, consumables, and unused Medkits; flatlining banks `0%` loot.
- **Locations & Purpose** (all `2–5` random floors):
  - `ABANDONED CLINIC` (Tier 1, `30%` hostiles / `40%` scrap) — Medbay scrap & syringes.
  - `INDUSTRIAL DEPOT` (Tier 2, `45%` hostiles / `28%` scrap) — Balanced weapons, armor & kills.
  - `HAUNTED HOME` (Tier 2, `45%` hostiles / `30%` scrap) — Haunted lore & **Burial Cloth** drops.
  - `BLACK-SITE BUNKER` (Tier 3, `60%` hostiles / `20%` scrap) — `2×` Coins & Apex Bosses.
- **Challenges**:
  - Permanent milestones (`ChallengesScreen`) unlock loot (`Nail-Studded Bat`) and scouts (`Alley Cat`).

---

## 🗺️ 4. 1.0 Master Roadmap (Staged Micro-Goals)

Each sub-step is scoped for 1–2 sessions with unit/widget test verification between steps:

### Stage 1: Save Reset
- [ ] **1.1 Save Reset UI:** Add a "Wipe Vault Save" option in the Bunker (offline auto-save and corrupt JSON fallback are already active).

### Stage 2: Close the Economy Loop (Store & Triage)
- [ ] **2.1 Vault Store (`StoreScreen`):** Buy scarce Medkits, clean rations (*Purified Water*, *Canned Dog Food*), `Burial Cloth`, and re-clone buried scouts using extracted Coins + `BunkerManager` tests.
- [ ] **2.2 Pre-Launch Triage Warning:** Warn before launching with `0` Medkits or low/injured state.

### Stage 3: Location Identity & Room Depth
- [ ] **3.1 Location-Specific Enemy Pools:** Dedicated spooky threats/bosses for *Haunted Home* instead of shared floor pools + generator tests.
- [ ] **3.2 Interactive Terminals & Tiered Safes (T1–T3):** Breach terminals in empty rooms to reveal unexplored rooms on the floor or disarm tripwires.
- [ ] **3.3 Biome Room Visuals:** Subtle wall/prop variations in `RoomBackgroundView` per location (Clinic monitors, Haunted cobwebs, Black-Site blast doors).

### Stage 4: Distinct Sprites & Boss Mechanics
- [ ] **4.1 Enemy & Boss Sprites:** Distinct sprites per archetype (Rat/Hound, Raider/Scrapper, Ghoul, Drone/Mech, Turkey/Behemoth) replacing shared `enemy.png`.
- [ ] **4.2 Scout Sprites:** Distinct in-room sprites for `Vance`, `Shina`, `Drifter`, `Sentry Bot`, `Alley Cat`, and `Vault Intern`.
- [ ] **4.3 Boss Signature Moves:** Telegraphed heavy charge or 50% HP phase shift on Apex Bosses.

### Stage 5: Scout Traits
- [ ] **5.1 Scout Passive Traits:** Mechanical quirks per scout (e.g. *Sentry Bot* poison immunity, *Alley Cat* beast bonus, *Shina* dodge/crit) + `CombatEngine` tests.

### Stage 6: Audio, Haptics & `1.0` Release Polish
- [ ] **6.1 Offline Retro SFX & Haptics:** Local 8-bit hit, block, elevator clank, safe-unlock, and flatline audio + mute toggle.
- [ ] **6.2 Full Release Gate:** Android APK/AAB + Chrome Web verification, zero-permission manifest audit, and `1.0.0` release.
