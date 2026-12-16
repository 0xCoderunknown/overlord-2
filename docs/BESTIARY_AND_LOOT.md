# OVERLORD 2 // Bestiary & Equipment Field Compendium

> **DOCUMENT ID:** `OV2-DB-001`  
> **DATE:** 14-12-2026  
> **CLEARANCE:** INFILTRATION SQUAD READY  

---

## 👾 1. Bestiary & Threat Profiles

Enemies spawn dynamically based on the facility floor level, escalating towards an **Apex Boss** on the pinnacle floor.

### Tier 1: Pests & Scav-Hounds (Ground / Early Floors)
| Name | HP | Damage | Bounty | Flavor Profile |
|---|---|---|---|---|
| **Mutated Rat** | 22 | 5 – 9 | 8 Gold | Ankle-biters the size of a bulldog. Ravenous and quick. |
| **Feral Hound** | 28 | 7 – 11 | 12 Gold | Fast, erratic, snaps straight for unarmored limbs. |

### Tier 2: Wasteland Enforcers (Mid Floors)
| Name | HP | Damage | Bounty | Flavor Profile |
|---|---|---|---|---|
| **Desperate Scrapper** | 36 | 9 – 14 | 16 Gold | Swinging heavy lead pipes. Desperation makes them reckless. |
| **Raider Enforcer** | 44 | 11 – 16 | 22 Gold | Carries a crude shotgun. Solid armor required to mitigate blast. |

### Tier 3: Lethal Constructs & Mutants (Deep / Upper Sectors)
| Name | HP | Damage | Bounty | Flavor Profile |
|---|---|---|---|---|
| **Security Drone** | 52 | 13 – 19 | 30 Gold | Pre-war automated patrol drone. Cold and laser-accurate. |
| **Feral Ghoul Pack** | 48 | 12 – 17 | 26 Gold | Irradiated human remnants attacking in manic bursts. |

### Tier 4: Pinnacle Apex Bosses (Top Floor Boss Chamber)
| Name | HP | Damage | Bounty | Special Ability / Flavor |
|---|---|---|---|---|
| **Featherless Turkey** | 75 | 15 – 22 | 75 Gold | Apex mutant bird. *It knows martial arts.* High kinetic agility. |
| **Pre-War Battlemech** | 85 | 16 – 24 | 100 Gold | Military combat titan with malfunctioning targeting arrays. |
| **Irradiated Behemoth** | 80 | 15 – 23 | 90 Gold | Hulking mass of irradiated muscle and rusted scrap plates. |

---

## 🔫 2. Weaponry & Tactical Arms

| Tier | Weapon Name | Base Damage | Scrap Value | Tactical Assessment |
|---|---|---|---|---|
| **Tier 1** | Heavy Duty Staple Gun | 5 – 9 | 2 Gold | Close-range makeshift weapon. Effective on pests, weak against armor. |
| **Tier 1** | Rusted Rebar Club | 7 – 12 | 3 Gold | Heavy blunt club with dried blood on the weighted end. |
| **Tier 2** | 9mm Pipe Pistol | 9 – 15 | 4 Gold | Assembled from plumbing pipes and springs. Reliable kinetic punch. |
| **Tier 2** | Modified Nailgun | 11 – 17 | 5 Gold | Battery-powered pneumatic piston firing sharpened iron spikes. |
| **Tier 2 (Unlock)** | Nail-Studded Bat | 13 – 20 | 6 Gold | Unlocked via **Slugger Initiate** (5 kills). Tears through rodents. |
| **Tier 3** | Pre-War Service Rifle | 16 – 26 | 10 Gold | Pristine military weapon. Lethal accuracy and armor penetration. |
| **Tier 3** | Industrial Plasma Torch | 22 – 34 | 15 Gold | Bulk cutter that disintegrates organic targets in seconds. |

---

## 🛡️ 3. Armor & Ballistic Protection

