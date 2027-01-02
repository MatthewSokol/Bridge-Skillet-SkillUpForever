// Repo tests (pipeline stage "test"), runnable without the game or a Lua interpreter:
//   1. every file the TOC lists exists, and every .lua file is listed;
//   2. the bridge never writes Skillet's or SkillUp Forever's saved data.
const fs = require("fs");
const path = require("path");

const dir = path.join(__dirname, "..", "Bridge_Skillet_SkillUpForever");
let failed = 0;
const test = (name, fn) => {
  try { fn(); console.log("  ok   " + name); } catch (e) { failed++; console.log("  FAIL " + name + ": " + e.message); }
};

const toc = fs.readFileSync(path.join(dir, "Bridge_Skillet_SkillUpForever.toc"), "utf8");
const listed = toc.split(/\r?\n/).map((l) => l.trim()).filter((l) => l && !l.startsWith("#"));
const lua = fs.readdirSync(dir).filter((f) => f.endsWith(".lua"));

test("TOC lists only files that exist", () => {
  for (const f of listed) if (!fs.existsSync(path.join(dir, f))) throw new Error(f + " is missing");
});
test("every .lua file is in the TOC", () => {
  for (const f of lua) if (!listed.includes(f)) throw new Error(f + " is not listed");
});
test("no writes to Skillet's or SkillUp's saved data", () => {
  const bad = /\b(SkilletDB|SkilletDBPC|SkilletWho|SkilletMemory|SkilletProfile|SkillUpForeverDB)\b[^\n=]*[^=~<>]=[^=]/;
  for (const f of lua) {
    fs.readFileSync(path.join(dir, f), "utf8").split(/\r?\n/).forEach((line, i) => {
      if (!line.trim().startsWith("--") && bad.test(line)) throw new Error(`${f}:${i + 1}: ${line.trim()}`);
    });
  }
});

test("follows the Integrations bridge pattern", () => {
  const field = (k) => (toc.match(new RegExp("^## " + k + ": *(.+?)\\s*$", "m")) || [])[1];
  const title = field("Title");
  if (!/^Integration: .+ \+ .+$/.test(title || "")) throw new Error("Title isn't Integration: A + B");
  const bridged = (field("X-Bridge") || "").split(/\s*,\s*/).filter(Boolean);
  const deps = (field("Dependencies") || "").split(/\s*,\s*/).filter(Boolean);
  if (bridged.length !== 2 || bridged.some((f) => !deps.includes(f))) throw new Error("X-Bridge must name the two Dependencies");
  if (!/^\/\w+$/.test(field("X-Bridge-Command") || "")) throw new Error("X-Bridge-Command is missing");
  const core = fs.readFileSync(path.join(dir, "Core.lua"), "utf8");
  if (!core.includes('local TITLE = "' + title + '"')) throw new Error("the Options page isn't named after the Title");
  if (!/RegisterCanvasLayoutCategory\(f, TITLE\)/.test(core)) throw new Error("no Options page registered");
  if (!core.includes("Integrations.Open(ADDON_NAME)")) throw new Error("settings don't open the Integrations tab");
});

