# HunterTools publication description

## Required for the next publication

Logo direction requested October 16, 2026: replace the publication logo for the next release with an original hunter jackknife/multi-tool emblem, with a bow, gun, tallstrider and trap extended. The user approved artwork/huntertools-multitool-concept-v1.png and explicitly requested it in the main menu header. Use that design for the next publication.

Add a prominent **New in this update** section to the published description, listing the new features included in that release, with a **Bug fixes** subsection for fixes. Refresh both lists against the final release contents and testing results before publishing.

Draft for the currently unpublished changes:

### New in this update

- Optional movable pet-status window with health and focus bars, happiness, loyalty, training points, diet, food supply, feeding status, and last successful feeding.
- Mouseover status tips for your own pet, with separate Window and Mouseover checkboxes for the details you want to see.
- Saved window position, position locking, and a reset-position control.
- Private feeding confirmation: “Fed <petname> a delicious <petfood>.”

#### Bug fixes

- Saved food lists use pet name and family, with safe legacy cleanup, clearer deletion feedback, and a confirmed inactive-list cleanup option. Summoning creates or reuses a default list with existing food protections applied.

- Fix missing learned-ability updates when hunter training spell IDs differ from pet casting spell IDs, using reference mappings for 32 pet abilities and their ranks.
- Recognize Screech and Demoralizing Screech as the same ability when displaying learned status.
- Prevent premature low-food warnings while inventory is settling after login.

Published as HunterTools 3.0.2 on GitHub on October 16, 2026; submitted to CurseForge with automatic publication after approval. CurseForge file ID: 9206832. Both public release notes include New in this update and Bug fixes sections. The Android app and Windows server-status widget are separate projects and are not HunterTools release features.

Testing update, October 16, 2026: the user confirmed the food-warning fix after logging out and back in, with no false warning immediately or after inventory settled.

FeedomaticToo has morphed into HunterTools due to the many great suggestions we've received!

## Pet database caveat

Pet ability and diet information currently uses a Classic baseline while Forever is in beta and may differ from Forever. Live Beast Lore information takes priority. We plan to verify and refine the database after Forever leaves beta.

## Feedback request

If a feature doesn't work, please leave a comment describing what happened, which feature you were using, and any error message so we can investigate.

## Closing line for the longer mod description

Thanks to Raytchel Bates and Vanauge Imnewtorp for their suggestions!

Testing update, October 16, 2026: user confirmed pet-status window appearance, independent display checkboxes, and pet details appearing only on their own pet. User also confirmed the feeding chat message in-game.

First logo concept saved: artwork/huntertools-multitool-concept-v1.png. User approved this design.

Testing update, October 16, 2026: the user confirmed the redesigned menus look good. Ranged weapon comparisons and scope previews are the next local test feature. The approved jackknife logo now replaces the Hunter class icon in the main menu header.

Next publication description must include the character Auto Shot DPS formula, the distinction from base weapon DPS, and the documented calculation limits. See DESCRIPTION.md and WEAPON-COMPARISONS.md. The user screenshot confirmed one equipped-weapon damage range against the character sheet (17.9-24.9 vs displayed 17-25); candidate swap/scopes remain to be verified in game.

Label ranged weapon comparisons and scope previews **Experimental** in the next publication description. The settings title and comparison tooltip also carry that label.

## HunterTools 3.1.0 publication — October 16, 2026

Published GitHub release v3.1.0: https://github.com/shaynec777/HunterTools/releases/tag/v3.1.0 (commit 4d7087fd5a03e5fbbc3bb976092a624e7d912d68). The release includes the approved jackknife logo and explicitly labels ranged weapon comparisons and scope previews Experimental, with the character Auto Shot DPS formula and calculation limits.

CurseForge logo, summary, and description were saved and verified publicly. Corrected file 9217350 is Under Review with automatic publication after approval. The initial file 9217314 was rejected for top-level documentation; the replacement ZIP contains only addon folders. GitHub's ZIP asset was also replaced with the corrected package. SHA256: 43f7fa20afec91e2685fb60e9e34114df257e9ea63c8565a8f029e2ee985a523. Lua 5.1 syntax, feature regression checks, TOC references, ZIP integrity, and release labels passed before publication.

CurseForge approval verified October 16, 2026: corrected HunterTools 3.1.0 file 9217350 is Approved. https://www.curseforge.com/wow/addons/huntertools/files/9217350


## HunterTools 3.1.1 — October 17, 2026

