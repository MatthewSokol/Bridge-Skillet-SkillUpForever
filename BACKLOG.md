# Backlog

Work to pick from. One line per item: `- [ ] P<n> **Title:** what and why (source; level)`, P0 (fire) to P5 (parked).

## Inbox

- [ ] P2 **Route and Shopping tabs stop the game while SkillUp plans:** each redraw asked SkillUp directly, and a busy SkillUp plans every route in the asking frame (1 to 2.6 s); SkillUp change notices kept redrawing even with Skillet closed. Fix on `fix/ask-skillup-when-idle`: ask only when SkillUp is idle and keep the last answer until then (Perf Tuning; patch)


## Next

- [ ] P3 **GIF: a SkillUp click selects the recipe in Skillet** (#screenshot-retake): dropped from the quick sitting on 2026-12-19; record it in a later GIF sitting.

- [ ] P2 **Link Integrations to the CurseForge page:** when the first Beta publishes, set this bridge's `url` in Integrations' `Library.lua` to https://www.curseforge.com/wow/addons/integration-skillet-skillup-forever (project 1885631; patch)

- [ ] P4 **Gear and Buffs in Skillet:** SkillUp has no public API for its Gear and Buffs pages; ask its author for one (or a page-hosting API), then add them as tabs (phase 2 follow-up; minor)

## Later

## Done

- [x] P1 **First screenshots of the Route and Shopping tabs** #screenshot-retake: `docs/screenshots/route-tab.png` and `shopping-tab.png`, staged from `/sksf demo shots` (2026-12-21)
- [x] P1 **Bug: the Route and Shopping tabs overlapped Skillet's own headers:** an opaque cover under each pane hides Skillet's list header and recipe name (2026-12-20)
- [x] P2 **Demo tour and Welcome / What's new popups** (2026-12-20)
