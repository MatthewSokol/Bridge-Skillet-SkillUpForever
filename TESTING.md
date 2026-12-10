# Release testing checklist

A standing checklist: each unit of work adds its group under 2, so it always holds everything the next release needs tested. Every row starts with an outline id. `auto executed` rows Claude runs; untagged rows are yours, in game. A problem written on a row is a failed test and blocks the release unless you defer it.

**Waiting since the last release** (none yet: the first will be 0.1.0): **1 change, 9 rows.**

## 1 Automated · 0 / 1

- [ ] 1.1 `pipeline.js loop` passes (bracket check, `node tools/test.js`, install, installed copy verified) `auto executed · after each change` [beta]

## 2 Stop the flip to Blizzard's window · 0 / 8

- [ ] 2.1 After a full game restart, `/sksf status` says Skillet and SkillUp Forever are ready, Skillet-only selection is on and SkillUp clicks open in Skillet, with no red lines and no Lua errors [beta]
- [ ] 2.2 Open a profession: Skillet shows, and Blizzard's window doesn't stay up. `/sksf flips` records nothing for a plain open [beta]
- [ ] 2.3 Pick a recipe in Skillet and craft it with Skillet's Create button: it crafts and the window stays Skillet [beta]
- [ ] 2.4 Craft a potion (or another recipe that used to be refused) from Skillet without a `/reload` first: it crafts [beta]
- [ ] 2.5 With Skillet open on a profession, click one of that profession's learned recipes in SkillUp's tracker or Route: Skillet selects it, and no "Open ... from your spellbook" line appears [beta]
- [ ] 2.6 Click an unlearned recipe the same way: chat says it isn't in Skillet's list, and nothing else happens [release]
- [ ] 2.7 If the window still flips to Blizzard's at any point, `/sksf flips` lists it with an addon file in "by:" (tell Claude, it reads the details from disk) [beta]
- [ ] 2.8 `/sksf` opens the settings; the chat logging dropdown and "Also select recipes in Blizzard's window" keep their choice after `/reload` [release]
