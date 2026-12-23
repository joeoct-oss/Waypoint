# The website

Everything <https://waypoint.yousefmohamed.com> serves comes from this folder and from the data DocC builds of the package's documentation. `scripts/build-docs.sh` builds the site and `scripts/deploy-docs.sh` uploads it; [CONTRIBUTING](../CONTRIBUTING.md#website) says how. The site has no framework and no dependency: the build is Python's standard library, and a page is plain HTML with one shared stylesheet, one of its own, and a small script.

## The pages

| Address | What it is | Built from |
| --- | --- | --- |
| `/` | The start page | `templates/pages/landing.html`, `content/site.toml` |
| `/documentation/` | The modules and the guides to start with | DocC's data, `content/site.toml` |
| `/documentation/<module>/…` | Every guide and symbol, at DocC's own addresses | DocC's data |
| `/tutorials/waypoint/` | The tutorials, each marked as planned until it is written | `content/site.toml` |
| `/examples/` and `/examples/<flow>/` | The example flows, with their SwiftUI and UIKit versions | The two example articles in the docs, `content/site.toml` |
| `/404.html` | The page a wrong address gets | `templates/pages/not-found.html` |
| `/sitemap.xml`, `/robots.txt`, `/llms.txt` | What search and answer engines read | The pages themselves, `robots.txt`, `strings/en.toml` |

A module that exports another one gets a page for each of the other's symbols. Such a page names the symbol's own page as its canonical address and stays out of the sitemap, the navigator's filter and `llms.txt`.

## Where to change what

| To change | Edit |
| --- | --- |
| A colour, font, size, gap, radius, width or timing | `css/parts/tokens.css`, the one home of every value; each colour has a night and a day value |
| Any word a reader sees | `strings/en.toml`; a template names a word as `{{t:key}}`, and a script reads its words from `data-` attributes |
| A link, the order of cards, the list of examples or tutorials | `content/site.toml` |
| The code on the start page | `content/snippets/` |
| A part many pages share (bar, footer, card, code panel) | `templates/components/` and its stylesheet in `css/parts/` |
| A page's frame | `templates/layouts/` |
| An icon | `icons/`, one SVG each; a template names one as `{{icon:name}}` |
| What the host does with an address | `_headers` and `_redirects` |

A template fills `{{name}}` with what the build gives it, `{{t:key}}` with a word, `{{c:key}}` with a setting from `content/site.toml`, `{{icon:name}}` with an icon and `{{> folder/name}}` with another template. A slot nothing was given for stops the build.

## The stylesheets and scripts

- `css/waypoint.css` is what every page loads. It only imports its parts from `css/parts/`; the build puts them in one file. Each page type has a stylesheet of its own beside it.
- A stylesheet names a token and never a raw colour, font, size or timing. The two layout switches, 900 px and 1200 px, are written out in each media query, since a media query can't read a token.
- `js/site.js` runs on every page: the appearance, the menu of small screens, copy buttons, tabs and sections that show as they come into view. `js/docs.js` adds the navigator's drawer and filter, and each other script is one page's own.
- Every page works without its scripts: the content is in the HTML, and what a script would open is shown.
- Motion is CSS. A reader who asked for less motion gets the finished mark and no meteors.

## The build

`python3 -I scripts/build-site-pages.py <archive> <folder>` writes the site; the work is in `scripts/sitebuilder`, one module per subject. After the pages are written it checks every link and anchor inside the site and stops on one that leads nowhere, joins and shrinks the stylesheets, and gives each font, stylesheet and script a name with a hash of its content, which `_headers` lets a browser keep for good.

It also stops, naming the page, when DocC's data holds a kind of content it doesn't know, so nothing goes missing from a page unseen. `python3 -I scripts/build-site-pages.py --self-check` checks these promises on small made-up sites.

## Fonts

Unbounded, Inter and JetBrains Mono are served from `fonts/`, one variable file each, under the SIL Open Font License; each licence is beside its font.
