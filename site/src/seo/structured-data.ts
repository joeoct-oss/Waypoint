//
//  structured-data.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** What pages tell search engines about themselves, in schema.org's words. */

import { site } from "@/config/site";
import { L10n } from "@/l10n";

interface Step {
  title: string;
  href: string;
}

const address = (path: string) => new URL(path, site.address).href;

/** The start page: the site, and the package it is about. */
export function softwareData(): object[] {
  const home = address("/");
  const author = { "@type": "Person", name: site.author, url: site.authorAddress };
  const shared = { name: site.name, url: home, description: L10n.meta.description, author };
  return [
    { "@type": "WebSite", "@id": `${home}#website`, ...shared, inLanguage: L10n.meta.language },
    {
      "@type": "SoftwareSourceCode",
      "@id": `${home}#package`,
      ...shared,
      codeRepository: site.repository,
      programmingLanguage: site.language,
      runtimePlatform: site.systems,
      license: site.licenceAddress,
    },
  ];
}

/** The steps from the site's start to a page, as the breadcrumb a search result shows. */
export function breadcrumbData(trail: Step[]): object {
  const steps = trail.map((step, place) => ({
    "@type": "ListItem",
    position: place + 1,
    name: step.title,
    item: address(step.href),
  }));
  return { "@type": "BreadcrumbList", itemListElement: steps };
}

/** A page of writing: what it is, what it is about, and where it sits in the site. */
export function articleData(page: {
  kind: "TechArticle" | "APIReference" | "CollectionPage";
  title: string;
  description: string;
  href: string;
  trail: Step[];
}): object[] {
  const article = {
    "@type": page.kind,
    headline: page.title,
    description: page.description,
    url: address(page.href),
    inLanguage: L10n.meta.language,
    isPartOf: { "@type": "WebSite", name: site.name, url: address("/") },
    author: { "@type": "Person", name: site.author },
    about: { "@type": "SoftwareSourceCode", name: site.name },
  };
  return [article, breadcrumbData(page.trail)];
}

/** A list of pages, in order. */
export function listData(name: string, pages: Step[]): object[] {
  const items = pages.map((page, place) => ({
    "@type": "ListItem",
    position: place + 1,
    name: page.title,
    url: address(page.href),
  }));
  return [{ "@type": "ItemList", name, itemListElement: items }];
}
