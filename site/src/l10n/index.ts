//
//  index.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { answers } from "./en/answers";
import { code, footer, topBar } from "./en/chrome";
import { docs } from "./en/docs";
import { examples } from "./en/examples";
import { landing } from "./en/landing";
import { meta } from "./en/meta";
import { notFound } from "./en/not-found";
import { tutorials } from "./en/tutorials";

/**
 * Every word the site shows that the package's documentation doesn't already hold. A component
 * reads a word as `L10n.landing.lead` and holds no sentence of its own. To add a language,
 * copy the `en` folder, translate the values, and pick the folder here.
 */
export const L10n = {
  meta,
  topBar,
  footer,
  code,
  landing,
  docs,
  examples,
  tutorials,
  notFound,
  answers,
};
