# Backlog

Work to pick from. One line per item: `- [ ] P<n> **Title:** what and why (source; level)`, P0 (fire) to P5 (parked).

## Inbox


## Next

- [ ] P1 **First screenshots of the Route and Shopping tabs** #screenshot-retake: 2 shots, staged from the demo tour (made-up "Demo Crafter", Alchemy 62/150, so no name to paint out). They block the first Beta. (screenshot sweep 2026-12-19; level: none)
  - [ ] Shared setup: only Skillet, SkillUpForever, Bridge_Skillet_SkillUpForever, !BugGrabber and BugSack on; any character with any profession; indoors or facing a wall, out of combat. Afterwards: `/sksf demo off`; addons, window positions and Auto Loot back
  - [ ] `docs/screenshots/route-tab.png`: `/run ChatFrame1:Clear()`, open any profession (Skillet opens), `/sksf demo route`, then `/sksf demo shots` (hides the DEMO label and the tour panel), Print Screen. Must show the whole Skillet window, the first craft row gold, the Reagents pane with have / need bars, Track, Vendor and Create
  - [ ] `docs/screenshots/shopping-tab.png`: `/sksf demo shopping` (shots mode stays on), Print Screen. Must show the whole Skillet window, Gather / Vendor / Auction house groups, the Summary pane with the total and Plan trip

- [ ] P3 **GIF: a SkillUp click selects the recipe in Skillet** (#screenshot-retake): dropped from the quick sitting on 2026-12-19; record it in a later GIF sitting.

- [ ] P2 **Link Integrations to the CurseForge page:** when the first Beta publishes, set this bridge's `url` in Integrations' `Library.lua` to https://www.curseforge.com/wow/addons/integration-skillet-skillup-forever (project 1885631; patch)

- [ ] P4 **Gear and Buffs in Skillet:** SkillUp has no public API for its Gear and Buffs pages; ask its author for one (or a page-hosting API), then add them as tabs (phase 2 follow-up; minor)

## Later

## Done

- [x] P1 **Bug: the Route and Shopping tabs overlapped Skillet's own headers:** an opaque cover under each pane hides Skillet's list header and recipe name (2026-12-20)
- [x] P2 **Demo tour and Welcome / What's new popups** (2026-12-20)
