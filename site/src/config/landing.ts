//
//  landing.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { withoutFileHeader } from "@/code/file-header";
import type { IconName } from "@/components/base/icons";
import log from "@/content/snippets/log.txt?raw";
import route from "@/content/snippets/route.swift?raw";
import router from "@/content/snippets/router.swift?raw";
import test from "@/content/snippets/test.swift?raw";

import type { GuideId } from "./site";

/** The start page's feature cards, in order. Each leads to its guide and is named in `l10n`. */
export const features: { id: GuideId; icon: IconName }[] = [
  { id: "routes", icon: "route" },
  { id: "stack", icon: "stack" },
  { id: "flows", icon: "flows" },
  { id: "links", icon: "link" },
  { id: "testing", icon: "test" },
  { id: "events", icon: "log" },
];

export interface Snippet {
  id: "route" | "router" | "test" | "log";
  /** The file's name as the panel shows it; none for the log, which is no file. */
  fileName?: string;
  language: "swift" | "text";
  code: string;
}

/** The code the start page shows, one tab each, from the files in content/snippets. */
export const snippets: Snippet[] = [
  {
    id: "route",
    fileName: "ProductRoute.swift",
    language: "swift",
    code: withoutFileHeader(route),
  },
  { id: "router", fileName: "Checkout.swift", language: "swift", code: withoutFileHeader(router) },
  {
    id: "test",
    fileName: "ProductModelTests.swift",
    language: "swift",
    code: withoutFileHeader(test),
  },
  { id: "log", language: "text", code: log },
];