Armor directly reduces incoming enemy damage per attack via Damage Reduction (DR):
$$\text{Net Damage Taken} = \max(0, \text{Enemy Roll} - \text{Armor DR Roll})$$

| Tier | Armor Name | Damage Reduction (DR) | Scrap Value | Tactical Assessment |
|---|---|---|---|---|
| **Tier 1** | Taped Phonebook Vest | 2 – 4 | 2 Gold | Yellow pages bound tightly with duct tape. Stops light claws. |
| **Tier 1** | Boiled Leather Apron | 3 – 6 | 3 Gold | Toughened leather that deflects shrapnel and grazing bites. |
| **Tier 2** | Motorcycle Leathers | 5 – 9 | 5 Gold | Heavy leather reinforced with tire chains and street signs. |
| **Tier 2** | Welded Scrap Plate | 7 – 12 | 7 Gold | Corrugated steel plates protecting vital organs. |
| **Tier 3** | Pre-War Riot Suit | 11 – 18 | 12 Gold | Composite ceramic chestplate with built-in ballistic gel. |
| **Tier 3** | Scrap-Iron Power Frame | 15 – 24 | 20 Gold | Motorized exoskeleton rig shrugging off small-arms fire. |

---

## 💊 4. Field Consumables, Rations & Crafting Materials

### Tactical Consumables
* **Stimpak:** Restores $+50\text{ HP}$ during combat when Scout HP drops to $\le 25\%$. Max Vault stock: `25`.
* **Combat Psycho Chem:** Pulsing aura + $+30\%\text{ DMG}$ for the next **3 room transitions**; carries a random addiction risk ($-10\%\text{ DMG}$).
* **Wasteland Vodka:** $+30\%$ immunity ($-30\%$ incoming damage + food sickness block) for the next **3 room transitions**; carries a random addiction risk ($+10\%$ incoming damage).
* **Buffout:** Bunker recovery chem that instantly cures **Psycho** or **Vodka** addiction in the Medbay.
* **Security Master Key:** Heavy brass key used to breach reinforced vault safes.

### Wasteland Rations (Out-of-Combat Only)
* **Purified Water:** $+15\text{ HP}$ (safe).
* **Canned Dog Food:** $+10\text{ HP}$ (safe).
* **Rad-Radish:** $+12\text{ HP}$ ($25\%$ rad-burn risk).
* **Dirty Water:** $+8\text{ HP}$ ($35\%$ sickness risk).
* **Spoiled Canned Meat:** $+15\text{ HP}$ ($40\%$ food poisoning risk).

### Medbay Synthesis & Disposal Materials
* **Used Syringe**, **Irradiated Herb**, **Expired Chemicals** — scavenged from Medical Cabinets for Medbay Medkit crafting or risky mystery-shot cooking.
* **Burial Cloth** — looted in **Haunted Home**; required by Vault Sanitation Regs to wrap & clear fallen scouts from Medbay beds.

---

## 🧑‍🚀 5. Playable Scouts & Starters

| Scout | Title | Max HP | Starter Weapon | Starter Armor | Unlock |
|---|---|---|---|---|---|
| **Vance** | Vault Scout | 100 | Crude Pipe Pistol (`6–12 DMG`) | Taped Phonebook (`2–4 DR`) | Starter |
| **Shina** | Agile Scout | 80 | Heavy Staple Gun (`5–11 DMG`) | Boiled Leather (`2–5 DR`) | Starter |
| **Drifter** | Wasteland Scavenger | 100 | Rusted Rebar Club (`7–12 DMG`) | Taped Phonebook (`2–4 DR`) | Starter |
| **Sentry Bot** | Heavy Automaton | 130 | Car Battery Set (`4–15 DMG`) | Welded Scrap Plate (`3–6 DR`) | Starter |
| **Alley Cat** | Feral Striker | 90 | Razor Claws (`8–13 DMG`) | Matted Thick Fur (`1–4 DR`) | **Rat Exterminator** (`15` Mutated Rats) |
