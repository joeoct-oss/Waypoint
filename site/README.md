# The website

Everything <https://waypoint.yousefmohamed.com> serves comes from this folder and from the data DocC builds of the package's documentation. The site is an [Astro](https://astro.build) project styled with [Tailwind CSS](https://tailwindcss.com): the build writes every page as static HTML, and a page ships only the few small scripts its own controls need. `scripts/build-docs.sh` builds the site and `scripts/deploy-docs.sh` uploads it; [CONTRIBUTING](../CONTRIBUTING.md#website) says how.

## Working on the site

The site needs the Node.js version that `package.json` names, and a DocC archive to read. `scripts/build-docs.sh` leaves one in `.build/docs-work/Waypoint.doccarchive`, which is where the site looks; `WAYPOINT_DOCS_ARCHIVE` names another.

```sh
npm ci           # the packages of package-lock.json
npm run dev      # the site at http://localhost:4321, rebuilt as files change
npm run build    # every page into dist/, then the link check
npm run check    # types (astro check) and layout (Prettier)
npm run format   # lay the files out as Prettier does
npm test         # the unit tests
```

## The pages

| Address                                          | What it is                                                | Built from                                                         |
| ------------------------------------------------ | --------------------------------------------------------- | ------------------------------------------------------------------ |
| `/`                                              | The start page                                            | `src/pages/index.astro`, `src/config/landing.ts`                   |
| `/documentation/`                                | The modules and the guides to start with                  | `src/pages/documentation/index.astro`                              |
| `/documentation/<module>/…`                      | Every guide and symbol, at DocC's own addresses           | `src/pages/documentation/[...path].astro`, DocC's data             |
| `/tutorials/waypoint/`                           | The tutorials, each marked as planned until it is written | `src/config/tutorials.ts`                                          |
| `/examples/` and `/examples/<flow>/`             | The example flows, with their SwiftUI and UIKit versions  | The two example articles in the docs, `src/config/examples.ts`     |
| `/404.html`                                      | The page a wrong address gets                             | `src/pages/404.astro`                                              |
| `/sitemap-index.xml`, `/robots.txt`, `/llms.txt` | What search and answer engines read                       | The pages themselves, `public/robots.txt`, `src/pages/llms.txt.ts` |

A module that exports another one gets a page for each of the other's symbols. Such a page names the symbol's own page as its canonical address and stays out of the sitemap, the navigator's filter and `llms.txt`.

## The folders

| Folder           | What it holds                                                                                                                                                              |
| ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `src/styles`     | The design tokens (`theme.css`, with the day values in `day.css`), the base styles and the motion utilities                                                                |
| `src/l10n`       | Every word a reader sees, one file for each area of the site                                                                                                               |
| `src/config`     | The site's address and routes, and the lists the pages draw: features, modules, examples, tutorials                                                                        |
| `src/components` | The parts, each a small file: `base` (button, card, chip, icon), `brand`, `chrome` (bar, menu, footer, head), `code`, `cards`, and one folder for each section of the site |
| `src/layouts`    | A page's frame: `Page.astro` for every page, `Docs.astro` adds the navigator and the list of what is on the page                                                           |
| `src/pages`      | One file for each address, or kind of address                                                                                                                              |
| `src/docc`       | Reads DocC's data into the typed page the components draw                                                                                                                  |
| `src/code`       | Colours Swift code                                                                                                                                                         |
| `src/seo`        | The structured data of each kind of page                                                                                                                                   |
| `src/scripts`    | The scripts of the controls: appearance, menu, tabs, copy, filter, drawer                                                                                                  |
| `src/assets`     | Fonts, icons and drawings; `public` holds what is served as it is                                                                                                          |
| `integrations`   | The link check that runs at the end of a build                                                                                                                             |
| `tests`          | The unit tests                                                                                                                                                             |

## Where to change what

| To change                                                     | Edit                                                                                                       |
| ------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| A colour, font, size, gap, radius, width or timing            | `src/styles/theme.css`, the one home of every value; a colour's day value is in `src/styles/day.css`       |
| Any word a reader sees                                        | `src/l10n/en/`; a component reads a word from `L10n`, and a script reads its words from `data-` attributes |
| A link, the order of cards, the list of examples or tutorials | `src/config/`                                                                                              |
| The code on the start page                                    | `src/content/snippets/`                                                                                    |
| A part many pages share                                       | Its component in `src/components/`                                                                         |
| An icon                                                       | `src/assets/icons/`, one SVG each, named in `src/components/base/icons.ts`                                 |
| What the host does with an address                            | `public/_headers` and `public/_redirects`                                                                  |

## How the code is written

- A component names a token through a Tailwind utility (`text-heading`, `bg-surface`, `gap-gutter`) and never a raw colour, font or timing. Tailwind makes those utilities from `theme.css`, so a new token is a new utility.
- Utilities carry layout, type and colour. A style many parts share has a utility of its own in `src/styles/base.css`, such as `title-card`, `page-width` and `inline-code`; a row that a documentation page holds hundreds of, such as `navigator-row`, is one too, so each row carries one class. A component keeps a `<style>` of its own only for what utilities say badly: keyframes, the mark's drawing, and a part with several states, such as the menu panel and the navigator's drawer.
- A long list of utilities is split into named lists at the top of its component, so the markup stays readable.
- A component holds no words and no addresses: words come from `L10n`, addresses from `src/config/site.ts`.
- Every page works without its scripts: the content is in the HTML, and what a script would open is shown. A script finds its elements by `data-` attributes, never by a class.
- Motion is CSS. A reader who asked for less motion gets the finished mark and no meteors.
- The three layout widths are 600, 900 and 1200 px (`sm`, `md`, `lg`). A media query in a component's own style writes the width out, since a media query can't read a token; a script reads its width and timings from the tokens through `src/scripts/tokens.ts`.

## The docs data

`src/docc` reads DocC's archive once for a build: each page's JSON and the index of how pages nest. It resolves every link and names every kind of content, so a component only draws what it is given. It stops the build, naming the page, when the data holds a kind of content it doesn't know or a link that leads to no page, so nothing goes missing from a page unseen.

Swift code is coloured by `src/code/swift.ts`, a small reader of comments, strings, numbers, keywords and type names. It gives exactly the colours of the design and adds one small element for each coloured word.

## The checks

- `npm run build` ends with `integrations/check-links.ts`, which reads every built page and stops on a link to an address or an anchor the site doesn't have.
- `npm run check` and `npm test` need no archive. `scripts/check-site.sh` runs both, and CI runs it in its fast checks.
- npm runs no package's install script (`.npmrc`), and refuses a Node.js older than the site needs.

## The pinned packages

`overrides` in `package.json` sets the version of three packages the site never names itself: `css-select`, `css-what` and `domutils`. They come with SVGO, the SVG optimizer Astro installs, and the versions SVGO would choose have known vulnerabilities. `css-select` 7.0.0 still has one, CVE-2026-156578, with no fixed version yet. Nothing here runs that code: Astro loads SVGO only when its experimental SVG optimizer is on. So keep `experimental.svgOptimizer` out of `astro.config.ts` until `css-select` has a fix, then move the pin to that version.

## Fonts

Unbounded, Inter and JetBrains Mono are served from the site, one variable file each in `src/assets/fonts`, under the SIL Open Font License; each licence is beside its font.
