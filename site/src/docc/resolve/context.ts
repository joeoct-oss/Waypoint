//
//  context.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { Archive } from "../archive";
import { DOCS_ROOT } from "../links";
import type { RawPage, RawReference } from "../raw";
import { Anchors } from "./anchors";
import { headingAnchors } from "./headings";

/**
 * One page being read from DocC's data. It stops the build, naming the page, when the data
 * holds something the site doesn't know or a link that leads to no page, so nothing goes
 * missing from a page unseen.
 */
export class PageContext {
  readonly raw: RawPage;
  /** The ids of the page. Its headings have theirs from the start, and the rest take free ones. */
  readonly anchors: Anchors;
  private codeCount = 0;

  /**
   * @param codePrefix Starts the ids of the page's panels of code, for a page that shows the
   *   code of two pages.
   */
  constructor(
    readonly archive: Archive,
    readonly path: string,
    private readonly codePrefix = "code",
  ) {
    const raw = archive.pages.get(path);
    if (!raw) throw new Error(`${path}: the archive has no such page`);
    this.raw = raw;
    this.anchors = new Anchors(headingAnchors(raw));
  }

  /** Returns the error that stops the build, naming the page. */
  fail(problem: string): Error {
    return new Error(`${this.path}: ${problem}`);
  }

  /** Returns what the data says about a page or name this page mentions. */
  reference(identifier: string): RawReference {
    const reference = this.raw.references[identifier];
    if (!reference) throw this.fail(`DocC has no reference for ${identifier}`);
    const address = reference.url?.split("#", 1)[0] ?? "";
    if (address.startsWith(`${DOCS_ROOT}/`) && !this.archive.pages.has(address)) {
      throw this.fail(`it links to ${reference.url}, which has no page`);
    }
    return reference;
  }

  /** Returns the id of the page's next panel of code, which its copy button names. */
  nextCodeId(): string {
    this.codeCount += 1;
    return this.anchors.take(`${this.codePrefix}-${this.codeCount}`);
  }
}
