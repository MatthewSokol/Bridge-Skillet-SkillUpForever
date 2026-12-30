# Backlog

Work to pick from. One line per item: `- [ ] P<n> **Title:** what and why (source; level)`, P0 (fire) to P5 (parked).

## Inbox

- [ ] P3 **Possible freeze while SkillUp is planning:** `RoutePage.lua` (`api.Professions`) and `ShoppingPage.lua` (`api.ShoppingList`) ask SkillUp at every redraw, and SkillUp then plans every profession in that frame instead of in its 2 ms background slices; the AltStable bridge froze ~3 s this way. Not seen here yet. **Check first:** on a low-skill character, `/reload` and open the Route tab within the first minute; a freeze makes it P2 (`redrawWorstMs` in the next LagLens snapshot gives the length). **Fix if it does:** ask only when SkillUp is idle and keep the last answer until then (AltStable's `ns.SkillUpIdle` / `ns.Ask`; patch and FINDINGS.md from Perf Tuning, 2026-12-29, in its scratch folder `bridge-skillup-freeze-2026-12-29`). (Perf Tuning report; patch)


## Next

- [ ] P3 **GIF: a SkillUp click selects the recipe in Skillet** (#screenshot-retake): dropped from the quick sitting on 2026-12-19; record it in a later GIF sitting.

- [ ] P2 **Link Integrations to the CurseForge page:** when the first Beta publishes, set this bridge's `url` in Integrations' `Library.lua` to https://www.curseforge.com/wow/addons/integration-skillet-skillup-forever (project 1885631; patch)

- [ ] P4 **Gear and Buffs in Skillet:** SkillUp has no public API for its Gear and Buffs pages; ask its author for one (or a page-hosting API), then add them as tabs (phase 2 follow-up; minor)

## Later

## Done

- [x] P1 **First screenshots of the Route and Shopping tabs** #screenshot-retake: `docs/screenshots/route-tab.png` and `shopping-tab.png`, staged from `/sksf demo shots` (2026-12-21)
- [x] P1 **Bug: the Route and Shopping tabs overlapped Skillet's own headers:** an opaque cover under each pane hides Skillet's list header and recipe name (2026-12-20)
- [x] P2 **Demo tour and Welcome / What's new popups** (2026-12-20)
