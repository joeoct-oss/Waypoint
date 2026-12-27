//
//  file-header.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The comment lines a source file opens with, up to the blank line that ends them. */
const openingComment = /^(?:\/\/[^\n]*\n)+\n/;

/** A source file's code as a page shows it, without the header that names its author. */
export function withoutFileHeader(source: string): string {
  return source.replace(openingComment, (comment) =>
    comment.includes("Created by ") ? "" : comment,
  );
}