// The demo and the popups (wow-mod-dev demo.md and whats-new.md).
const read = (f) => fs.readFileSync(path.join(dir, f), "utf8");
test("screenshot mode is dev only", () => {
  if (!/#@do-not-package@\r?\nDemoShots\.lua\r?\n#@end-do-not-package@/.test(toc)) throw new Error("DemoShots.lua isn't in the TOC's do-not-package block");
  if (!/\$devOnly = @\("DemoShots\.lua"\)/.test(fs.readFileSync(path.join(__dirname, "..", "package.ps1"), "utf8"))) throw new Error("package.ps1 ships DemoShots.lua");
});
test("item tooltips go through ns.ItemTooltip (no real tooltips on demo rows)", () => {
  for (const f of lua) read(f).split(/\r?\n/).forEach((line, i) => {
    if (/SetItemByID/.test(line) && !/function ns\.ItemTooltip|return tip:SetItemByID\(itemID\)/.test(line)) throw new Error(`${f}:${i + 1}`);
  });
});
test("the pages read SkillUp through ns.Source()", () => {
  for (const f of ["RoutePage.lua", "ShoppingPage.lua"]) {
    const code = read(f).split(/\r?\n/).filter((l) => !l.trim().startsWith("--")).join("\n");
    if (/SkillUpForever\.API/.test(code)) throw new Error(f + " reads SkillUpForever.API directly");
  }
});
test("SkillUp's planning calls only go out while it's idle (a busy SkillUp plans in the asking frame)", () => {
  for (const f of lua.filter((f) => f !== "Demo.lua")) {
    const lines = read(f).split(/\r?\n/);
    lines.forEach((line, i) => {
      if (line.trim().startsWith("--")) return;
      if (/api\.(Professions|ShoppingList)\(/.test(line) && !/ns\.Ask\(/.test(line)) throw new Error(`${f}:${i + 1} asks SkillUp without ns.Ask`);
      if (/api\.ShoppingTrip\(/.test(line) && !/ns\.SkillUpIdle\(\)/.test(lines.slice(Math.max(0, i - 3), i).join("\n"))) throw new Error(`${f}:${i + 1} plans a trip without ns.SkillUpIdle`);
      if (/api\.Navigate\(/.test(line) && !/ns\.RouteFresh\(\)/.test(lines.slice(Math.max(0, i - 2), i).join("\n"))) throw new Error(`${f}:${i + 1} navigates without ns.RouteFresh`);
    });
  }
});
test("the tabs redraw only while Skillet's window is open (host:IsShown stays true when Skillet hides)", () => {
  read("Tabs.lua").split(/\r?\n/).forEach((line, i) => {
    if (/host:IsShown\(\)/.test(line) && !/ns\.SkilletOpen\(\)/.test(line)) throw new Error(`Tabs.lua:${i + 1}`);
  });
});
test("What's new: versions descending, X.Y.Z, lines of 90 characters or less", () => {
  const block = read("WhatsNew.lua").match(/ns\.WhatsNew = \{([\s\S]*?)\n\}/)[1];
  const versions = [...block.matchAll(/v = "([^"]+)"/g)].map((m) => m[1]);
  if (!versions.length) throw new Error("no entries");
  const num = (v) => v.split(".").reduce((a, n) => a * 1000 + Number(n), 0);
  versions.forEach((v, i) => {
    if (!/^\d+\.\d+\.\d+$/.test(v)) throw new Error(v + " isn't X.Y.Z");
    if (i && num(v) >= num(versions[i - 1])) throw new Error("not newest first at " + v);
  });
  for (const m of block.matchAll(/^\s+"([^"]*)"/gm)) if (m[1].length > 90) throw new Error("too long: " + m[1]);
});

test("tab panes cover Skillet's whole region, title strip included", () => {
  const tabs = fs.readFileSync(path.join(dir, "Tabs.lua"), "utf8");
  const place = (tabs.match(/local function Place\(pane, region\)([\s\S]*?)\nend/) || [])[1];
  if (!place) throw new Error("no Place(pane, region) in Tabs.lua");
  if (!/:SetAllPoints\(region\)/.test(place)) throw new Error("the cover doesn't fill the whole region");
  if (!/SetColorTexture\([^)]*, 1\)/.test(place)) throw new Error("the cover isn't opaque");
  if (!/CreateFrame\("Frame", nil, pane:GetParent\(\)\)/.test(place)) throw new Error("the cover isn't the page's child (it must hide with the page)");
  for (const side of ["Left", "Right"]) {
    if (!new RegExp("function ns\\.Tabs\\." + side + "\\(pane\\) Place\\(").test(tabs)) throw new Error("ns.Tabs." + side + " skips Place");
  }
  for (const f of lua) {
    if (f === "Tabs.lua") continue;
    const src = fs.readFileSync(path.join(dir, f), "utf8");
    if (/SkilletSkillListParent|SkilletReagentParent/.test(src.replace(/--[^\n]*/g, ""))) throw new Error(f + " anchors to Skillet's regions itself; use ns.Tabs.Left/Right");
  }
});

test("every demo item has a name to show before the client caches it", () => {
  const demo = fs.readFileSync(path.join(dir, "Demo.lua"), "utf8");
  const names = new Set([...((demo.match(/local NAMES = \{([\s\S]*?)\n\}/) || [])[1] || "").matchAll(/\[(\d+)\]/g)].map((m) => m[1]));
  if (!names.size) throw new Error("no NAMES table in Demo.lua");
  const used = [...demo.matchAll(/Craft\(\d+, (\d+)|Reagent\((\d+)|itemID = (\d+)/g)].map((m) => m[1] || m[2] || m[3]);
  const missing = used.filter((id) => !names.has(id));
  if (missing.length) throw new Error("no name for item " + [...new Set(missing)].join(", "));
});

test("coins and item names go through ns.Money and ns.ItemName", () => {
  for (const f of lua) {
    if (f === "Core.lua") continue;
    const src = fs.readFileSync(path.join(dir, f), "utf8").replace(/--[^\n]*/g, "");
    if (/GetCoinTextureString/.test(src)) throw new Error(f + " formats coins itself (Forever has it in C_CurrencyInfo only)");
    if (/GetItemNameByID/.test(src)) throw new Error(f + " reads item names itself; use ns.ItemName");
  }
});

console.log(failed ?`${failed} failed` : "all passed");
process.exit(failed ? 1 : 0);
