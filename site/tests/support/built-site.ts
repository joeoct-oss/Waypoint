//
//  built-site.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";

import checkLinks from "../../integrations/check-links";

/** Writes the files of a built site to a new folder and returns the errors its link check logs. */
export async function linkErrors(files: Record<string, string>): Promise<string[]> {
  const folder = mkdtempSync(path.join(tmpdir(), "site-"));
  for (const [file, text] of Object.entries(files)) {
    mkdirSync(path.dirname(path.join(folder, file)), { recursive: true });
    writeFileSync(path.join(folder, file), text);
  }
  const errors: string[] = [];
  const logger = { error: (message: string) => errors.push(message), info: () => undefined };
  const build = { dir: pathToFileURL(`${folder}/`), logger };
  const { hooks } = checkLinks();
  // The hooks read only these parts of what Astro hands them.
  await hooks["astro:config:done"]?.({ config: { site: "https://example.test" } } as never);
  await Promise.resolve(hooks["astro:build:done"]?.(build as never)).catch(() => undefined);
  return errors;
}