Published on GitHub: https://github.com/shaynec777/HunterTools/releases/tag/v3.1.1 . Commit 6ddd37453fb1c6076ddcc72598107d3eb48fd2a9. ZIP SHA256 a240183ada1fc00aaf9732794ab6ba1e54a27c83637146dcf523c17fd6b3d4f8 (261331 bytes).

CurseForge file 9233149 submitted with automatic publication; Under Review at last check. Public feature description saved successfully. Hunger/inventory/new-pet sound fixes, clearer selected tabs, Petopia Forever/community beast facts, local collection/export and source fallbacks included. Community and Classic-linked provenance retained; ranged weapon comparisons and scope previews remain Experimental, with formula and limits. Automated release checks passed. User confirmed hungry banner delivery after the latest food-scan fix. Collection still needs broader in-game validation. Installed version synchronized to 3.1.1 with backup and hash verification.

Testing update, October 17, 2026: user confirmed that after the hunter learns a pet ability from a newly tamed pet, mouseover information for a beast teaching that ability/rank shows Learned. This confirms the automatic learned-rank mouseover update; it does not independently confirm the ability browser's next-rank transition.

Testing update, October 17, 2026: user confirmed the aspect button works and the pet healing-distance warning works with the larger text. This confirms the reported button behavior and warning presentation; combat aspect switching, intentional-cancellation handling and the instance Pack replacement chooser were not separately confirmed.

Ongoing requirement, October 17, 2026: always show the current addon version in the main menu. The label now reads F.VERSION dynamically when the menu refreshes; maintain this in all future releases.

## HunterTools 3.1.2 � October 18, 2026

Published GitHub release https://github.com/shaynec777/HunterTools/releases/tag/v3.1.2 at commit 80632854f8db5b5b78f51c45fc37abd39b7c7d33. ZIP SHA256 db1975c7185212eb1332a2a65aa60050c8f993f55ec5c0e447a966ed5c542079 (271730 bytes), uploaded GitHub asset digest verified. CurseForge file 9239112 is Under Review with automatic publication enabled. Public project description saved successfully. Aspect controls, Mend Pet range warning, native restricted-health visual/death alerts and menu version included. Sound/chat restriction explicitly documented; weapon comparisons/scopes remain Experimental with formula retained. All release regressions, Lua 5.1 syntax/TOC and addon-only ZIP root checks passed. Installed both addon folders with backup and complete source hash verification.

## HunterTools Forever 3.1.6 — November 4, 2026

GitHub main and tag v3.1.6 published at 601a1a6. Release: https://github.com/shaynec777/HunterTools-Forever/releases/tag/v3.1.6

Addon-only ZIP SHA256: 506156bfba45dc0157f03eb8f654d1ed7df9b003d5060b6410798865f199011a. Forever Lua regression files passed when run with their intended fixtures; syntax, TOC references, ZIP bytes and uploaded GitHub asset digest verified. User reports installed build functional. CurseForge submission remains pending author upload-token configuration; no CurseForge upload has been made for this version yet.

CurseForge upload accepted November 4, 2026 via the author upload API. Project 1740323; file 9446546; display name HunterTools Forever 3.1.6; release type release; API-resolved Forever 1.60.1; automatic publication after approval enabled. URL: https://www.curseforge.com/wow/addons/huntertools/files/9446546 . Uploaded ZIP SHA256 remains 506156bfba45dc0157f03eb8f654d1ed7df9b003d5060b6410798865f199011a. API acceptance confirms submission, not moderation approval. Token is encrypted locally in an ignored folder and is not included in Git.

## Feeder text releases — November 6, 2026

Prepared Forever 3.1.7 and Classic 0.1.0-beta2. User confirmed the Forever feeder controls and blank unavailable-happiness label in game. Both editions passed feeder-mode regressions and Lua 5.1 syntax. Forever focused menu, food-login, range and Mend Pet suites passed. Classic validation passed 25 suites; the shared combat-range assertion fails against the older Classic range implementation and is outside this feeder change. Classic feeder in-game validation remains pending. Packages contain only their respective addon folders and were verified byte-for-byte.

