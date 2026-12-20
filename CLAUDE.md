# Integration: Skillet + SkillUp Forever

WoW **Forever** addon (interface 16001). The addon lives in `Bridge_Skillet_SkillUpForever/`; `README.md` documents it.

Bridges between two addons are named `Integration: A + B` (TOC title, and the CurseForge name); the folder stays `Bridge_A_B`, since folder names can't hold `:` and renaming the folder would lose saved settings.

Bridges follow the Integrations pattern (`C:\Users\Matt\code\Integrations`, README "For bridge authors"): `## X-Bridge` names the two folders, `## X-Bridge-Command` the slash command, the settings are an Esc > Options page named exactly after the TOC title (registered at PLAYER_LOGIN), and `/sksf settings` calls `Integrations.Open(<folder>)` when Integrations is loaded. `tools/test.js` checks it.

## Workflow

Follow the `wow-mod-dev` skill after every edit. Debug: `/sksf log verbose`, `/sksf status`, `/sksf flips`.

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill.

## Rules

- Read the other addons' data and call their own functions only. Never write to `SkilletDB` (or Skillet's per-character tables) or `SkillUpForeverDB`.
- Every hook checks that the function it wraps exists, and `/sksf status` says when one is missing.
- Crafting stays on Skillet's own buttons: one press, one craft. The bridge never casts or crafts.
- Never move, rescale or re-anchor Blizzard's `ProfessionsFrame` itself: it's a protected UI panel and that taints it.
- No real character, guild or realm names anywhere in the repo.

## Demo

`/sksf demo` (Demo.lua data, Tour.lua panel) runs in Skillet's real window, so it needs any profession open (with none, it waits for Skillet to open). While it runs, `ns.Source()` gives the tabs a made-up SkillUp API, and Skillet's title and rank bar show "Demo Crafter" and Alchemy 62/150 (drawn text only, never Skillet's data). `/sksf demo shots` (DemoShots.lua, dev only) hides the DEMO label and the panel.

| Scenario | Shows | Screenshot |
| --- | --- | --- |
| tabs | the Recipes, Route and Shopping tabs | none |
| route / craft / reagents | Route: steps in skill-up colours, next craft gold, reagents with have / need bars | `docs/screenshots/route-tab.png` (`/sksf demo route`, then `demo shots`) |
| shopping | Shopping list by source, Summary with the total | `docs/screenshots/shopping-tab.png` (`/sksf demo shopping`, then `demo shots`) |
| clicks | Recipes tab; explains SkillUp clicks and `/sksf flips` (a click, not stageable) | none |
