# HunterTools Forever

![HunterTools Forever jackknife logo](https://raw.githubusercontent.com/shaynec777/HunterTools-Forever/main/artwork/HunterToolsLogo.png)

HunterTools Forever keeps growing thanks to the many great suggestions we've received! Enable the tools you want for feeding, pet care, ammunition, training and exploring World of Warcraft Forever.

## New features and changes

### 3.2.52 - range-window sizing and Mend Pet status

- **Resize to suit you:** drag the bottom-right corner; enabled content scales proportionally to fit your chosen size. Size and mode survive reload.
- **Your choice of sizing:** keep automatic content sizing, or turn it off. **Restore original size & text** returns to automatic sizing and original text sizes without clearing detail choices or the window position.
- **Mend Pet status:** an optional, centered line stays green in range, red out of range and gray when unknown. It replaces the warning-only line while enabled; its row stays stable as range changes.
- **Clearer settings:** corrected range-page dimensions and separated reset buttons prevent overlapping controls.

### 3.2.49 - saved characters and shared cleanup

- **Saved character profiles:** HunterTools keeps account-backed profiles identified by character and Forever ruleset, retaining legacy settings during migration.
- **Delete from all Tools:** open the named confirmation from the settings header or **/ht deletealt** to remove matching offline-character records from supported, loaded Tools addons. The active character is protected; other rulesets and records without a verified identity are kept.
- **Safer confirmation:** if the selected saved records change before confirmation, reopen the chooser and review them again.

### 3.2.45 - choose each range-window detail

- **Individual checkboxes:** choose target name, portrait, attack-range status, distance, Mend Pet range warning and each animal-detail line, including separate family, level and tameability.
- **Range only:** temporarily hide target identity and animal information while keeping your individual choices for later. Mouseover and own-pet displays remain independent.
- **Content-sized window:** the frame grows and shrinks to what you show, keeps readable text and wraps long details within a sensible width limit.
- **Fixes:** unchecked range-target groups no longer leak saved detail sub-options; old details clear immediately when settings change. Existing grouped preferences and saved position are retained.

### 3.2.43 — menus, minimap and reliability

- **Choose your menus:** native WoW menus are the default; check **Classic menu look (HunterTools)** on the main page to keep the original green look.
- **Optional minimap launcher:** a compact, frameless logo opens the main menu. Choose Square or Round in the inline dropdown and left-drag it around the minimap. Your visibility, shape and position are saved; a new launcher starts hidden. Placement follows the same minimap rim as standard addon buttons.
- **Clearer choices and safer cleanup:** native menus offer explicit choices for food rules, reminder destinations and finder filters. Select a finder watch before Remove. Saved pet food-list deletion names what will be removed and protects the active pet.
- **Fixes:** restore native artwork when switching back from green menus, keep finder actions in the correct character/ruleset, and handle temporary ammo-slot changes more reliably when equipping remembered ammunition.
- **Simpler installation:** the ZIP contains the HunterTools folder only. The old compatibility loader is no longer required; existing HunterTools settings and feeding keybinds are retained.

### 3.2.35 — ammo switching and pet-window size

Save separate ammo choices for guns, bows and crossbows, equip the remembered choice after a weapon change outside combat, and cycle saved choices with a combat-capable keybind or optional Ammo button. Choose Banner, Chat, Both or Off messages. Pet Details can be scaled from 50% to 200%.

### 3.2.29 — pet information and Forever rulesets

Improved pet-tooltip health/focus, added pet experience, separated character records by Forever ruleset, improved combat range checks and reduced repeated feeding/animal-detail work. Optional measured target distance stays off by default and falls back to estimates when unavailable.

### 3.2.18 — ammo vendors and trainers

Added hunter/pet trainer finders, clearer Finders navigation and red map/minimap marking controls. Ammo vendors include restocking choices and locally observed shop stock.

## All features

### Food and pet care

- **Pet feeding:** feed eligible bag food with one click or the Feed pet keybind.
- **Food catalog and per-pet rules:** search food, choose low/high item-level order, and maintain allowed/blocked lists for each pet name and family.
- **Food protection:** protect active-quest food and recognized special/buff food, with your own rules for anything the reference misses.
- **Hunger reminders:** choose pet-family sounds, text destination and reminder interval, or mute the parts you do not want.
- **Food supply warnings:** show the usable food count on the feeder and warn when supplies reach your chosen minimum.
- **Saved pet food lists:** review and remove inactive food rules without deleting pets or the active pet's protected lists.
- **Pet Details and mouseover:** choose health, focus, experience, happiness, loyalty, training, abilities, diet, food and last-feed details independently for the movable window and own-pet tooltip.
- **Pet health/death alerts:** configure low-health and dead-pet warnings, thresholds, available sound/text outputs and repeat timing.

### Beasts and pet training

- **Wild-beast tooltips:** show known family, role, diet, tameability and ability/learned-rank information where available.
- **Beast details and search:** inspect your targeted beast or search by name, including on non-hunter characters.
- **Beast collection journal:** optionally record local sightings and fresh tames as you play, then copy/export the journal to help fill reference gaps.
- **Pet ability browser:** see cached learned ranks, the next rank needed and teaching animals with levels and locations, optional pictures and copyable Wowhead links.

### Ammunition, vendors and weapons

- **Ammo stock reminders:** monitor selected ammunition with individual minimums and separate alert timing/output controls.
- **Ammo upgrade advice:** compare usable stocked ammo, optionally include engineered ammo, flag lower-damage options red **[Obsolete]**, and warn about depleted equipped ammo.
- **Preferred ammo and combat cycling:** remember ammo per ranged weapon type, switch it after weapon changes outside combat, or cycle saved choices with a protected click/keybind.
- **Ammo vendor finder:** find suitable sellers for your weapon, level and faction, including restocking choices, observed stock and map/minimap destinations.
- **Hunter and pet trainers:** browse known trainers by type and zone and mark a destination on the world map and minimap.
- **Ranged weapon catalog:** browse crafted, instance, vendor, reputation and PvP weapons with stats, requirements, source locations and level/type filters; Suggested highlights the highest listed base-DPS option for your equipped type.
- **Experimental weapon comparisons and scope previews:** compare estimated character Auto Shot damage with your equipped weapon and preview supported damage scopes.

### Aspects, tracking, range and finding

- **Aspect button and reminders:** choose a learned aspect from a movable button and optionally show a chooser when you have no aspect.
- **Tracking button and reminders:** choose learned creature or profession tracking and optionally prompt when nothing is tracked.
- **Target range window:** choose each visible part and animal line, or use Range only. Keep automatic sizing or drag the corner to fit enabled content to a saved size, with attack-range checks and distance estimates.
- **Mend Pet range warning:** choose a warning-only line or a persistent, centered status: green in range, red out of range and gray unknown.
- **Dungeon checks:** offer to disable Growl autocast and replace your own Aspect of the Pack with another learned aspect when entering an instance.
- **Mob Finder:** watch mob names/IDs and use available detection, target prompts, direction and map/minimap cues to help find them.
- **Player Finder:** watch player names with optional partial matching and private detection/target prompts.
- **Menu appearance and minimap access:** choose native or original green menus, independently show/hide the launcher, and select its Square/Round icon shape.

## Setup and controls

Use **/ht** or **/huntertools** for the main menu. Right-clicking the feeder or pet-status window also opens it. Settings save immediately, and the main menu shows your installed version. Find the new controls under **Range & dungeon checks → Window details** or **Wild beasts → Target information**.

Useful shortcuts: **/ht foods**, **/ht ammo**, **/ht abilities**, **/ht beasts** (collection journal), **/ht beastdetails [name]**, **/ht weaponlist**, **/ht weapons** (Experimental comparisons), **/ht petsettings**, **/ht petalerts**, **/ht aspects**, **/ht tracking**, **/ht trainers**, **/ht ammovendors**, **/ht mobfinder** and **/ht playerfinder**.

Feeding requires a click or keypress. Move unlocked gameplay windows/buttons with **Shift + left-drag** outside combat; the minimap launcher uses **ordinary left-drag** (Shift also works). Combat-sensitive choices and automatic ammo changes wait until combat ends. Dungeon changes require your click.

### Set up ammo switching

1. Open **/ht → Ammunition & weapons → Ammo switching**.
2. Equip a gun and the bullets you want, then click **Remember equipped ammo**. Repeat for your bow and crossbow with the arrows you prefer.
3. Enable **Equip preferred ammo when weapon changes**.
4. For combat cycling, assign **HunterTools: Cycle ammo** under **Key Bindings → AddOns**. It cycles configured Gun → Bow → Crossbow choices, skipping unsaved types, and changes ammo rather than weapons.
5. Choose your message destination and turn off **Show ammo button** for keybind-only use. **HunterTools: Feed pet** is in the same keybinding category.

The client can reject missing, locked, incompatible or level-restricted ammo. A successful-equip message appears after the ammo slot confirms the item. [Full ammo switching guide](https://github.com/shaynec777/HunterTools-Forever/blob/main/HunterTools/AUTO-AMMO.md).

### Pet information and reference data

Open **Beast Training** to seed or refresh learned ranks. Learned/missing labels use cached information; incomplete scans affect confidence. Optional pet pictures can load slowly the first time. Wowhead buttons open a copy dialog: press Ctrl+C and paste the address into your browser.

The **Beast journal** saves locally per character/ruleset; it does not upload automatically. Unknown details remain unknown. Pet roles, diets and teaching sources combine Petopia Forever, labeled community reports, local observations, Wowhead Forever and a Classic fallback. Live Beast Lore takes priority; a family alone does not guarantee tameability. Please share useful journal exports or corrections when you find gaps.

Food counts include eligible carried bags/pouches, not bank stock, and wait while inventory data loads. Buff-food recognition uses English Well Fed tooltip text; manually block special foods it misses. Vendor/trainer distances are straight-line estimates, not travel routes. Marks can be cleared manually and selected destinations clear when you speak to the NPC.

Forever can restrict health values. Native pet resource displays remain usable where supported, but restricted-health low warnings cannot trigger sound/chat or timed repeats; death warnings work separately. Choose the outputs you want in Pet health/death alerts.

Character-related records and preferred ammo stay separate by Forever ruleset. General menu/alert preferences can be shared. Preserved legacy records are not guessed into a different ruleset.

### Experimental ranged comparison formula

**Character Auto Shot DPS = ((estimated minimum shot damage + estimated maximum shot damage) / 2) / effective shot interval in seconds.**

For example, `(17.9 + 24.9) / 2 / 2.03` is about **10.5 character Auto Shot DPS**. A weapon's listed DPS uses its base damage and speed; the character estimate also includes ranged attack power, ammo, scope and retained live bonuses.

Candidate estimates start from your live equipped damage and apply weapon/stat, speed, ammo and scope differences; current buffs are not added twice. Scope previews replace the candidate scope while your equipped reference keeps its actual scope. Estimates assume stationary Auto Shot, including its 0.5-second standing requirement.

**Ranged weapon comparisons and scope previews are Experimental.** They estimate throughput before armor, misses and crit, rather than total hunter DPS. Rotations, pet damage, procs, conditional effects, stat-percent multipliers and weapon-specific talent changes are not simulated. Unsupported changes are flagged. Scope weapon-item-level rules use a Classic baseline and need verification in Forever; unknown enchants can make estimates unavailable. English weapon tooltips are required. [Exact calculation and limits](https://github.com/shaynec777/HunterTools-Forever/blob/main/WEAPON-COMPARISONS.md).

### Installation and feedback

Extract **HunterTools** into your Forever client's **Interface/AddOns** folder, replacing existing addon files, then reload or restart WoW. Existing HunterTools settings are retained. Back up settings before manual installation.

If a feature doesn't work, please leave a comment describing what happened, which feature you were using, and any error message so we can investigate. Reference coverage and some candidate-weapon, scope, Beast Lore and combat interactions still need broader in-game feedback.

## Credits and sources

Original feeding engine: **FeedPetForever by Gideon** (MIT licensed). Adaptation and enhancements: **OpenAI Codex**, directed and tested by the user. Original Feed-O-Matic concept: **Gazmik Fizzwidget**. Original notices are retained; no affiliation or endorsement is implied. Blizzard client portraits, textures and sounds are referenced rather than bundled. The jackknife logo is original AI-generated project artwork, directed and approved by the user.

Food and partial Forever reference: Wowhead Forever. Beast/family data: [Petopia Forever](https://www.wow-petopia.com/forever/) and xWillawisp's linked community taming sheet. Classic ability/diet baseline: [Petopia Classic](https://www.wow-petopia.com/classic/abilities.php). [Data sources and limitations](https://github.com/shaynec777/HunterTools-Forever/blob/main/PET-DATA-SOURCES.md).

Thanks to **Raytchel Bates** and **Vanauge Imnewtorp** for their suggestions!

Thanks to [**AalSupes**](https://www.curseforge.com/members/aalsupes) and [**BluBuryPi**](https://www.curseforge.com/members/bluburypi) for their help testing and improving HunterTools.
