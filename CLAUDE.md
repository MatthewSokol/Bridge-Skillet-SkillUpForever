# Bridge: Skillet<>SkillUp Forever

WoW **Forever** addon (interface 16001). The addon lives in `Bridge_Skillet_SkillUpForever/`; `README.md` documents it.

Bridges between two addons are named `Bridge: A<>B` (TOC title); the folder is `Bridge_A_B`, since Windows folder names can't hold `<`, `>` or `:`.

## Workflow

Follow the `wow-mod-dev` skill after every edit. Debug: `/sksf log verbose`, `/sksf status`, `/sksf flips`.

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill.

## Rules

- Read the other addons' data and call their own functions only. Never write to `SkilletDB` (or Skillet's per-character tables) or `SkillUpForeverDB`.
- Every hook checks that the function it wraps exists, and `/sksf status` says when one is missing.
- Crafting stays on Skillet's own buttons: one press, one craft. The bridge never casts or crafts.
- Never move, rescale or re-anchor Blizzard's `ProfessionsFrame` itself: it's a protected UI panel and that taints it.
- No real character, guild or realm names anywhere in the repo.
