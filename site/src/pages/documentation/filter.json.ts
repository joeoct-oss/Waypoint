//
//  filter.json.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { APIRoute } from "astro";

import { loadArchive } from "@/docc";
import { filterList } from "@/docc/filter-list";

/** The list the navigator's filter reads: every page's title, address and sign. */
export const GET: APIRoute = () => Response.json(filterList(loadArchive()));
