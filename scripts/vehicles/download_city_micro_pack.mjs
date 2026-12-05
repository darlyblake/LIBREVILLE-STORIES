import { chromium } from "playwright";
import fs from "node:fs/promises";
import path from "node:path";

const pageUrl = "https://vinish.dev/free-3d-models/city-and-micro-cars";
const models = [
  ["kei-tall-wagon", "Kei Tall Wagon", "sliding"],
  ["kei-hatchback", "Kei Hatchback", "rear"],
  ["five-door-city-car", "Five-Door City Car", "rear"],
  ["micro-two-seater", "Micro Two-Seater", "none"],
  ["electric-micro-car", "Electric Micro Car", "none"],
  ["two-tone-micro-car", "Two-Tone Micro Car", "none"],
  ["kei-micro-van", "Kei Micro Van", "sliding"],
  ["kei-wagon-roof-box", "Kei Wagon with Roof Box", "sliding"],
  ["electric-city-hatch", "Electric City Hatch", "rear"],
  ["kei-truck", "Kei Truck", "none"],
  ["kei-truck-canopy", "Kei Truck with Canopy", "none"],
  ["kei-truck-crates", "Kei Truck with Crates", "none"],
];

const out = "assets/models/vehicles/modular-city";
await fs.mkdir(out, { recursive: true });

const browser = await chromium.launch({ headless: true });
const page = await browser.newPage({ acceptDownloads: true });
page.setDefaultTimeout(30000);

try {
  await page.goto(pageUrl, { waitUntil: "domcontentloaded", timeout: 90000 });
  await page.locator("h1").waitFor({ state: "visible", timeout: 30000 });

  // The cards do NOT expose the model title as the link's accessible name.
  // Each card instead has an image whose alt text contains the title and a
  // link labelled only "3D view". Resolve the card through that image alt.
  for (const [slug, title, rearDoorKind] of models) {
    console.log("Opening model:", title);

    const cardIndexes = await page.locator("a").evaluateAll((anchors, wantedTitle) => {
      return anchors
        .map((anchor, index) => ({
          index,
          alt: Array.from(anchor.querySelectorAll("img"))
            .map((img) => img.getAttribute("alt") || "")
            .join(" "),
          text: (anchor.innerText || "").trim(),
        }))
        .filter((entry) =>
          entry.alt.toLowerCase().includes(wantedTitle.toLowerCase()) ||
          entry.text.toLowerCase().includes(wantedTitle.toLowerCase())
        )
        .map((entry) => entry.index);
    }, title);

    if (cardIndexes.length > 0) {
      await page.locator("a").nth(cardIndexes[0]).click();
    } else {
      // Some page revisions render the model image outside an anchor and
      // attach the viewer action to the card container. Click its image or
      // title text so the card's delegated click handler receives the event.
      const image = page.locator("img").filter({ has: page.locator("xpath=..") });
      const matchingImage = page.locator("img").evaluateAll((images, wantedTitle) =>
        images.findIndex((img) => (img.getAttribute("alt") || "").toLowerCase().includes(wantedTitle.toLowerCase()))
      , title);
      const imageIndex = await matchingImage;
      if (imageIndex >= 0) {
        await page.locator("img").nth(imageIndex).click();
      } else {
        const titleText = page.getByText(title, { exact: true }).first();
        if (await titleText.count()) {
          await titleText.click();
        } else {
          const diagnostics = await page.locator("h1,h2,h3,h4,img,button").evaluateAll((els) =>
            els.map((el) => ({ tag: el.tagName, text: (el.innerText || "").trim(), alt: el.getAttribute("alt"), title: el.getAttribute("title"), src: el.getAttribute("src") }))
          );
          throw new Error('Could not locate model card "' + title + '". Page elements: ' + JSON.stringify(diagnostics));
        }
      }
    }
    const downloadLink = page.getByRole("link", { name: /Download GLB/i });
    await downloadLink.waitFor({ state: "visible", timeout: 45000 });

    const [download] = await Promise.all([
      page.waitForEvent("download", { timeout: 45000 }),
      downloadLink.click(),
    ]);

    const target = path.join(out, slug + ".glb");
    await download.saveAs(target);
    const buffer = await fs.readFile(target);

    if (buffer.length < 500000 || buffer.toString("ascii", 0, 4) !== "glTF") {
      throw new Error("Invalid or unexpectedly small GLB: " + title);
    }

    const jsonLength = buffer.readUInt32LE(12);
    const jsonEnd = 20 + jsonLength;
    if (jsonEnd > buffer.length) throw new Error("Corrupt GLB JSON chunk: " + title);
    const json = JSON.parse(buffer.toString("utf8", 20, jsonEnd).trim());
    const names = (json.nodes || []).map((node) => node.name || "").filter(Boolean);
    const has = (pattern) => names.some((name) => pattern.test(name));

    const doorNodes = names.filter((name) => /door/i.test(name));
    const wheelNodes = names.filter((name) => /wheel_(front|rear)/i.test(name));
    const missing = [];

    if (doorNodes.length < 2) missing.push("at least two independent door nodes");
    if (!has(/steering[_ ]wheel/i)) missing.push("steering wheel node");
    if (wheelNodes.length < 4) missing.push("four independent wheel nodes");

    if (rearDoorKind === "rear" && !has(/door[_ ]rear/i)) {
      missing.push("independent rear doors");
    }
    if (rearDoorKind === "sliding" && !has(/sliding[_ ]door/i)) {
      missing.push("independent sliding doors");
    }

    if (missing.length) {
      throw new Error(
        title + " failed modular-node audit: " + missing.join(", ") +
        ". Found nodes: " + names.join(", ")
      );
    }

    console.log(
      "AUDIT OK:", title, buffer.length, "bytes;",
      names.length, "named nodes;",
      doorNodes.length, "door nodes;",
      wheelNodes.length, "wheel nodes"
    );

    // Close the viewer overlay and return to the model grid before next card.
    await page.keyboard.press("Escape");
    await page.waitForTimeout(500);
  }

  const credits = [
    "City and Micro Cars models by vinish.dev",
    "Source: " + pageUrl,
    "Licence: Creative Commons Attribution 4.0 (CC BY 4.0)",
    "Models are included with attribution; any modifications must be identified."
  ].join("\n") + "\n";
  await fs.writeFile(path.join(out, "CREDITS.txt"), credits);
  console.log("All 12 models downloaded and passed the modular-node audit.");
} catch (error) {
  await page.screenshot({ path: path.join(out, "workflow-debug.png"), fullPage: true }).catch(() => {});
  await fs.writeFile(path.join(out, "workflow-debug.html"), await page.content().catch(() => "")).catch(() => {});
  throw error;
} finally {
  await browser.close();
}
