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
  const minimumNamedNodes = kind === "boat" ? 2 : 5;
  if (names.length < minimumNamedNodes) throw new Error(label + ": fewer than " + minimumNamedNodes + " named nodes for " + kind + " (" + names.length + ")");
  if (kind === "motorcycle" && !(has(/wheel/) && has(/fork|steer|handlebar|swingarm/))) {
    throw new Error(label + ": expected independent wheels and fork/steering/swingarm nodes; got " + names.join(", "));
  }
  if (kind === "bicycle" && !(low.filter(n => /wheel/.test(n)).length >= 2 && has(/fork|crank|pedal|handlebar|steer/))) {
    throw new Error(label + ": expected two wheels and a fork/crank/pedal/handlebar node; got " + names.join(", "));
  }
  if (kind === "boat" && !has(/motor|engine|propeller|rudder|boom|paddle|oar|row|mast|sail|steer|handlebar|throttle|impeller|waterjet/)) {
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
    // Category cards are lazy-loaded. Scroll through the entire page before
    // collecting model slugs; otherwise only the first visible cards appear.
    let previousHeight = 0;
    for (let pass = 0; pass < 16; pass++) {
      const height = await page.evaluate(() => document.documentElement.scrollHeight);
      await page.evaluate(y => window.scrollTo(0, y), height);
      await page.waitForTimeout(450);
      const nextHeight = await page.evaluate(() => document.documentElement.scrollHeight);
      if (nextHeight === previousHeight && pass > 3) break;
      previousHeight = nextHeight;
    }
    await page.evaluate(() => window.scrollTo(0, 0));
    await page.waitForTimeout(500);
    // Some pages expose direct GLB anchors; others expose preview images
    // and populate the viewer download link lazily.
    await page.waitForFunction(
      () => [...document.querySelectorAll("a[href]")].some(a => /\.glb(?:$|[?#])/i.test(a.href)),
      { timeout: 12000 }
    ).catch(() => {});

    let links = await page.locator("a[href]").evaluateAll(anchors => {
      const seen = new Set();
      return anchors.map(a => a.href).filter(href => {
        if (!/\.glb(?:$|[?#])/i.test(href) || seen.has(href)) return false;
        seen.add(href);
        return true;
      });
    });

    // Fallback: derive official GLB filenames from category preview images.
    if (links.length < pack.count) {
      const category = new URL(pack.url).pathname.split("/").filter(Boolean).at(-1);
      const slugs = await page.evaluate(() => {
        const found = new Set();
        const add = raw => {
          try {
            const url = new URL(raw, location.href);
            if (!url.hostname.endsWith("vinish-models.pages.dev")) return;
            const file = decodeURIComponent(url.pathname.split("/").pop() || "");
            if (/\.webp$/i.test(file)) found.add(file.replace(/\.webp$/i, ""));
          } catch {}
        };
        for (const image of document.querySelectorAll("img")) {
          for (const attr of ["src", "data-src", "data-lazy-src", "data-original", "srcset"]) {
            const value = image.getAttribute(attr);
            if (value) value.split(",").forEach(part => add(part.trim().split(/\s+/)[0]));
          }
          if (image.currentSrc) add(image.currentSrc);
        }
        // Include model preview URLs embedded in script/state/HTML attributes.
        const html = document.documentElement.innerHTML;
        for (const match of html.matchAll(/https?:\\?\/\\?\/vinish-models\\?\.pages\\?\.dev\\?\/[^"'\\s<>]+?\\.webp/gi)) {
          add(match[0].replaceAll("\\/", "/").replaceAll("\\u002F", "/"));
        }
        return [...found];
      });
      const derived = slugs.map(slug =>
        "https://models.vinish.dev/" + category + "/" + encodeURIComponent(slug) + ".glb"
      );
      links = [...new Set([...links, ...derived])];
      console.log("Derived GLB URLs from preview images:", category, derived.length);
    }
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
