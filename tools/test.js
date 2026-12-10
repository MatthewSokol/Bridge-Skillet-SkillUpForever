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

console.log(failed ? `${failed} failed` : "all passed");
process.exit(failed ? 1 : 0);
