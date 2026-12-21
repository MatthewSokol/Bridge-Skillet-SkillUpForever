# Integration: Skillet + SkillUp Forever

Level your professions with SkillUp Forever without ever leaving Skillet. SkillUp's route and shopping list become tabs on Skillet's window, the next craft is already selected, and the window stops flipping to Blizzard's Professions window.

![The Route tab: SkillUp's route in Skillet, the next craft already selected](docs/screenshots/route-tab.png)

## What makes Integration: Skillet + SkillUp Forever different

- SkillUp Forever draws its pages on Blizzard's Professions window, which Skillet hides. This puts its route and shopping list inside Skillet instead, so you never switch windows.
- The next craft on the route is selected for you: press Skillet's own Create button and keep going.
- It only uses SkillUp Forever's public API and Skillet's own functions. It never changes either addon's saved settings, and keeps working when either one updates.
- When Blizzard's window does take over, it records what caused it (`/sksf flips`), so a flip can be tracked down instead of guessed at.

## Features

- **Route tab:** SkillUp's skill-up route for the open profession, laid out like SkillUp's own page. Steps on the left with recipe icons in their skill-up colours and the next one highlighted. Reagents on the right with have / need bars. Click a craft step to select it in Skillet, or a train, buy or quest step to set a waypoint.
- **Shopping tab:** what the route still needs, grouped by gather, vendor and auction house, with prices and a total. Plan trip sets waypoints to the vendors.
- **SkillUp clicks open in Skillet:** clicking a recipe in SkillUp's tracker, Route, Gear or shopping list selects it in Skillet, instead of asking you to open the profession from your spellbook.
- **Skillet-only selection:** picking a recipe in Skillet no longer also selects it in Blizzard's hidden window, which can make the game refuse some crafts until `/reload`. A setting turns Skillet's own behaviour back on.
- **Flip log:** whenever Blizzard's window takes over, the bridge saves when and what caused it. `/sksf flips` shows the last five.

SkillUp's Gear and Buffs pages have no public API yet, so they stay in Blizzard's window.

![The Shopping tab: what the route still needs, by gather, vendor and auction house](docs/screenshots/shopping-tab.png)

## How to use

1. Install it next to Skillet and SkillUp Forever, and restart the game.
2. Open a profession. Skillet shows Recipes, Route and Shopping tabs along its bottom edge.
3. Click **Route**: the next craft is selected, so Skillet's **Create** button makes it. Click any other craft step to pick that one instead.
4. Click **Shopping** for what to buy or gather, or **Recipes** to go back to Skillet's own list.

New here? Open any profession and type `/sksf demo` for a two-minute tour on a made-up route.

## Game versions

WoW Forever (interface 16001). Needs Skillet and SkillUp Forever.

## Within the game's rules

The bridge never crafts, casts or buys anything. Crafting stays on Skillet's own buttons, one press per craft, and the route's buttons only select recipes, set waypoints and change SkillUp's tracking.

## Commands

- `/sksf` - settings (also `/sksf settings`, `/sksf options`, and `/skillbridge`)
- `/sksf status` - what the bridge can see
- `/sksf flips` - the last times the window flipped, and why
- `/sksf log off|basic|verbose` - chat logging
- `/sksf demo` - a short tour on a made-up route (`demo next`, `back`, `off`)
- `/sksf whatsnew` - what's new in this version
- `/sksf help` - this list

## Works with Integrations

[Integrations](https://github.com/MatthewSokol/Integrations) (`/intg`) gathers your bridges in one window, shows this bridge's settings on its own tab, and recommends bridges for the addons you have. It's optional: this bridge works the same without it.

<!-- feature-status:start -->
## Feature status

### Released

- **Demo tour:** `/sksf demo` walks through the Route and Shopping tabs on a made-up Alchemy route in Skillet's real window, with a small panel (Back, Next, End tour) and a DEMO label. Nothing is saved, and waypoints and trips are off in the tour.
- **Welcome and What's new popups:** once after a fresh install or an upgrade, with a Take the tour button. `/sksf whatsnew` shows it again.
- **LagLens reports:** with LagLens installed, its lag snapshots show how often the Route and Shopping tabs redraw and the slowest redraw in the last minute, recipe selections, and when Blizzard's window took over from Skillet. Optional: nothing changes without LagLens.
- **Flip log:** whenever Blizzard's Professions window takes over from Skillet, the bridge saves when and what caused it; `/sksf flips` shows the last five.
- **Skillet-only selection:** picking a recipe in Skillet no longer also selects it in Blizzard's hidden window, which can make the game refuse some crafts until `/reload`. A setting turns Skillet's own behavior back on.
- **SkillUp clicks open in Skillet:** clicking a recipe in SkillUp's Route, Gear, shopping list or tracker selects it in Skillet when Skillet is open on that profession, instead of "Open it from your spellbook".
- **Route tab on Skillet:** a Route tab along the bottom of Skillet's window shows SkillUp's route the way SkillUp's own page does: the steps with recipe icons in their skill-up colours on the left, the reagents with have / need bars on the right. The next craft is selected in Skillet, so Skillet's Create button makes it; click another craft step to pick it instead, or a train, buy or quest step to set SkillUp's waypoint. Track and Vendor work as on SkillUp's page.
- **Shopping tab on Skillet:** a Shopping tab lists what SkillUp's route still needs for the open profession, grouped by gather, vendor and auction house, with have / need bars and prices, plus a summary pane with the total. Plan trip sets SkillUp's waypoints to the vendors.

<!-- feature-status:end -->

## Support

Report bugs and ideas in the CurseForge comments. `/sksf status` and `/sksf flips` show what to include.

## License

MIT
