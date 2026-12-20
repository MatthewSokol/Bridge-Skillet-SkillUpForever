# Backlog

Work to pick from. One line per item: `- [ ] P<n> **Title:** what and why (source; level)`, P0 (fire) to P5 (parked).

## Inbox

- [ ] P1 **Bug: the Route and Shopping tabs overlap Skillet's own headers** (screenshot sitting 2026-12-20): with a tab open, "Route - Tailoring 109 / 150" draws on top of Skillet's list header ("Tailoring (13)"), and "Reagents (have / need)" / "Summary" on top of the selected recipe's name in the detail pane. Hide or cover Skillet's headers while a tab page shows. Blocks the tab screenshots (patch)

## Next

- [ ] P1 **First screenshots of the Route and Shopping tabs** #screenshot-retake: 2 shots, waiting for the overlap fix and the demo tour: the 2026-12-20 real-UI takes show the header overlap and the character name in Skillet's title bar. Reshoot from `/sksf demo shots`; they block the first Beta. (screenshot sweep 2026-12-19; level: none)
  - [ ] Shared setup: only Skillet, SkillUpForever, Bridge_Skillet_SkillUpForever, !BugGrabber and BugSack on; log in on a character with a profession SkillUp Forever has a route for, below max rank, tracked in SkillUp; indoors or facing a wall, out of combat. Skillet's title bar shows the character name: paint it out. Afterwards: addons, window positions and Auto Loot back
  - [ ] `docs/screenshots/route-tab.png`: the Route tab. Staging: `/run ChatFrame1:Clear()`, open the profession from the spellbook (Skillet opens), click Route on Skillet's bottom edge. Must show the whole Skillet window, first craft row highlighted gold, Reagents pane, Track, Vendor and Create
  - [ ] `docs/screenshots/shopping-tab.png`: the Shopping tab. Staging: click Shopping on Skillet's bottom edge. Must show the whole Skillet window, Gather / Vendor / Auction house groups, the Summary pane and Plan trip

- [ ] P1 **Demo tour (`/sksf demo`):** the global rules ask every mod for one, or a reason in CLAUDE.md; stage a made-up route and shopping list in the real tabs (minor)

- [ ] P2 **Welcome and What's new popups:** once after a fresh install or upgrade, with Take the tour (needs the demo tour; minor)

- [ ] P3 **GIF: a SkillUp click selects the recipe in Skillet** (#screenshot-retake): dropped from the quick sitting on 2026-12-19; record it in a later GIF sitting.

- [ ] P2 **Link Integrations to the CurseForge page:** when the first Beta publishes, set this bridge's `url` in Integrations' `Library.lua` to https://www.curseforge.com/wow/addons/integration-skillet-skillup-forever (project 1885631; patch)

- [ ] P4 **Gear and Buffs in Skillet:** SkillUp has no public API for its Gear and Buffs pages; ask its author for one (or a page-hosting API), then add them as tabs (phase 2 follow-up; minor)

## Later

## Done
