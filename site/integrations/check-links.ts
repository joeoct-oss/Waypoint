//
//  check-links.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { readdir, readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";

import type { AstroIntegration } from "astro";

import { brokenLinks, type BrokenLink, type SiteMap } from "./links/broken";
import { scanPage } from "./links/scan";

const INDEX = "index.html";

/** Returns the address the host serves a built file at. */
function addressOf(file: string): string {
  return "/" + (file.endsWith(INDEX) ? file.slice(0, -INDEX.length) : file);
}

/**
 * Returns every link of the built site that leads nowhere. It reads the pages twice, first
 * for their anchors and then for their links, so it never holds more than one page's links:
 * the full documentation is thousands of pages.
 */
async function checkSite(root: string, origin: string): Promise<[number, BrokenLink[]]> {
  const built = (await readdir(root, { recursive: true })).map((file) =>
    file.replaceAll("\\", "/"),
  );
  const pages = built.filter((file) => file.endsWith(".html"));
  const others = built.filter((file) => !file.endsWith(".html"));
  const read = async (file: string) => scanPage(await readFile(`${root}/${file}`, "utf8"));

  const site: SiteMap = { anchors: new Map(), files: new Set(others.map(addressOf)), origin };
  for (const file of pages) site.anchors.set(addressOf(file), (await read(file)).anchors);

  const broken: BrokenLink[] = [];
  for (const file of pages) {
    broken.push(...brokenLinks(addressOf(file), (await read(file)).links, site));
  }
  return [pages.length, broken];
}

/**
 * Stops the build when a page links to an address or an anchor the site doesn't have, so a
 * renamed guide or heading can't leave a dead link behind.
 */
export default function checkLinks(): AstroIntegration {
  let origin = "";
  return {
    name: "check-links",
    hooks: {
      "astro:config:done": ({ config }) => {
        origin = new URL(config.site ?? "http://localhost").origin;
      },
      "astro:build:done": async ({ dir, logger }) => {
        const [count, broken] = await checkSite(fileURLToPath(dir), origin);
        for (const { page, link, reason } of broken) logger.error(`${page}: ${link} (${reason})`);
        if (broken.length > 0) throw new Error(`${broken.length} links lead nowhere.`);
        logger.info(`Every link of ${count} pages leads somewhere.`);
      },
    },
  };
}
