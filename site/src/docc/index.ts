//
//  index.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The package's documentation as DocC built it, read into what the site's pages show. */

export { loadArchive, type Archive } from "./archive";
export { ancestors, flat, moduleOf, type Entry } from "./entries";
export { signOf, type Family } from "./kinds";
export { anchorHref, DOCS_ROOT, pageHref } from "./links";
export type * from "./model";
export { resolveArticleSection } from "./resolve/article-section";
export { resolvePage, trailOf } from "./resolve/page";
