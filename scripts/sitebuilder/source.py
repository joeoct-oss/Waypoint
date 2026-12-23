#
#  source.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""What every page is written from: the site folder's words, settings, tokens and templates.

- Words live in site/strings/<language>.toml and are read by key, as `strings.text("top-bar.menu")`,
  so no page, template or script holds a sentence of its own.
- Settings that aren't words (addresses, the order of cards, which icon a card shows) live in
  site/content/site.toml.
- Colours, fonts and sizes live in site/css/parts/tokens.css. The build reads only the page
  colour from it, for the browser's theme-color.
- Templates live in site/templates. A template is HTML with slots in double braces:
    {{name}}            a value the caller gives, already HTML
    {{t:key}}           a word from the strings file, escaped
    {{c:key}}           a setting from site.toml, escaped
    {{icon:name}}       the drawing in site/icons/<name>.svg
    {{> folder/name}}   another template, filled with the same values
"""

import html
import re
import tomllib
from dataclasses import dataclass, field
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parent.parent.parent
SITE = REPOSITORY / "site"
LANGUAGE = "en"
SLOT = re.compile(r"\{\{(?:(t|c|icon):|(>)\s*)?([A-Za-z0-9_./-]+)\}\}")
FILE_COMMENT = re.compile(r"\A\s*<!--.*?-->\s*", re.DOTALL)
TOKEN = re.compile(r"^[ \t]*(--wp-[a-z0-9-]+):[ \t]*([^;\n]+);", re.MULTILINE)
DAY_BLOCK = re.compile(r':root\[data-theme="day"\]\s*\{(.*?)\n\}', re.DOTALL)


class BuildError(Exception):
    """Something the site can't be built from; the message names the file or the page."""


def lookup(table: dict, key: str, home: str) -> object:
    """Returns the value at a dotted key of a TOML table.

    Raises:
        BuildError: The table has no such key.
    """
    value: object = table
    for part in key.split("."):
        if not isinstance(value, dict) or part not in value:
            raise BuildError(f"{home} has no {key}")
        value = value[part]
    return value


def escape(text: object) -> str:
    """Returns text safe to put in HTML, in an attribute too."""
    return html.escape(str(text))


@dataclass
class Source:
    """The words, settings, tokens and templates of the site.

    Attributes:
        strings: What site/strings/<language>.toml holds.
        content: What site/content/site.toml holds.
    """

    strings: dict
    content: dict
    _templates: dict[str, str] = field(default_factory=dict)
    _icons: dict[str, str] = field(default_factory=dict)

    @classmethod
    def load(cls) -> "Source":
        """Reads the strings and the settings from the site folder."""
        with (SITE / "strings" / f"{LANGUAGE}.toml").open("rb") as file:
            strings = tomllib.load(file)
        with (SITE / "content" / "site.toml").open("rb") as file:
            content = tomllib.load(file)
        return cls(strings, content)

    def text(self, key: str, **values: object) -> str:
        """Returns the words at a key, with each {name} in them replaced by its value.

        Raises:
            BuildError: The strings file has no such key, or the key holds no text.
        """
        words = lookup(self.strings, key, f"strings/{LANGUAGE}.toml")
        if not isinstance(words, str):
            raise BuildError(f"strings/{LANGUAGE}.toml: {key} is not text")
        return words.format(**values) if values else words

    def html(self, key: str, **values: object) -> str:
        """Returns the words at a key, escaped for HTML."""
        return escape(self.text(key, **values))

    def setting(self, key: str) -> object:
        """Returns a setting from site.toml.

        Raises:
            BuildError: site.toml has no such key.
        """
        return lookup(self.content, key, "content/site.toml")

    def address(self, path: str) -> str:
        """Returns the full address of a page of the site, for canonical links and the sitemap."""
        return f"{self.setting('site.address')}{path}"

    def icon(self, name: str) -> str:
        """Returns the drawing of an icon.

        Raises:
            BuildError: site/icons has no such drawing.
        """
        if name not in self._icons:
            path = SITE / "icons" / f"{name}.svg"
            if not path.is_file():
                raise BuildError(f"site/icons has no {name}.svg")
            self._icons[name] = path.read_text(encoding="utf-8").strip()
        return self._icons[name]

    def template(self, name: str) -> str:
        """Returns a template's HTML without its file comment.

        Raises:
            BuildError: site/templates has no such template.
        """
        if name not in self._templates:
            path = SITE / "templates" / f"{name}.html"
            if not path.is_file():
                raise BuildError(f"site/templates has no {name}.html")
            self._templates[name] = FILE_COMMENT.sub("", path.read_text(encoding="utf-8")).rstrip()
        return self._templates[name]

    def render(self, name: str, /, **values: str) -> str:
        """Returns a template with every slot filled.

        Args:
            name: The template, as its path under site/templates without .html.
            **values: What each plain {{name}} slot stands for, already HTML.

        Raises:
            BuildError: A slot names something the build doesn't have.
        """

        def fill(slot: re.Match[str]) -> str:
            kind, key = slot[1] or slot[2], slot[3]
            if kind == "t":
                return self.html(key)
            if kind == "c":
                return escape(self.setting(key))
            if kind == "icon":
                return self.icon(key)
            if kind == ">":
                return self.render(key, **values)
            if key not in values:
                raise BuildError(f"templates/{name}.html: nothing was given for {{{{{key}}}}}")
            return values[key]

        # One pass, so a filled value that shows {{braces}} keeps them.
        return SLOT.sub(fill, self.template(name))

    def page_colours(self) -> tuple[str, str]:
        """Returns the page's background colour by night and by day, from the tokens.

        Raises:
            BuildError: tokens.css doesn't set --wp-bg for both.
        """
        tokens = (SITE / "css" / "parts" / "tokens.css").read_text(encoding="utf-8")
        day_block = DAY_BLOCK.search(tokens)
        night = dict(TOKEN.findall(tokens.split(':root[data-theme="day"]')[0]))
        day = dict(TOKEN.findall(day_block[1])) if day_block else {}
        if "--wp-bg" not in night or "--wp-bg" not in day:
            raise BuildError("css/parts/tokens.css must set --wp-bg by night and by day")
        return night["--wp-bg"].strip(), day["--wp-bg"].strip()
