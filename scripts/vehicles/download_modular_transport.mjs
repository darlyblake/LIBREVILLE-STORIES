import { chromium } from "playwright";
import fs from "node:fs/promises";
import path from "node:path";

const packs = [
  {
    key: "motorcycles",
    url: "https://vinish.dev/free-3d-models/motorcycles",
    titles: [
      "Naked Street Bike", "Sports Bike", "V-Twin Cruiser", "Chopper",
      "Touring Motorcycle", "Adventure Motorcycle", "Enduro Motorcycle",
      "Cafe Racer", "Step-Through Scooter", "Pedal Moped",
      "Vintage Single Motorcycle", "Police Patrol Bike"
    ],
    audit: "motorcycle"
  },
  {
    key: "bicycles",
    url: "https://vinish.dev/free-3d-models/bicycles",
    titles: [
      "Road Bike", "29-inch Mountain Bike", "Enduro Bike", "BMX",
      "Step-Through City Bike with Basket", "Tandem Bike", "Fixie",
      "Beach Cruiser", "Folding Bike", "Electric Bike",
      "Front-Loading Cargo Bike", "Child Bike with Stabilizers"
    ],
    audit: "bicycle"
  },
  {
    key: "cargo-bikes",
    url: "https://vinish.dev/free-3d-models/cargo-bikes-and-trikes",
    titles: [
      "Box Delivery Trike", "Family Box Bike with Canopy",
      "Longtail Child Seat", "Ice Cream Trike", "Flatbed Trike with Crates",
      "Adult Tricycle", "Coffee Cart Trike", "Porteur Bike",
      "Dog Carrier Trike", "Market Long John"
    ],
    audit: "bicycle"
  },
  {
    key: "boats",
    url: "https://vinish.dev/free-3d-models/boats",
    titles: [
      "Speedboat", "Sailboat", "Wooden Rowboat", "Fishing Trawler",
      "Container Ship", "Jet Ski", "Submarine", "Kayak", "Rescue RIB"
    ],
    audit: "boat"
  }
];

function slugify(value) {
  return value.toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "");
}

function parseGlb(buffer, title) {
  if (buffer.length < 32 || buffer.toString("ascii", 0, 4) !== "glTF") {
    throw new Error("Invalid GLB header: " + title);
  }
  const version = buffer.readUInt32LE(4);
  const totalLength = buffer.readUInt32LE(8);
  if (version !== 2 || totalLength !== buffer.length) {
    throw new Error("Invalid GLB v2 length/header: " + title);
  }
  const jsonLength = buffer.readUInt32LE(12);
  const jsonType = buffer.readUInt32LE(16);
  if (jsonType !== 0x4e4f534a || 20 + jsonLength > buffer.length) {
    throw new Error("Invalid GLB JSON chunk: " + title);
  }
  return JSON.parse(buffer.toString("utf8", 20, 20 + jsonLength).trim());
}

function auditModel(json, kind, title) {
  const nodes = json.nodes || [];
  const names = nodes.map((n) => n.name || "").filter(Boolean);
  const normalized = names.map((n) => n.toLowerCase());
  const matches = (re) => normalized.filter((n) => re.test(n));
  if (names.length < 5) {
    throw new Error(title + " rejected: only " + names.length + " named nodes; likely merged or insufficiently articulated.");
  }

  let required = [];
  if (kind === "motorcycle") {
    required = [
      ["two wheel nodes", matches(/wheel|tire|tyre/).length >= 2],
      ["steering/fork or suspension component", matches(/fork|handlebar|steer|suspension|swingarm/).length >= 1]
    ];
  } else if (kind === "bicycle") {
    required = [
      ["two wheel nodes", matches(/wheel/).length >= 2],
      ["fork, crank, pedal or handlebar component", matches(/fork|crank|pedal|handlebar|steer/).length >= 1]
    ];
  } else {
    required = [
      ["independent marine moving component", matches(/motor|engine|propeller|rudder|boom|paddle|oar|steer|jet/).length >= 1]
    ];
  }

  const missing = required.filter(([, ok]) => !ok).map(([label]) => label);
  if (missing.length) {
    throw new Error(title + " rejected: missing " + missing.join(", ") +
      ". Named nodes: " + names.join(", "));
  }
  return { namedNodes: names.length, names };
}

const browser = await chromium.launch({ headless: true });
const page = await browser.newPage({ acceptDownloads: true });
page.setDefaultTimeout(30000);
const totals = {};

try {
  for (const pack of packs) {
    const out = path.join("assets/models/vehicles", pack.key);
    await fs.mkdir(out, { recursive: true });
    await page.goto(pack.url, { waitUntil: "domcontentloaded", timeout: 90000 });
    await page.locator("h1").waitFor({ state: "visible", timeout: 30000 });

    let passed = 0;
    for (const title of pack.titles) {
      console.log("Downloading", pack.key, title);
      const matchingAnchors = await page.locator("a").evaluateAll((anchors, wanted) =>
        anchors.map((a, index) => ({
          index,
          alt: Array.from(a.querySelectorAll("img")).map((img) => img.getAttribute("alt") || "").join(" "),
          text: (a.innerText || "").trim()
        })).filter((x) =>
          x.alt.toLowerCase().includes(wanted.toLowerCase()) ||
          x.text.toLowerCase().includes(wanted.toLowerCase())
        ).map((x) => x.index)
      , title);

      if (matchingAnchors.length) {
        await page.locator("a").nth(matchingAnchors[0]).click();
      } else {
        const imageIndex = await page.locator("img").evaluateAll((images, wanted) =>
          images.findIndex((img) => (img.getAttribute("alt") || "").toLowerCase().includes(wanted.toLowerCase()))
        , title);
        if (imageIndex >= 0) {
          await page.locator("img").nth(imageIndex).click();
        } else {
          const titleNode = page.getByText(title, { exact: true }).first();
          if (!(await titleNode.count())) throw new Error("Model card not found: " + title);
          await titleNode.click();
        }
      }

      const downloadLink = page.getByRole("link", { name: /Download GLB/i });
      await downloadLink.waitFor({ state: "visible", timeout: 45000 });
      const [download] = await Promise.all([
        page.waitForEvent("download", { timeout: 45000 }),
        downloadLink.click()
      ]);
      const target = path.join(out, slugify(title) + ".glb");
      await download.saveAs(target);
      const buffer = await fs.readFile(target);
      const json = parseGlb(buffer, title);
      const audit = auditModel(json, pack.audit, title);
      passed++;
      console.log("AUDIT OK:", pack.key, title, buffer.length, "bytes;", audit.namedNodes, "named nodes;", audit.names.join(" | "));
      await page.keyboard.press("Escape");
      await page.waitForTimeout(400);
    }

    const credits = [
      "Models by vinish.dev",
      "Source: " + pack.url,
      "Licence: Creative Commons Attribution 4.0 (CC BY 4.0)",
      "Use with attribution. Identify modifications where applicable."
    ].join("\n") + "\n";
    await fs.writeFile(path.join(out, "CREDITS.txt"), credits);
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

// Triggered after the workflow file was registered on the default branch.
