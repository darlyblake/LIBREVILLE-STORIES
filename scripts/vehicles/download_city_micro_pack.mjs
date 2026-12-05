import { chromium } from "playwright";
import fs from "node:fs/promises";
import path from "node:path";

const models = [
  ["kei-tall-wagon", "Kei Tall Wagon"],
  ["kei-hatchback", "Kei Hatchback"],
  ["five-door-city-car", "Five-Door City Car"],
  ["micro-two-seater", "Micro Two-Seater"],
  ["electric-micro-car", "Electric Micro Car"],
  ["two-tone-micro-car", "Two-Tone Micro Car"],
  ["kei-micro-van", "Kei Micro Van"],
  ["kei-wagon-roof-box", "Kei Wagon with Roof Box"],
  ["electric-city-hatch", "Electric City Hatch"],
  ["kei-truck", "Kei Truck"],
  ["kei-truck-canopy", "Kei Truck with Canopy"],
  ["kei-truck-crates", "Kei Truck with Crates"],
];
const out = "assets/models/vehicles/modular-city";
await fs.mkdir(out, { recursive: true });
const browser = await chromium.launch({ headless: true });
const page = await browser.newPage({ acceptDownloads: true });
try {
  await page.goto("https://vinish.dev/free-3d-models/city-and-micro-cars", { waitUntil: "domcontentloaded", timeout: 90000 });
  await page.waitForTimeout(2500);
  for (const [slug, title] of models) {
    console.log("Opening model:", title);
    const cardLink = page.getByRole("link", { name: new RegExp(title.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"), "i") }).first();
    await cardLink.click({ timeout: 20000 });
    const downloadButton = page.getByRole("link", { name: /Download GLB/i }).or(page.getByRole("button", { name: /Download GLB/i })).first();
    await downloadButton.waitFor({ state: "visible", timeout: 30000 });
    const [download] = await Promise.all([
      page.waitForEvent("download", { timeout: 30000 }),
      downloadButton.click()
    ]);
    const target = path.join(out, slug + ".glb");
    await download.saveAs(target);
    const buffer = await fs.readFile(target);
    if (buffer.length < 500000 || buffer.toString("ascii", 0, 4) !== "glTF") {
      throw new Error("Invalid or unexpectedly small GLB: " + title);
    }
    const jsonLength = buffer.readUInt32LE(12);
    const json = JSON.parse(buffer.toString("utf8", 20, 20 + jsonLength).trim());
    const names = (json.nodes || []).map(n => n.name || "").filter(Boolean);
    const has = (pattern) => names.some(n => pattern.test(n));
    const doorNodes = names.filter(n => /^(Door|Door_Rear|Sliding_Door)(_|$)/i.test(n));
    const wheelNodes = names.filter(n => /Wheel.*(Front|Rear)|Wheel_(FL|FR|RL|RR)/i.test(n));
    const missing = [];
    if (doorNodes.length < 2) missing.push("at least two independent door nodes");
    if (!has(/Steering[_ ]Wheel/i)) missing.push("steering wheel");
    if (wheelNodes.length < 4) missing.push("four independent wheel nodes");
    if (missing.length) throw new Error(title + " missing required node groups: " + missing.join(", ") + ". Found: " + names.join(", "));
    if (!has(/Door_Rear|Sliding_Door/i) && !["micro-two-seater","electric-micro-car","two-tone-micro-car","kei-truck","kei-truck-canopy","kei-truck-crates"].includes(slug)) {
      throw new Error(title + " has no separately named rear/sliding doors.");
    }
    console.log("AUDIT OK:", title, buffer.length, "bytes;", names.length, "named nodes");
    await page.keyboard.press("Escape");
    await page.waitForTimeout(700);
  }
  const credits = [
    "City and Micro Cars models by vinish.dev",
    "Source: https://vinish.dev/free-3d-models/city-and-micro-cars",
    "Licence: Creative Commons Attribution 4.0 (CC BY 4.0)",
    "Models are included with attribution; any modifications must be identified."
  ].join("\n") + "\n";
  await fs.writeFile(path.join(out, "CREDITS.txt"), credits);
} finally {
  await browser.close();
}
