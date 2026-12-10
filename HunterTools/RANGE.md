# Forever combat range labels

For a living, publicly attackable target, Auto Shot in-range is shown directly. If Auto Shot is out of range and its verified maximum is at least 28 yd, a public follow-distance check distinguishes Too close from Too far. Friendly, dead or unreadable-target interaction checks remain disabled in combat. Missing, secret or failed native results remain Range unavailable. No spell is cast, no target is changed and no range values are persisted across rulesets. Existing half-second updates are reused.

Primary implementation reference: WeakAuras/LibRangeCheck-3.0, checkers_Interact and InCombatLockdownRestriction in https://raw.githubusercontent.com/WeakAuras/LibRangeCheck-3.0/master/LibRangeCheck-3.0/LibRangeCheck-3.0.lua (checked November 24, 2026). This upstream explicitly detects Forever and guards combat checks on non-attackable targets. No library code or dependency is bundled. Native spell-range API reference: https://raw.githubusercontent.com/Gethe/wow-ui-source/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpellDocumentation.lua .

Regression coverage includes living hostile close/in/far, friendly/dead/unreadable targets, secret or rejected distance queries, public Auto Shot, and out-of-combat recovery. Live Forever combat verification remains pending. Classic Era is unchanged by this fix.


## Optional measured distance (3.2.22)

Range settings includes Measured distance, disabled by default. It reuses the existing range-window refresh and makes no distance/position queries while disabled. A checked native UnitDistanceSquared result is preferred; matching valid UnitPosition coordinates provide a straight-line fallback. Missing, restricted, secret or invalid results retain the existing distance bands. Measured distance does not change attack-range classification, and large target hitboxes can make the two differ. No new timer or saved character coordinates are added. Native availability on live targets, including combat, still needs in-game testing.


### Distance query safeguards (3.2.23)

Successful readings refresh at most once per second and are cached only for the same public target GUID. Unavailable queries retry after five seconds. A query taking at least 2 ms pauses for 60 seconds; the first slow native call cannot be interrupted. Target coordinates are checked before player coordinates. Disabled measurement makes no distance queries. `/ht perf distance` prints cumulative, saved per-query counts, total/max milliseconds, unavailable results, errors and slow-call counts, without requiring a performance session. Forever diagnostics and runtime state respect character/ruleset boundaries. Timings include small clock/pcall overhead; live attribution is pending the next test.


### Range window work sharing (3.2.24, Forever)

Attack and Mend Pet range checks remain live on the existing half-second updater. Auto Shot metadata and learned Mend Pet ranks are cached for up to five seconds, invalidated on spell changes, world entry and player aura changes. Target animal details (including empty results) reuse a two-second cache keyed by public target GUID and display settings. Target changes, target aura/flags/level events, bag/item events, player spell casts and pet ability events invalidate details. Combat immediately hides animal details and clears their cache; leaving combat rebuilds them. Character/ruleset transitions clear all new caches. No new timer, saved position or inventory snapshot is added. Expanded temporary performance instrumentation separates detail work, food counts, status and healing checks. Watch for stale Beast Lore details, bag food counts or learned heal ranks; missed events recover via the short expiry.


### Range rendering diagnostics (3.2.25, Forever)

Temporary performance sessions now time portrait updates, detail text/layout and status/visibility stages, plus individual native calls (portrait texture, text, string height, layout, color/alpha, Show/Hide and range unit/spell queries). The saved performance report includes every range render/native row beyond the ordinary top ten; spike entries preserve nested attribution and self time. These clocks/wrappers run only during an active `/ht perf start 120` session. No new timer is added. The native Show call remains unchanged for diagnosis. Instrumentation adds overhead; nested inclusive totals must not be added. Test combat, target switching, movement and animal details, then reload after the session completes.


### Shared animal inventory and lore (3.2.26, Forever)

AnimalFoodInventory supplies one transient item-count/item-level summary to all animal diets and levels. Metadata is read once per food ID per summary, including duplicate stacks. Bag/world events invalidate it; only pending food IDs invalidate on item-load completion. Complete summaries recover from missed events after 30 seconds, incomplete summaries retry after two seconds. Per-diet text caches are bounded. Feeding click validation is unchanged. Beast journal observation and animal details share a two-second public-GUID-keyed ReadBeastLore cache, including unavailable results. Target changes, relevant aura events, successful player casts and world entry invalidate lore. Combat performs no lore reads. Both caches reset at character/ruleset changes and are never persisted. Temporary performance tests now also measure inventory building, lore reading, beast observation and record merging. Test looting/feeding/splitting stacks, different animal diets, and freshly cast Beast Lore.


