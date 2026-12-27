//
//  tutorials.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { L10n } from "@/l10n";

type Chapter = keyof typeof L10n.tutorials.chapters;
type Tutorial = keyof typeof L10n.tutorials.list;

/**
 * The tutorials, by chapter. The package has none yet, so each is planned: the overview lists
 * it and links nowhere. A tutorial gets its own pages when the package ships it.
 */
export const tutorialChapters: { id: Chapter; tutorials: Tutorial[] }[] = [
  { id: "essentials", tutorials: ["first-route", "flow", "testing"] },
  { id: "further", tutorials: ["links"] },
];
