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

import { brokenLinks } from "./links/broken";
import { scanPage, type ScannedPage } from "./links/scan";

const INDEX = "index.html";

/** Returns the address the host serves a built file at. */
function addressOf(file: string): string {
  return "/" + (file.endsWith(INDEX) ? file.slice(0, -INDEX.length) : file);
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
        const root = fileURLToPath(dir);
        const pages = new Map<string, ScannedPage>();
        const files = new Set<string>();
        for (const file of await readdir(root, { recursive: true })) {
          const path = file.replaceAll("\\", "/");
          if (path.endsWith(".html")) {
            pages.set(addressOf(path), scanPage(await readFile(`${root}/${path}`, "utf8")));
          } else files.add(`/${path}`);
        }
        const broken = brokenLinks(pages, files, origin);
        for (const { page, link, reason } of broken) logger.error(`${page}: ${link} (${reason})`);
        if (broken.length > 0) throw new Error(`${broken.length} links lead nowhere.`);
        logger.info(`Every link of ${pages.size} pages leads somewhere.`);
      },
    },
  };
}
