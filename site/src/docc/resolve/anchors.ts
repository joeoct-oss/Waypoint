//
//  anchors.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The ids one page has given out, so that no two places on it share one. */
export class Anchors {
  private readonly taken: Set<string>;

  constructor(taken: Iterable<string>) {
    this.taken = new Set(taken);
  }

  /** Takes the first of the wanted ids that is free, or else the last one with a number. */
  take(...wanted: [string, ...string[]]): string {
    const last = wanted.at(-1) ?? wanted[0];
    let free = wanted.find((id) => !this.taken.has(id));
    for (let number = 2; free === undefined; number += 1) {
      if (!this.taken.has(`${last}-${number}`)) free = `${last}-${number}`;
    }
    this.taken.add(free);
    return free;
  }
}
