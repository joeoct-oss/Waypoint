//
//  modules.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The package's modules, by the last part of their address, in the order the site shows them. */
export const modules = [
  { id: "waypointcore", name: "WaypointCore", accent: "link" },
  { id: "waypoint", name: "Waypoint", accent: "accent" },
] as const;

export type ModuleId = (typeof modules)[number]["id"];
