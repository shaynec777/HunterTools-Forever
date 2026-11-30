# HunterTools Forever 3.2.43

## New features and changes

- Native WoW menus by default, with the original green Classic menu look available from a persistent main-page checkbox.
- Compact frameless minimap launcher with saved visibility, Square/Round shape and ordinary left-drag positioning. New launchers start hidden; shape uses an inline dropdown. Rim placement matches standard LibDBIcon geometry.
- Explicit native choices for food rules, alert destinations and finder filters, selected watch rows with Remove, and named pet food-list confirmations that protect the current pet.

## Bug fixes

- Restore native button artwork and backgrounds when switching back from green menus.
- Resolve finder actions against the current character/ruleset and reject stale menu actions.
- Retry automatic preferred-ammo changes through short slot-settling delays without duplicate attempts; stop/defer safely for combat, cursor use or context changes.
- Remove obsolete loader/aliases from the package while retaining existing HunterTools settings and feeding keybinds.

Ranged weapon comparisons and scope previews remain **Experimental**. Beast collection stays local, with missing facts left unknown. The full project description now lists the journal, food, pet care, ammo, vendors/trainers, weapon catalog, abilities, aspects/tracking, range/dungeon checks and finders, plus setup and calculation limits.

## Validation

57 isolated Forever regression suites including 12,096 minimap geometry comparisons; Lua 5.1 syntax, TOC references, addon-only ZIP root/CRC, source/archive equality and installed-file hashes. Live minimap alignment remains pending broader in-game feedback. Existing matching SavedVariables are preserved. This release is Forever only, for 1.60.1, on the Release channel.
