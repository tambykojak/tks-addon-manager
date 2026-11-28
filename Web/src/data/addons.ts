import { existsSync, readdirSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";

export type Release = {
  version: string;
  title: string;
  date: string;
  notes: string[];
};

export type Addon = {
  name: string;
  slug: string;
  publicName: string;
  version: string;
  oneLiner: string;
  about: string;
  releases: Release[];
  icon: string | null;
  screenshot: string | null;
};

const workspace = resolve(fileURLToPath(new URL(".", import.meta.url)), "..", "..", "..");
const addonsDir = resolve(workspace, "Addons");
const sitePublic = resolve(workspace, "Web", "public");

function versionOf(tocPath: string): string {
  if (!existsSync(tocPath)) return "";
  for (const line of readFileSync(tocPath, "utf8").split(/\r?\n/)) {
    const match = line.match(/^##\s*Version:\s*(.+)$/i);
    if (match) return match[1].trim();
  }
  return "";
}

function parseConfig(text: string): { publicName: string; oneLiner: string; about: string } {
  const clean = text.replace(/^\uFEFF/, "");
  const lines = clean.split(/\r?\n/);
  const header: string[] = [];
  let body: string[] | null = null;
  for (const line of lines) {
    if (body === null) {
      if (line.trim() === "---") {
        body = [];
        continue;
      }
      header.push(line);
    } else {
      body.push(line);
    }
  }

  let publicName = "";
  let oneLiner = "";
  for (const line of header) {
    const split = line.indexOf(":");
    if (split === -1) continue;
    const key = line.slice(0, split).trim();
    const value = line.slice(split + 1).trim();
    if (key === "publicName" && !publicName) publicName = value;
    if (key === "oneLiner" && !oneLiner) oneLiner = value;
  }

  return { publicName, oneLiner, about: (body ?? []).join("\n").trim() };
}

function parseReleases(text: string): Release[] {
  const releases: Release[] = [];
  let current: Release | null = null;

  for (const raw of text.replace(/^\uFEFF/, "").split(/\r?\n/)) {
    const line = raw.trim();
    const heading = line.match(/^##\s+(.+)$/);
    if (heading) {
      if (current) releases.push(current);
      const [version, title = ""] = heading[1].split(/\s+—\s+/);
      current = { version: version.trim(), title: title.trim(), date: "", notes: [] };
      continue;
    }
    if (!current || line === "---" || !line) continue;
    if (line.startsWith("- ")) current.notes.push(line.slice(2).trim());
    else if (!current.date) current.date = line;
  }
  if (current) releases.push(current);
  return releases;
}

export function loadAddons(): Addon[] {
  if (!existsSync(addonsDir)) return [];

  const addons = readdirSync(addonsDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && !entry.name.startsWith("."))
    .map((entry) => {
      const name = entry.name;
      const dir = resolve(addonsDir, name);
      const configPath = resolve(dir, "tkam.config");
      const releasePath = resolve(dir, "RELEASE.md");
      const config = existsSync(configPath)
        ? parseConfig(readFileSync(configPath, "utf8"))
        : { publicName: "", oneLiner: "", about: "" };
      const version = versionOf(resolve(dir, `${name}.toc`));
      const iconFile = resolve(sitePublic, "icons", `${name}.png`);
      const shotFile = resolve(sitePublic, "screenshots", `${name}.png`);

      const addon: Addon = {
        name,
        slug: name.toLowerCase(),
        publicName: config.publicName || name,
        version,
        oneLiner: config.oneLiner,
        about: config.about,
        releases: existsSync(releasePath) ? parseReleases(readFileSync(releasePath, "utf8")) : [],
        icon: existsSync(iconFile) ? `/icons/${name}.png` : null,
        screenshot: existsSync(shotFile) ? `/screenshots/${name}.png` : null,
      };
      return addon;
    });

  addons.sort((a, b) => a.publicName.localeCompare(b.publicName, undefined, { sensitivity: "base" }));
  return addons;
}

export function findAddon(slug: string): Addon | undefined {
  return loadAddons().find((addon) => addon.slug === slug);
}
