# CurseForge setup for Integration: Skillet + SkillUp Forever

## 1 Create the project (your account)

Created: project **1885631**, https://www.curseforge.com/wow/addons/integration-skillet-skillup-forever (unpublished until the first Beta). The ID is in the TOC as `## X-Curse-Project-ID`, and once the first Beta publishes, the page's URL goes in Integrations' `Library.lua` (`url`, nil until then) so its Get buttons link here instead of a search.

| Field | Value |
| --- | --- |
| 1.1 Name | Integration: Skillet + SkillUp Forever |
| 1.2 Slug | integration-skillet-skillup-forever (free: checked 2026-12-18) |
| 1.3 Summary | Keeps you in Skillet while you level professions with SkillUp Forever: its route and shopping list as Skillet tabs, and no window flips. |
| 1.4 Game version / flavor | WoW Forever (1.60.1, interface 16001) |
| 1.5 Primary category | Professions |
| 1.6 Other categories | none |
| 1.7 License | MIT |
| 1.8 Description | Paste `README.md` from the first paragraph down (the page shows the name already) |
| 1.9 Logo | `docs/icon.png` (400x400, made from section 3's prompt; source in `docs/icon-source.png`, in game `Icon.tga`) |
| 1.10 Relations | Required dependencies: Skillet, SkillUp Forever. Optional: Integrations |

## 2 Why this name

- 2.1 **"Integration:" is the family name.** Every bridge starts with it, so the series reads as one set next to the Integrations hub, and a CurseForge search for "integration" lists them together. "Bridge" alone collides with an existing Forever addon called Bridge.
- 2.2 **Both addon names, spelled as their own pages spell them.** Players search for the addons they already have ("skillet skillup"), and CurseForge's Relevancy sort favours words in the name. 38 characters.
- 2.3 **" + " instead of "<>".** CurseForge strips angle brackets from slugs and may sanitize them in names, and "Skillet<>SkillUp" is one search token where "Skillet + SkillUp" is two. The in-game title in the AddOns list is the same.

## 3 Logo prompt for ChatGPT

Same badge as the Integrations icon, so the family matches. Send the Integrations icon (`docs/icon.png` in the Integrations repo) along with the prompt as the style reference.

```
Create a square game-addon icon for a World of Warcraft addon called "Integration: Skillet + SkillUp Forever". It connects a tradeskill window addon (a skillet) with a profession-leveling guide (a route that climbs skill levels). Attached is the icon of its parent addon, Integrations: match its badge, rim, lighting and painting style exactly, so the two look like one family.

Subject: on the left, a small cast-iron frying pan in warm gold and dark iron; on the right, a rising path of three steps or an upward arrow in cool sky blue, like a skill climbing. Between them, a small gold-and-blue chain link (the Integrations motif) joins the two.
Style: World of Warcraft UI icon art. Painterly but clean, slightly embossed metal, soft rim light, in the spirit of Blizzard's profession and item icons without copying any real one, and without copying either addon's own logo.
Composition: centered, bold silhouettes, fills about 80% of the frame. It must stay readable at 16x16 pixels, so no fine detail, no text, no letters, no logos.
Background: a dark charcoal-brown round badge with a thin bronze rim, on a fully transparent background.
Output: 1024x1024 PNG with an alpha channel, square, no drop shadow outside the badge.
```

Send me the image: I'll make `docs/icon.png` (400x400), `Icon.tga` (64x64) for the AddOns list, and `docs/icon-source.png`.

## 4 Screenshots

Two images (trimmed for a quick sitting), each with its caption as the CurseForge image title, staged with the demo: open any profession, `/sksf demo route` (or `shopping`), then `/sksf demo shots`. The title then says Demo Crafter; still check each image for real names (chat, nameplates) and hide them.

| Id | Shot | Caption |
| --- | --- | --- |
| 4.1 | `docs/screenshots/route-tab.png`: Skillet open with the Route tab: SkillUp's route, the next craft selected, Create in reach | SkillUp's route as a Skillet tab: the next craft is already selected. |
| 4.2 | `docs/screenshots/shopping-tab.png`: Skillet's Shopping tab with SkillUp's shopping list | The shopping list for the open profession, right in Skillet. |

## 5 Later

- 5.1 A demo tour (`/sksf demo`) and its shots mode are needed by the house rules; the bridge has none yet. Its Route and Shopping tabs need SkillUp data, so a demo would stage a made-up route.
