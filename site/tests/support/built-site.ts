//
//  built-site.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";

import checkLinks from "../../integrations/check-links";

/** Writes the files of a built site to a folder. */
function writeSite(folder: string, files: Record<string, string>): void {
  for (const [file, text] of Object.entries(files)) {
    mkdirSync(path.dirname(path.join(folder, file)), { recursive: true });
    writeFileSync(path.join(folder, file), text);
  }
}

/** Returns the errors the link check logs for a built site of these files. */
export async function linkErrors(files: Record<string, string>): Promise<string[]> {
  const folder = mkdtempSync(path.join(tmpdir(), "site-"));
  const errors: string[] = [];
  const logger = { error: (message: string) => errors.push(message), info: () => undefined };
  const build = { dir: pathToFileURL(`${folder}/`), logger };
  const { hooks } = checkLinks();
  try {
    writeSite(folder, files);
    // The hooks read only these parts of what Astro hands them.
    await hooks["astro:config:done"]?.({ config: { site: "https://example.test" } } as never);
    await hooks["astro:build:done"]?.(build as never);
  } catch (error) {
    // The check stops the build once it has logged a broken link. Any other error is a crash.
    if (errors.length === 0) throw error;
  } finally {
    rmSync(folder, { recursive: true, force: true });
  }
  return errors;
}