Published November 6, 2026 at commit 9a99795:
- Forever GitHub release: https://github.com/shaynec777/HunterTools-Forever/releases/tag/v3.1.7 . ZIP SHA256 e589ea1fb1efd6f14fe128ba6b571d5befd9b1510c0b64dd36594ef87232b29e. CurseForge project 1740323 accepted file 9472123 for Forever 1.60.1, release channel, automatic publication after approval.
- Classic GitHub release: https://github.com/shaynec777/HunterTools-Forever/releases/tag/classic-v0.1.0-beta2 . ZIP SHA256 b3535441cf965a668338128bb4bb476727895cf6af7da982c2a493a4db189c40. CurseForge project 1760155 accepted file 9472125 for Classic Era 1.15.9, beta channel, automatic publication after approval. Includes the previously prepared NPC tameability module; full restart required.
GitHub uploaded asset digests verified. CurseForge acceptance confirms submission, not moderation approval.

## Website description synchronization — November 6, 2026

Verified public file listings via CFWidget: Forever 3.1.7 (9472123), Classic 0.1.0-beta2 (9472125). Updated both local DESCRIPTION.md sources with explicit matching versions and feeder controls. CurseForge author-token POST /api/projects/{projectId}/update-project accepted both descriptions and returned their correct project IDs (1740323 and 1760155). Public feed readback still served stale descriptions immediately afterward; visible propagation remains unverified. Future releases must synchronize the main website description with the approved downloadable version, separately from file changelogs.

## Shared HunterTools version sequence — November 6, 2026

Classic is now numbered 3.1.7 to match Forever. GitHub classic-v3.1.7 published at 37592e0; verified ZIP SHA256 9ed43d2fa481f76a20966217b36d262c1715d2991405a8eb3dbe3472764bb9c8. CurseForge accepted Classic file 9472375 on the beta channel. Public download still showed beta2 at last check, so public description remains beta2 until approval. Future editions follow the shared Forever version sequence with separate packages and settings.

## Tracking icon priority release 3.1.8

Published GitHub v3.1.8 and classic-v3.1.8 at c298d37. Forever ZIP SHA256 09ef93bb3fd852ca93179e61ed0a72d56c2c0bedafa7ec4ab0b5bc45e80baed2; Classic cb88265b239668c411a4f0635ce1d1f862ea9cf574b19bc83f71e684b7dcce1f. GitHub asset digests, Lua 5.1 syntax, tracking regressions and ZIP/source equality verified. User confirmed Forever icon preference in game. CurseForge accepted Forever file 9480379 and Classic file 9480380 for automatic publication after approval. Public downloads still 3.1.7 for both at last check; descriptions remain aligned to approved 3.1.7. Classic retains beta status.

## Performance release 3.1.9

Ported the combined performance changes to Classic. User played the Forever preview without observing issues; original reported stutter resolution is unconfirmed. Both editions pass Lua 5.1 syntax and targeted event/cache regressions. Thirteen focused Forever suites passed; Classic validation passed 25 suites with the pre-existing shared combat-range assertion still failing. Package roots, TOC references, ZIP CRC and source/archive equality checked. Forever SHA256 fcf8c809418577802f01640e1ce6c4cccb1d71c9d2217d7b729404c832318e85; Classic ca1eb202d24515711562a42dc7025dfa34560ca9a184b402f9a2363e07e01520. Source and installed Forever backups preserved under pre-performance-20261109-030722.

GitHub releases v3.1.9 and classic-v3.1.9 published at 1199cf5; uploaded asset digests verified. CurseForge accepted Forever file 9520962 and Classic file 9520963 with automatic publication after approval. Both public downloads currently show 3.1.8, so both website descriptions were synchronized via author API to the 3.1.8 description sources. Advance descriptions to 3.1.9 after approval. Classic retains beta status.

## 3.1.10 — November 9, 2026

Published GitHub v3.1.10 and classic-v3.1.10 at 9b60ba7. Both editions include the missing-item-ID loading-loop fix, cached quest food names, reduced disabled/idle work and pet-status text cleanup. Temporary diagnostics excluded. Forever SHA256 b089192ee47dd7ae8efa405bd2ce5c0828b3851486017d94d771ed8569fff218; Classic 515599b1bdfeb426cdf3784c7b77c2bba4b4836ba11be99cceacc303ccf6a781. GitHub asset digests verified. Targeted regressions pass for both; Classic broader validation retains the pre-existing range assertion failure. User observed inventory scan rate drop from 5.31/s to 0.15/s in Forever; Classic live confirmation pending.

CurseForge accepted Forever file 9522244 and Classic file 9522245 with automatic publication after approval; Classic remains beta. Both public downloads are 3.1.9 at last check. Author API accepted live descriptions matching 3.1.9 with linked thanks to AalSupes and BluBuryPi. Both 3.1.10 description sources and release notes include the same credits. Advance website version text after approval.

