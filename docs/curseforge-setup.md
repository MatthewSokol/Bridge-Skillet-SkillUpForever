# CurseForge setup for Integration: Skillet + SkillUp Forever

## 1 Create the project (your account)

CurseForge > Create Project > World of Warcraft > Addon. Then send the Project ID back: it goes in the TOC as `## X-Curse-Project-ID`, and in Integrations' library so its Get buttons link here instead of a search. The project can stay unpublished until the first Beta.

| Field | Value |
| --- | --- |
| 1.1 Name | Integration: Skillet + SkillUp Forever |
| 1.2 Slug | integration-skillet-skillup-forever (free: checked 2026-12-18) |
| 1.3 Summary | Keeps you in Skillet while you level professions with SkillUp Forever: its route and shopping list as Skillet tabs, and no window flips. |
| 1.4 Game version / flavor | WoW Forever (1.60.1, interface 16001) |
| 1.5 Primary category | Professions |
| 1.6 Other categories | none |
| 1.7 License | MIT |
| 1.8 Description | Paste `README.md` from the title down |
| 1.9 Logo | `docs/icon.png` (400x400), made from the prompt in section 3 |
| 1.10 Relations | Required dependencies: Skillet, SkillUp Forever. Optional: Integrations |

## 2 Why this name

- 2.1 **"Integration:" is the family name.** Every bridge starts with it, so the series reads as one set next to the Integrations hub, and a CurseForge search for "integration" lists them together. "Bridge" alone collides with an existing Forever addon called Bridge.
- 2.2 **Both addon names, spelled as their own pages spell them.** Players search for the addons they already have ("skillet skillup"), and CurseForge's Relevancy sort favours words in the name. 38 characters.
- 2.3 **" + " instead of "<>".** CurseForge strips angle brackets from slugs and may sanitize them in names, and "Skillet<>SkillUp" is one search token where "Skillet + SkillUp" is two. In game the TOC title can match exactly (see 5.1).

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

Three images, each with its caption as the CurseForge image title. Check each for your character's name (Skillet's title bar, a crafter or queue owner) and hide it.

| Id | Shot | Caption |
| --- | --- | --- |
| 4.1 | Skillet open with the Route tab: SkillUp's route, the next craft selected, Create in reach | SkillUp's route as a Skillet tab: the next craft is already selected. |
| 4.2 | Skillet's Shopping tab with SkillUp's shopping list | The shopping list for the open profession, right in Skillet. |
| 4.3 | Clicking a recipe in SkillUp's tracker selects it in Skillet | Click a recipe in SkillUp and Skillet selects it. |

## 5 Later

- 5.1 In-game title: rename `## Title` to match the listing (and teach Integrations to recognise the new prefix).
- 5.2 A demo tour (`/sksf demo`) and its shots mode are needed by the house rules; the bridge has none yet. Its Route and Shopping tabs need SkillUp data, so a demo would stage a made-up route.
