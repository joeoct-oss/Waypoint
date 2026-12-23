//
//  examples.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import deepLink from "@/assets/flows/deep-link.svg";
import detailPush from "@/assets/flows/detail-push.svg";
import loginThenTabs from "@/assets/flows/login-then-tabs.svg";
import sheetResult from "@/assets/flows/sheet-result.svg";
import tabsOneStackEach from "@/assets/flows/tabs-one-stack-each.svg";
import { L10n } from "@/l10n";

import { routes } from "./site";

type Filter = keyof typeof L10n.examples.filters;
type Tag = keyof typeof L10n.examples.tags;

/**
 * The two articles of the Waypoint module the examples come from. Each example is one
 * numbered section of both, the SwiftUI one and the UIKit one, so the code has one home.
 */
export const exampleArticles = {
  swiftui: "/documentation/waypoint/exampleflows",
  uikit: "/documentation/waypoint/exampleflowsinuikit",
} as const;

/** The chips that filter the list of examples, in order. */
export const exampleFilters: Filter[] = ["stacks", "tabs", "sheets", "links", "roots"];

export interface ExampleFlow {
  /** The last part of the example's address, and its name in `l10n`. */
  slug: keyof typeof L10n.examples.flows;
  /** Its place among the examples, from 1, and the number its section's heading starts with. */
  number: number;
  href: string;
  drawing: typeof deepLink;
  filters: Filter[];
  tags: Tag[];
}

const flow = (
  slug: ExampleFlow["slug"],
  drawing: ExampleFlow["drawing"],
  filters: Filter[],
  tags: Tag[],
) => ({ slug, drawing, filters, tags });

/** The examples, in the order they build on each other. */
export const exampleFlows: ExampleFlow[] = [
  flow("login-then-tabs", loginThenTabs, ["roots"], ["roots", "coordinators"]),
  flow("tabs-one-stack-each", tabsOneStackEach, ["tabs", "stacks"], ["tabs", "stacks"]),
  flow("detail-push", detailPush, ["stacks"], ["stacks", "routes"]),
  flow("sheet-result", sheetResult, ["sheets"], ["sheets", "results"]),
  flow("deep-link", deepLink, ["links"], ["links", "routes"]),
].map((each, place) => ({ ...each, number: place + 1, href: `${routes.examples}${each.slug}/` }));
