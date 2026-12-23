# CurseForge audit

Every change made to this project's CurseForge pages through the browser: the plan, the backup, the approvals, what was done and the review. Append only; entries are kept at least 2 weeks (wow-mod-seo `references/curseforge-ui.md` §5).

## 2026-12-20: GitHub social link and source (plan section 16)

- **Plan:** CurseForge update plan page, section 16 "GitHub links" (project 1885631): General → Social Links → Add Socials → Github: https://github.com/MatthewSokol/Bridge-Skillet-SkillUpForever; Source → Source Code: GitHub, https://github.com/MatthewSokol/Bridge-Skillet-SkillUpForever; Automatic Packaging stays "No automatic packaging". The repo was private; it was made public 2026-12-20 on the user's go-ahead in chat ("Yes, make public"), after a privacy scan of its files, full history, issues, PRs and every committed image (Windows OCR) found no real names, emails, paths or secrets.
- **Approved:** all 15 rows of section 16 ticked and "Proceed with UI driven update" clicked 2026-12-20 17:58 UTC (ticked content matched each row's hash).
- **Backup:** `docs/curseforge-backup/2026-12-20/links.json`: social links and source settings as read at 17:58 UTC, before the change (no social links; source not public).
- **Done (2026-12-20, finished by 18:07 UTC):** sign-in checked first; social link added and General saved ("Changes saved successfully"); source set to GitHub with the repo URL and saved. Read back: social link GitHub (type 13) https://github.com/MatthewSokol/Bridge-Skillet-SkillUpForever; source host GitHub, https://github.com/MatthewSokol/Bridge-Skillet-SkillUpForever, no automatic packaging.
- **Not done:** nothing.
- **Validation:** pending: the validation page, checked in incognito.

## 2026-12-21: gallery, description, default relations (1.0.0)

- **Plan:** approval page "Skillet + SkillUp Forever CurseForge update" (project 1885631), rows 1.1 upload route-tab.png (title "Route tab", featured), 1.2 upload shopping-tab.png (title "Shopping tab"), 1.3 replace the description with the README as of 1.0.0 (images from the public GitHub repo), 1.4 default relation Skillet (445339) Required Dependency, 1.5 default relation SkillUp Forever (1705762) Required Dependency.
- **Approved:** all 5 rows ticked 2026-12-21 20:23:22 UTC, "Proceed with UI driven update" clicked 20:23:33 UTC; each ticked hash matched its row's content.
- **Backup:** `docs/curseforge-backup/2026-12-21/description.md` (the live description, read at 18:23 UTC and re-checked identical just before the change). Gallery and default relations were empty, so nothing else to back up.
- **Done (2026-12-21, by about 20:45 UTC):** sign-in checked first. Both images uploaded in order through the Media tab's own picker, titles and captions set, Route tab featured; the server lists exactly these two (Route tab index 1 featured, Shopping tab index 2). Description pasted one paragraph per line (77 lines, all matched before saving), "Changes saved successfully"; after a reload every word and link matches, with CurseForge's usual reformatting (`-` bullets shown as `*`, the two `feature-status` HTML comments dropped). Both default relations added as Required Dependency, saved, and read back after a reload.
- **Surprise, no harm:** the first scripted image drop hit the page-wide zip drop zone and opened the Upload New File form with the PNG in it. Nothing was submitted: the form was discarded and the Files list still shows only 0.1.0 and 1.0.0. The images then went through the Media tab's own Add media picker.
- **Not done:** nothing.
- **Validation (2026-12-22):** the user reported the validation page done; the page stored no outcomes or notes, so there were no Manually fixed or Try again rows to act on. Claude re-checked the public pages: Gallery (2) with both captions in order, Relations shows Skillet and SkillUp Forever as Required Dependency, and the logged-out project data carries the new description with both image links. Closed.
