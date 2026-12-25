//
//  llms.txt.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { APIRoute } from "astro";

import { exampleFlows } from "@/config/examples";
import { modules } from "@/config/modules";
import { routes, site } from "@/config/site";
import { DOCS_ROOT, flat, loadArchive, pageHref, resolvePage } from "@/docc";
import { L10n } from "@/l10n";

/**
 * What answer engines read: a plain summary of the site in Markdown, with a link and a line
 * for every guide and example, and a link to each module's reference.
 */
const address = (path: string) => new URL(path, site.address).href;

const line = (title: string, href: string, text?: string) =>
  `- [${title}](${address(href)})` + (text ? `: ${text}` : "");

/** Returns a line for each guide of the package, with its own summary. */
function guideLines(): string[] {
  const archive = loadArchive();
  return archive.modules
    .flatMap(flat)
    .filter((entry) => !archive.twins.has(entry.path))
    .map((entry) => resolvePage(archive, entry.path))
    .filter((page) => page.isArticle && page.abstractText)
    .map((page) => line(page.title, page.href, page.abstractText));
}

export const GET: APIRoute = () => {
  const { answers, examples, meta } = L10n;
  const exampleLines = exampleFlows.map((flow) => {
    const { title, text } = examples.flows[flow.slug];
    return line(title, flow.href, text);
  });
  const moduleLines = modules.map((module) =>
    line(module.name, pageHref(`${DOCS_ROOT}/${module.id}`), answers.moduleLine(module.name)),
  );
  const sections = [
    `# ${site.name}`,
    `> ${meta.tagline}`,
    answers.summary,
    `## ${answers.factsTitle}`,
    answers.facts.map((fact) => `- ${fact}`).join("\n"),
    `## ${answers.guidesTitle}`,
    guideLines().join("\n"),
    `## ${answers.examplesTitle}`,
    exampleLines.join("\n"),
    `## ${answers.modulesTitle}`,
    moduleLines.join("\n"),
    `## ${answers.moreTitle}`,
    [line(answers.sitemap, routes.sitemap), `- [${answers.repository}](${site.repository})`].join(
      "\n",
    ),
  ];
  return new Response(sections.join("\n\n") + "\n", {
    headers: { "Content-Type": "text/plain; charset=utf-8" },
  });
};
