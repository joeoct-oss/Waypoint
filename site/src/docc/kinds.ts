//
//  kinds.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** Whether a page is a type, a member of one, or a guide: it picks the colour of its sign. */
export type Family = "type" | "member" | "article";

interface Sign {
  letter: string;
  family: Family;
}

const type = (letter: string): Sign => ({ letter, family: "type" });
const member = (letter: string): Sign => ({ letter, family: "member" });

/** The letter a list shows for each kind of symbol. */
const signs: Record<string, Sign> = {
  class: type("C"),
  struct: type("S"),
  enum: type("E"),
  protocol: type("P"),
  typealias: type("T"),
  associatedtype: type("T"),
  extension: type("X"),
  method: member("M"),
  init: member("M"),
  op: member("M"),
  subscript: member("M"),
  property: member("V"),
  case: member("V"),
};

const article: Sign = { letter: "", family: "article" };

/** Returns the sign of a kind of page: a letter for a symbol, none for a guide. */
export function signOf(kind: string | undefined): Sign {
  return (kind && signs[kind]) || article;
}
