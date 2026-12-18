# Integration: Skillet + SkillUp Forever

A small World of Warcraft: Forever addon that lets you stay in **Skillet** while using **SkillUp Forever**, instead of the window flipping between Skillet and Blizzard's Professions window.

- **Skillet-only selection:** picking a recipe in Skillet no longer also selects it in Blizzard's hidden window. That hidden selection can make the game refuse some crafts until `/reload`. A setting turns Skillet's own behavior back on.
- **SkillUp clicks open in Skillet:** clicking a recipe in SkillUp's Route, Gear, shopping list or tracker selects it in Skillet, when Skillet is open on that profession.
- **Route and Shopping tabs:** tabs along the bottom of Skillet's window show SkillUp's route and shopping list for the open profession, laid out like SkillUp's own pages, while Skillet's Create and Queue buttons stay in reach. The next craft on the route is selected in Skillet, so Create makes it. SkillUp's Gear and Buffs pages have no public API, so they stay in Blizzard's window.
- **Flip log:** whenever Blizzard's window does take over, the bridge saves when and what caused it. `/sksf flips` shows the last five.

Needs Skillet and SkillUp Forever.

## Commands

- `/sksf` - settings (also `/sksf settings`, `/sksf options`, and `/skillbridge`)
- `/sksf status` - what the bridge can see
- `/sksf flips` - the last times the window flipped, and why
- `/sksf log off|basic|verbose` - chat logging
- `/sksf help` - this list

## Works with Integrations

[Integrations](https://github.com/MatthewSokol/Integrations) (`/intg`) gathers your bridges in one window, shows this bridge's settings on its own tab, and recommends bridges for the addons you have. It's optional: this bridge works the same without it.

## License

MIT