### Complete saved animal timing breakdown (3.2.27)

Saved performance reports always include AnimalFoodInventory, AnimalFoodCounts, ReadBeastLore, AnimalLore, ObserveBeast, BeastRecord, TargetPetDetails and RangeTargetDetails, independent of the top-ten list. Each row includes call count, total, average, peak and self milliseconds; unused functions explicitly show zero calls. Existing opt-in instrumentation and timers are unchanged.


### Feeding inventory-only invalidation reuse (3.2.28, Forever)

Combat exit/happiness callbacks do not themselves dirty food inventory, but can inherit bag/lock invalidations. For inventory-only invalidations, EnsureFoodScan now compares public item IDs, counts, locks and slot positions against a complete previous feeding scan before repeating eligibility/protection/item metadata work. It still walks slot data; it skips FindFood only when every slot matches. Changed pet, quest/rules/settings, pending/locked/loading inventory and explicit feed clicks retain full scans. Hard invalidations dominate mixed event bursts. Existing half-second coalescing is retained. Snapshots are transient and cleared across character/ruleset transitions. The saved food breakdown includes EnsureFoodScan and FoodInventoryMatches to measure comparison cost. Test looting, feeding, locks, pet changes and quest-food protection.


### Pet tooltip resource display (3.2.29, Forever)

Health/focus tooltip lines now use the existing display-safe raw resource reader. Public values retain the ordinary percentage string. Restricted values pass directly to the named tooltip font string SetFormattedText, without Lua arithmetic, concatenation, caching or serialization. Missing APIs, failed reads, unsupported unnamed tooltips or formatting failures retain the unavailable fallback. Paused/missing-pet views do not request resources. No new timers or inventory scans.


## Range only

Open /ht > Range & dungeon checks > Target range window and enable Range only. The same option is available in Wild beasts > Target information. It hides the target name, portrait and all animal details inside the range window and uses a compact layout. Attack-range status, estimated/measured distance and the separately enabled Mend Pet range warning remain. Turn off Warn when pet is out of Mend Pet range if you want only the target's range readouts.

Turning Range only off restores your individual target-field choices. The option does not disable or rewrite wild-beast mouseover information, own-pet tooltips, the pet-status window or character/ruleset records. Animal information has separate Mouseover and Range target columns; tooltip settings do not control the range window. Unchecking the Range target master or all its visible field groups hides animal details, including any saved location/reference/training leaves under an unchecked parent. Changes clear old details immediately; combat blocks changing the setting.

Range only is included in HunterTools Forever 3.2.45.


## Individual window details and content sizing

Open /ht > Range & dungeon checks > Window details, or Wild beasts > Target information. Range settings also has an Individual window details button. Choose target name, portrait, attack-range status, distance, Mend Pet range warning and the optional measured-distance source independently. Choose each animal line: family, level, tameability, location, role, abilities, learned/missing labels, family training options, diet, bag-food counts, ability/diet/beast references and the separate Classic baseline notice. A detail appears when applicable data exists; learned labels modify the ability line. The animal master temporarily hides animal lines without clearing their choices.

Your original grouped settings are retained. The individual profile is seeded from their effective display choices the first time you use these controls, and then saved independently. Mouseover/own-pet displays and unrelated records are unchanged. Range only temporarily hides name, portrait and all animal lines, retaining each choice for restoration. The selected range/status/distance checkboxes still apply. Unchecking every visible part hides the empty window; /ht remains available to restore it.

The range window automatically resizes to its selected, visible content. It uses native text measurements, removes unused rows, grows for long information, wraps within a 120-420px width range (smaller cap on a narrow screen), and shrinks when details disappear. Font size and saved window position remain unchanged. Layout measurements are cached until the content or width constraint changes.

Included in HunterTools Forever 3.2.45. Settings retain their individual choices when Range only is toggled.


## Manual size and Mend Pet status

Under Range & dungeon checks > Target range window, uncheck **Automatically size window to content** to hold the current size. Drag the bottom-right corner without Shift to resize. The enabled content scales proportionally to the largest size that fits both dimensions. Size and mode persist after reload; Shift + left-drag still moves the window.

**Restore original size & text** returns to automatic sizing and original text sizes. It preserves the window position, individual detail checkboxes and other settings.

Enable **Mend Pet status line** for a stable row: green when the native spell check confirms range, red when out of range, gray when unknown. It replaces the warning-only line while enabled, and hides with no living pet. It does not establish line of sight or sufficient resources. Both controls default to the previous behavior (automatic sizing on, persistent status off).
