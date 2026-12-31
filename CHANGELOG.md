# Changelog

## [Unreleased]

### Fixed

- **No more stops while SkillUp plans:** the Route and Shopping tabs could stop the game for a second or two while SkillUp Forever was still planning its routes (after a login, opening a profession, new prices), even with Skillet closed. They now wait until SkillUp is done and show its last answer meanwhile; Vendor, Plan trip and route steps say so in chat if clicked too early.

## [1.0.0] - 2026-12-21

### Added
- **Demo tour:** `/sksf demo` walks through the Route and Shopping tabs on a made-up Alchemy route in Skillet's real window, with a small panel (Back, Next, End tour) and a DEMO label. Nothing is saved, and waypoints and trips are off in the tour.
- **Welcome and What's new popups:** once after a fresh install or an upgrade, with a Take the tour button. `/sksf whatsnew` shows it again.
- **LagLens reports:** with LagLens installed, its lag snapshots show how often the Route and Shopping tabs redraw and the slowest redraw in the last minute, recipe selections, and when Blizzard's window took over from Skillet. Optional: nothing changes without LagLens.

### Changed
- **Author:** shown as ViperXpyro in the AddOns list.
- **Dependencies on CurseForge:** Skillet and SkillUp Forever are listed as required, so addon managers install them with the bridge.

### Fixed
- **Tab titles no longer overlap Skillet:** with the Route or Shopping tab open, Skillet's list header and the selected recipe's name no longer show through behind the pane titles. `/sksf status` checks it.
- **Prices show on the Shopping tab:** item costs and the Summary total were blank on Forever; they now show in gold, silver and copper.
- **No more "item 765" rows or question-mark icons:** the Route and Shopping tabs redraw as soon as the game has an item's name, and craft steps show the crafted item's icon.

### Known issues
- **Not fully tested in game yet:** 1.0.0 shipped straight to Release. The demo tour and both tabs were seen working on made-up data; these still wait for a play test: crafting from Skillet stays in Skillet, the next route step is selected for Create, SkillUp clicks select the recipe in Skillet, the tabs on a real route and shopping list, Integrations' tab for this bridge, the What's new popup after an upgrade, and Take the tour with no profession open. Report anything odd in the CurseForge comments.

## [0.1.0] - 2026-12-19

### Changed
- **New name:** the bridge is now called "Integration: Skillet + SkillUp Forever" in the AddOns list and Esc > Options, the same name it uses on CurseForge. Settings are kept.
- **Settings in Esc > Options and Integrations:** the settings are now a page in Esc > Options > AddOns instead of a separate window. With the Integrations hub installed, `/sksf` opens this bridge's tab there, and Integrations can recommend the bridge to players who have the two addons it connects.

### Added
- **Flip log:** whenever Blizzard's Professions window takes over from Skillet, the bridge saves when and what caused it; `/sksf flips` shows the last five.
- **Skillet-only selection:** picking a recipe in Skillet no longer also selects it in Blizzard's hidden window, which can make the game refuse some crafts until `/reload`. A setting turns Skillet's own behavior back on.
- **SkillUp clicks open in Skillet:** clicking a recipe in SkillUp's Route, Gear, shopping list or tracker selects it in Skillet when Skillet is open on that profession, instead of "Open it from your spellbook".
- **Route tab on Skillet:** a Route tab along the bottom of Skillet's window shows SkillUp's route the way SkillUp's own page does: the steps with recipe icons in their skill-up colours on the left, the reagents with have / need bars on the right. The next craft is selected in Skillet, so Skillet's Create button makes it; click another craft step to pick it instead, or a train, buy or quest step to set SkillUp's waypoint. Track and Vendor work as on SkillUp's page.
- **Shopping tab on Skillet:** a Shopping tab lists what SkillUp's route still needs for the open profession, grouped by gather, vendor and auction house, with have / need bars and prices, plus a summary pane with the total. Plan trip sets SkillUp's waypoints to the vendors.
