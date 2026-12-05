import { chromium } from "playwright";
import fs from "node:fs/promises";
import path from "node:path";

const packs = [
  { key: "motorcycles", url: "https://vinish.dev/free-3d-models/motorcycles", count: 12, kind: "motorcycle" },
  { key: "bicycles", url: "https://vinish.dev/free-3d-models/bicycles", count: 12, kind: "bicycle" },
  { key: "cargo-bikes", url: "https://vinish.dev/free-3d-models/cargo-bikes-and-trikes", count: 10, kind: "bicycle" },
  { key: "boats", url: "https://vinish.dev/free-3d-models/boats", count: 9, kind: "boat" }
];

function parseGlb(buffer, label) {
  if (buffer.length < 32 || buffer.toString("ascii", 0, 4) !== "glTF") throw new Error("Invalid GLB header: " + label);
  if (buffer.readUInt32LE(4) !== 2 || buffer.readUInt32LE(8) !== buffer.length) throw new Error("Invalid GLB v2 length: " + label);
  const jsonLength = buffer.readUInt32LE(12);
  if (buffer.readUInt32LE(16) !== 0x4e4f534a || 20 + jsonLength > buffer.length) throw new Error("Invalid GLB JSON chunk: " + label);
  return JSON.parse(buffer.toString("utf8", 20, 20 + jsonLength).trim());
}

function audit(json, kind, label) {
  const names = (json.nodes || []).map(n => n.name || "").filter(Boolean);
  const low = names.map(n => n.toLowerCase());
  const has = re => low.some(n => re.test(n));
  if (names.length < 5) throw new Error(label + ": fewer than 5 named nodes (" + names.length + ")");
  if (kind === "motorcycle" && !(has(/wheel/) && has(/fork|steer|handlebar|swingarm/))) {
    throw new Error(label + ": expected independent wheels and fork/steering/swingarm nodes; got " + names.join(", "));
  }
  if (kind === "bicycle" && !(low.filter(n => /wheel/.test(n)).length >= 2 && has(/fork|crank|pedal|handlebar|steer/))) {
    throw new Error(label + ": expected two wheels and a fork/crank/pedal/handlebar node; got " + names.join(", "));
  }
  if (kind === "boat" && !has(/motor|engine|propeller|rudder|boom|paddle|oar|row|mast|sail|steer/)) {
    throw new Error(label + ": no independent marine moving component; got " + names.join(", "));
  }
  return names;
}

const browser = await chromium.launch({ headless: true });
const page = await browser.newPage();
const totals = {};
try {
  for (const pack of packs) {
    console.log("Inspecting source page:", pack.url);
    await page.goto(pack.url, { waitUntil: "domcontentloaded", timeout: 90000 });
    await page.waitForFunction(() => [...document.querySelectorAll("a[href]")].some(a => /\.glb(?:$|[?#])/i.test(a.href)), { timeout: 45000 });

    const links = await page.locator("a[href]").evaluateAll(anchors => {
      const seen = new Set();
      return anchors.map(a => a.href).filter(href => {
        if (!/\.glb(?:$|[?#])/i.test(href) || seen.has(href)) return false;
        seen.add(href);
        return true;
      });
    });
    if (links.length < pack.count) {
      throw new Error(pack.key + ": expected at least " + pack.count + " direct GLB links, found " + links.length);
    }

    const out = path.join("assets/models/vehicles", pack.key);
    await fs.mkdir(out, { recursive: true });
    let passed = 0;
    for (const url of links.slice(0, pack.count)) {
      const fileName = path.basename(new URL(url).pathname);
      const label = fileName.replace(/\.glb$/i, "").replace(/[-_]+/g, " ");
      const response = await fetch(url, { redirect: "follow" });
      if (!response.ok) throw new Error("Download failed " + response.status + ": " + url);
      const buffer = Buffer.from(await response.arrayBuffer());
      const json = parseGlb(buffer, label);
      const nodes = audit(json, pack.kind, label);
      await fs.writeFile(path.join(out, fileName), buffer);
      passed++;
      console.log("AUDIT OK:", pack.key, fileName, buffer.length, "bytes;", nodes.length, "named nodes;", nodes.join(" | "));
    }

    await fs.writeFile(path.join(out, "CREDITS.txt"),
      "Models by vinish.dev\nSource: " + pack.url + "\nLicence: Creative Commons Attribution 4.0 (CC BY 4.0)\nUse with attribution; identify modifications where applicable.\n");
    totals[pack.key] = passed;
  }
  console.log("ALL PACKS PASSED:", JSON.stringify(totals));
} catch (error) {
  await fs.mkdir("vehicle-pack-debug", { recursive: true });
  await page.screenshot({ path: "vehicle-pack-debug/failure.png", fullPage: true }).catch(() => {});
  await fs.writeFile("vehicle-pack-debug/failure.html", await page.content().catch(() => "")).catch(() => {});
  throw error;
} finally {
  await browser.close();
}