## 3.1.11 — November 9, 2026

Published GitHub v3.1.11 and classic-v3.1.11 at a4ee29b. Both editions include sidebar settings navigation, direct per-line tooltip settings, green buttons, softer rounded tooltip-style borders and 80% opaque shared backgrounds. Credits to AalSupes and BluBuryPi retained. Verified Lua 5.1 syntax, targeted navigation/tooltip/styling checks, package contents and uploaded GitHub asset digests. Forever ZIP SHA256 e582742eb79fd76806c4b4a506ff1f64420ef446f8c1c4a2bf23e346c3b73033; Classic c32754d69a4a168831a8c25148d61baec6c339a762353385c8fb6b264c8de258. Classic broader validation: 25 passed, existing range assertion failure unchanged; Classic live confirmation pending.

CurseForge accepted Forever file 9522426 and Classic file 9522427 with automatic publication after approval. Website descriptions synchronized by author API to the public feed's current 3.1.9 downloads at last check; feed may lag approvals. Advance descriptions to 3.1.11 once publicly downloadable. Classic retains beta status.

## Release policy — effective November 9, 2026

User instruction: update CurseForge website notes to the latest version uploaded for approval immediately, even before that version is available for download. This supersedes the prior approved-download-only description policy. Do not claim moderation approval until verified. Corrective suffixes such as Classic 3.1.11a may differ from the unchanged Forever release.

Classic 3.1.11a published at 7d62952: https://github.com/shaynec777/HunterTools-Forever/releases/tag/classic-v3.1.11a . ZIP SHA256 5f6d3a82e313ccb89909471c9265fe3ce0cf9b063f07d31c99eb4a3762b54e80; GitHub uploaded digest verified. CurseForge accepted file 9530047 with automatic publication after approval, beta status retained. Author API accepted Classic website notes for 3.1.11a and Forever notes for 3.1.11 immediately, per revised policy. User confirmed corrected Classic close/in/far labels outside combat. Next regular release must re-synchronize Forever and Classic version numbers; no matching Forever suffix release is needed now.


## Forever resource display hotfix 3.1.11a - November 13, 2026

Published GitHub v3.1.11a at d3d2f039d033bf3c29611dcd6efbd6cf23bf6733: https://github.com/shaynec777/HunterTools-Forever/releases/tag/v3.1.11a . HunterToolsForever-3.1.11a.zip SHA256 f0f772f5285f0a4ad7e9ef3aaf1fef6ff868b35f24339bb13ddbcf8b502df074; uploaded asset digest verified. Forever-only corrective release; Classic unchanged. User confirmed the native health/focus bars look better. Focused resource/status/performance regressions, Lua syntax, TOC references and ZIP/source equality passed.

CurseForge upload and website description update are pending: no local author API token found; Computer Use browser approval timed out before the Thorium session could be inspected. No upload attempted. Archive and release notes are ready in releases/. Resume project 1740323 upload for Forever 1.60.1, release type Release, automatic publication after approval when browser access is available.


## CurseForge submission completed - November 13, 2026

HunterTools Forever 3.1.11a uploaded successfully through the author dashboard. File ID 9595381, Release, Forever 1.60.1 only, automatic publication once approved. Dashboard status: Processing. Project description saved with the 3.1.11a heading and native resource-bar feature. This supersedes the earlier pending-upload note. GitHub release v3.1.11a is already published.


# HunterTools 3.1.12 publication — November 15, 2026

Source commit: b64b9e07c49d072f8d9fa39ed76426d06b07eaf1

Both editions were installed locally from the validated release ZIPs; all 106 files were hash-verified. Existing files were backed up and saved settings were not modified. Forever passes 37 suites, Classic passes 28 suites; Classic live verification remains pending.

## Forever

GitHub: https://github.com/shaynec777/HunterTools-Forever/releases/tag/v3.1.12
ZIP SHA-256: 1e49ca2dbb64e998aa72e0d54bc255b12465b3119c3edcd57dd3d1ef7bbbb3ac
CurseForge project 1740323, file 9634785: Processing at final author-dashboard check. Automatic publication after approval is enabled. Website description saved for 3.1.12.
Public file: https://www.curseforge.com/wow/addons/huntertools/files/9634785

## Classic

