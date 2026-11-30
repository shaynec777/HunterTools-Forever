# HunterTools 3.2.40 local maintenance build

Fix the Classic green -> native WoW theme switch in both editions. Native UIPanelButtonNoTooltipTemplate uses Left/Middle/Right background regions and only an assigned highlight texture. The previous restoration called Button:SetNormalTexture(nil) (and the equivalent missing pushed/disabled assets), whose generated contract has a non-null TextureAsset. That can abort restyling after the preference has changed. Clear temporary state-region assets with Texture:SetTexture(nil), which allows nil. Leave Blizzard native slices and their enable/disable/mouse handlers untouched. Ignore empty atlas names when saving texture state.

A strict native-widget regression test reproduces the rejected nil setter against the unmodified 3.2.39 ZIP and passes with the fix. It covers retained texture objects, retained backdrop pieces, three-slice buttons with absent state assets, empty atlas names, valid atlas and numeric texture assets, eight UV coordinates, repeated switches, saved Classic startup, disabled/re-enabled buttons, embedded-page transparency, combat rejection and retained data fixtures. Both editions run the test. No live game control was performed; the central live retest is pending.

Primary reference snapshots were read November 29, 2026:
- https://raw.githubusercontent.com/Gethe/wow-ui-source/forever/Interface/AddOns/Blizzard_SharedXML/SecureUIPanelTemplates.xml (UIPanelButtonNoTooltipTemplate)
- https://raw.githubusercontent.com/Gethe/wow-ui-source/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SimpleButtonAPIDocumentation.lua (SetNormalTexture and sibling setters)
- https://raw.githubusercontent.com/Gethe/wow-ui-source/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SimpleTextureBaseAPIDocumentation.lua (SetTexture)
- Matching classic branch definitions were checked too. Backdrop.lua retains its regions while changing their assets.

No SavedVariables migration or character-data change. Preserve the main-page theme preference and all prior UI features. Build and installation verification receipts are in releases/HunterTools-3.2.40-local-test-*.json.
