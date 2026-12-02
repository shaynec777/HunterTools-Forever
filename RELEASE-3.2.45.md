# HunterTools Forever 3.2.45

## New features and changes

- Individual range-window checkboxes for target name, portrait, attack-range status, distance and Mend Pet warning, plus 14 animal-detail choices including separate family, level and tameability.
- Range only temporarily hides identity and animal information, preserving individual choices and separate mouseover/pet displays.
- The frame grows and shrinks to visible content. Text stays readable; long lines wrap within a screen-aware width limit. Hidden rows leave no empty gaps, and an empty window hides.
- Find the controls at /ht > Range & dungeon checks > Window details, or Wild beasts > Target information.

## Bug fixes and saved settings

- Unchecked target groups suppress saved child details; settings changes clear stale information immediately.
- Existing grouped settings seed individual preferences without being overwritten. Range only and the animal master retain choices for restoration.
- Saved position, separate displays, legacy records, other rulesets and combat guards remain intact.

Ranged weapon comparisons and scope previews remain Experimental. Forever only.

## Validation

60 automated Forever suites passed, including checkbox combinations, migration/reload, range-only restoration, combat, content sizing/wrapping, saved position and cached measurements. Lua syntax, TOC references, addon-only ZIP contents and source/archive equality checked. The user confirmed the updated window looks good in game.
