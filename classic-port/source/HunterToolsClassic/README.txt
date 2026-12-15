# HunterTools Classic Era 3.2.53 - paired desktop test baseline

Local test build, December 15, 2026. Forever and Classic now use numeric version 3.2.53. Nothing in this baseline is publicly released. Classic keeps its own addon identity, Era data and SavedVariables.

## Changes since Classic 3.2.47

- Full individual target-range details and Range only, independently of wild-beast tooltips and own-pet displays.
- Automatic or manual range sizing, proportional content fitting, original-size/text reset and centered optional green/red/unknown Mend Pet row.
- Preferred ammunition by gun/bow/crossbow, deferred automatic switching and a secure cycle button/keybind.
- Newer pet resource bars/tooltips and shared inventory/Beast Lore caching.
- Delete saved alt in the settings header or /ht deletealt: named confirmation, current-character protection, stale-record checking and preserved legacy records. This deletes this addon's offline profile only.

## Preserved Classic behavior and limits

Private Classic API adapters, Classic learned-rank/craft scanning, tracking/profession fallbacks, validated Auto Shot metadata and out-of-combat-only interaction-distance queries are retained. Reference catalogs remain Petopia Classic/Era; no Forever custom beasts, ammo or spells are imported. Missing/native range data remains unknown. SoD-specific additions and expansion clients are not promised by the Era baseline. Weapon comparisons and scopes remain Experimental.

The standalone /htc and /ht classicdebug remain available. The feed binding is preserved; the new cycle-ammo binding uses its own Classic button identifier.

## Test checklist

1. Log into Era hunter; open /htc, confirm 3.2.53, menus and existing per-pet/food settings.
2. Target a beast; test Range only and detail checkboxes, drag the corner, reload to check size, and restore original sizing.
3. With a living pet, enable Mend Pet status and walk in/out of range; check green/red/gray, health/focus and feeding/hunger alerts.
4. Remember compatible gun and bow ammo, switch weapons outside combat; test the cycle keybind and missing-stock handling.
5. Check learned ranks, profession tracking, aspects, vendor/trainer marks and one finder. Review offline character cleanup without deleting a needed record.

Automated evidence: 53 Classic suites plus copied profile migration/reload/deletion fixtures, syntax/TOC and addon-only ZIP verification. No game control or live play test was performed by the agent. Preserve WTF/SavedVariables; installation receipt records exact installed-file verification and rollback location.


## Edition naming - 3.2.55 local test

Display name: HunterTools Classic. Package/install folder and TOC identity: HunterToolsClassic. Classic Era is the client name, not the addon suffix. Existing SavedVariables globals and binding action identifiers are deliberately retained.