GitHub: https://github.com/shaynec777/HunterTools-Forever/releases/tag/classic-v3.1.12
ZIP SHA-256: de7561844669e99ce47715c22a3f36207ca8d3c743a1668ae3bdf26f2e3f2504
CurseForge project 1760155, file 9634820: Processing at final author-dashboard check. Automatic publication after approval is enabled. Website description saved for 3.1.12.
Public file: https://www.curseforge.com/wow/addons/huntertools-classic/files/9634820

Classic remains on the beta channel; the other edition uses Release. Uploaded GitHub asset digests match both ZIPs. No moderation approval is claimed. Both packages contain independent vendor data, addon folders and character settings.


# HunterTools 3.1.13 publication - November 15, 2026

Source commit: 071f73fc2daf76667872a9bdcb7a46dfb04fc2fe. GitHub tags v3.1.13 and classic-v3.1.13 are published with verified ZIP digests. Classic contains the ammo-vendor world-map fix; the user confirmed the map opens and the minimap looks good. Forever receives matching version metadata. Both builds installed/hash-verified on E:, with backups. All 37 Forever and 28 Classic suites passed.

CurseForge Forever project 1740323 file 9635314 and Classic project 1760155 file 9635296: Processing at final built-in-browser check. Automatic publication after approval selected. Forever remains Release; Classic remains Beta. Both website descriptions show the matching version. No moderation approval is claimed.


# HunterTools 3.2.9 publication — November 15, 2026

Source commit: 0827e2efd3b9933d6a2f2092d554c6b9681f73a3.
GitHub releases v3.2.9 and classic-v3.2.9 are published. Uploaded asset digests match
local ZIPs. 39 Forever and 31 Classic regression suites passed; package contents
were verified against source. Both local installs on E: match all 116 packaged
files and were backed up. Character settings were not modified.

CurseForge Forever project 1740323 file 9637201 and Classic project 1760155 file
9637228 show Processing at the final author-dashboard check. Automatic publication
after approval is selected. Forever remains Release for 1.60.1; Classic remains
Beta for 1.15.9. Both website descriptions were saved with 3.2.9 features.
The dashboard download links were fetched and their SHA-256 values matched the
GitHub/local packages. No moderation approval is claimed.

Forever SHA-256: 7ff6f8ee46af21e891c2c86a0d3bec02434fd73f30cd32333eb2ddc7ec59e975
Classic SHA-256: 4d6367275e45b10ca9e170674adeaa3d9ebfa26ae79a2a60be4d221294df4a25


## HunterTools Forever 3.2.43 publication - November 30, 2026

Forever only; Classic Era and MiniMapTools are not part of this publication. Source commit 710807d974cb87182df4e170a0a89213f1e0ea58 pushed to main. GitHub v3.2.43: https://github.com/shaynec777/HunterTools-Forever/releases/tag/v3.2.43 . Release asset digest verified. HunterToolsForever-3.2.43.zip is 396394 bytes, SHA256 e1db7e8d498802d52d55ea699200f38a2af13e20037cad543d581bbf82332679.

CurseForge project 1740323 accepted file 9932720 for Forever 1.60.1 on Release, automatic publication after approval. Last observed author status: Processing; approval is not claimed. File URL: https://www.curseforge.com/wow/addons/huntertools/files/9932720 . The author-dashboard CDN download matches the local/GitHub ZIP digest. The actual project description was saved successfully and read back on the public page with New features and changes (3.2.43, 3.2.35, 3.2.29, 3.2.18), complete grouped All features, setup/details, experimental formula/limits, journal, food/pet/ammo/vendors/trainers/weapons/abilities/aspects/tracking/range/dungeon/finders, menu/launcher options and retained credits. Obsolete loader installation and alias instructions were corrected.

Validation: 57 Forever suites, including 12,096 geometry comparisons; Lua 5.1 syntax, TOC references, ZIP CRC/addon-only root/source equality and Git-index content checked. Git line-ending normalization is accounted for. All 63 Forever installed files match the final release and all 36 matching live SavedVariables files were unchanged during installation. Classic source hashes remained unchanged and no Classic paths were committed in the release. No game control. Local receipts: releases/HunterToolsForever-3.2.43-publication.json and HunterToolsForever-3.2.43-release-install.json (workspace releases folder).

Approval follow-up, November 30, 2026: author Files list now shows HunterTools Forever 3.2.43 (9932720) as Approved, Release, Forever 1.60.1. Moderation approval is verified; this supersedes the Processing observation above.
