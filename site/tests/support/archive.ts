//
//  archive.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";

import { readArchive, type Archive } from "@/docc/archive";
import type { RawIndexNode, RawPage } from "@/docc/raw";

/** What a test says about a page; the rest of DocC's data is filled in. */
export type PageSketch = Partial<Omit<RawPage, "metadata">> & { metadata: RawPage["metadata"] };

/** Returns a reference to a page of the archive, as DocC writes one. */
export function topic(url: string, title: string) {
  return { type: "topic", kind: "symbol", role: "symbol", title, url };
}

/** Writes a DocC archive of the given pages and index to a new folder, and reads it. */
export function archiveOf(pages: Record<string, PageSketch>, index: RawIndexNode[]): Archive {
  const folder = mkdtempSync(path.join(tmpdir(), "archive-"));
  const write = (file: string, data: unknown) => {
    mkdirSync(path.dirname(path.join(folder, file)), { recursive: true });
    writeFileSync(path.join(folder, file), JSON.stringify(data));
  };
  for (const [url, sketch] of Object.entries(pages)) {
    write(`data${url}.json`, {
      identifier: { url: `doc://site${url}` },
      references: {},
      ...sketch,
    });
  }
  const root = { type: "root", title: "Documentation", path: "/documentation", children: index };
  write("index/index.json", { interfaceLanguages: { swift: [root] } });
  return readArchive(folder);
}
