# Release testing checklist

A standing checklist: each unit of work adds its group under 2, so it always holds everything the next release needs tested. Every row starts with an outline id. `auto executed` rows Claude runs; untagged rows are yours, in game. A problem written on a row is a failed test and blocks the release unless you defer it.

**Waiting since the last release** (none yet: the first will be 0.1.0): **3 changes, 20 rows.**

## 1 Automated · 0 / 1

- [x] 1.1 `pipeline.js loop` passes (bracket check, `node tools/test.js`, install, installed copy verified) `auto executed · after each change` [beta] [P1]

## 2 Stop the flip to Blizzard's window · 0 / 8

- [ ] 2.1 After a full game restart, `/sksf status` says Skillet and SkillUp Forever are ready, Skillet-only selection is on and SkillUp clicks open in Skillet, with no red lines and no Lua errors [backlog] [P3]
- [ ] 2.2 Open a profession: Skillet shows, and Blizzard's window doesn't stay up. `/sksf flips` records nothing for a plain open [backlog] [P3]
- [ ] 2.3 Pick a recipe in Skillet and craft it with Skillet's Create button: it crafts and the window stays Skillet [backlog] [P3]
- [ ] 2.4 Craft a potion (or another recipe that used to be refused) from Skillet without a `/reload` first: it crafts [backlog] [P3]
- [ ] 2.5 With Skillet open on a profession, click one of that profession's learned recipes in SkillUp's tracker or Route: Skillet selects it, and no "Open ... from your spellbook" line appears [backlog] [P3]
- [ ] 2.6 Click an unlearned recipe the same way: chat says it isn't in Skillet's list, and nothing else happens [backlog] [P4]
- [ ] 2.7 If the window still flips to Blizzard's at any point, `/sksf flips` lists it with an addon file in "by:" (tell Claude, it reads the details from disk) [backlog] [P3]
- [ ] 2.8 `/sksf` opens the settings; the chat logging dropdown and "Also select recipes in Blizzard's window" keep their choice after `/reload` [backlog] [P3]

## 3 Route and Shopping tabs on Skillet · 0 / 7

- [ ] 3.1 Open a profession: Skillet has Recipes, Route and Shopping tabs along its bottom edge, Recipes selected, and Skillet looks as before [backlog] [P3]
- [ ] 3.2 Route looks like SkillUp's own Route page: steps with recipe icons in skill-up colours on the left, the next one highlighted gold, reagents with have / need bars on the right, your rank in the title [backlog] [P3]
- [ ] 3.3 With Route open, the highlighted next step is selected in Skillet: pressing Skillet's Create makes it. Clicking another craft step selects that one instead, and the tab stays on Route [backlog] [P3]
- [ ] 3.4 Clicking a train or buy step on Route sets a waypoint (map or TomTom arrow) [backlog] [P4]
- [ ] 3.5 Shopping lists the route's reagents under Gather, Vendor or Auction house with have/need and prices; hovering a row shows the item tooltip [backlog] [P3]
- [ ] 3.6 On a profession SkillUp doesn't track, Shopping says so and "Track it" fills the list [backlog] [P4]
- [ ] 3.7 Switching profession while on Route or Shopping redraws the page for the new profession; Escape still closes Skillet [backlog] [P3]

## 4 Settings in Esc > Options and Integrations · 0 / 4

- [ ] 4.1 After a full game restart, Esc > Options > AddOns lists "Integration: Skillet + SkillUp Forever" with the Chat logging dropdown and the status lines; a choice there sticks after `/reload` [backlog] [P3]
- [ ] 4.2 With Integrations installed, `/sksf` and `/sksf settings` open Integrations on this bridge's tab, showing the same page [backlog] [P3]
- [ ] 4.3 With Integrations disabled, `/sksf settings` opens Esc > Options on this bridge's page [backlog] [P4]
- [ ] 4.4 With this bridge disabled but both its addons enabled, Integrations' Recommended tab lists it under Ready to connect [backlog] [P4]

## 5 Demo tour and popups · 0 / 5

- [ ] 5.1 With a profession open, `/sksf demo`: the tour panel sits beside Skillet with a DEMO label on the window; Route shows the made-up Alchemy route 62 / 150, Skillet's title says Demo Crafter; Next walks to Shopping; End tour puts your own route and title back [backlog] [P3]
- [ ] 5.2 After a full game restart, the What's new popup shows once with the 1.0.0 lines; `/reload` doesn't show it again [backlog] [P3]
- [ ] 5.3 With no profession open, click Take the tour (`/sksf whatsnew`): chat says to open a profession, and opening one starts the tour [backlog] [P3]
- [ ] 5.4 Closing Skillet during the tour ends it, and chat says your route is back [backlog] [P3]
- [ ] 5.5 In the tour, hovering a reagent shows only its name and "Made-up tour data", and Plan trip says it's off in the tour [backlog] [P3]

## 6 No stops while SkillUp plans (fix) · 0 / 3

- [ ] 6.1 With a tracked First Aid or Tailoring route: open it in Skillet, click Route, close Skillet with Escape, then type `/run SkillUpForever.API.ObservePrices("test",{[2589]=99})`: the game doesn't stop (1.0.0 stopped for a second or more). The made-up price is gone after the next /reload [release] [P2]
- [ ] 6.2 Within a minute of a login or /reload, open a profession and click Route, then Shopping: no stop; the page says SkillUp is planning and fills in by itself [release] [P2]
- [ ] 6.3 Craft five items with Route open: the route follows within a few seconds [release] [P2]
