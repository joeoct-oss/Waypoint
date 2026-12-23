#
#  swift.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Colours Swift code for the pages, with the classes css/parts/code.css gives a colour to.

It reads code the way a reader does, not the way a compiler does: a comment, a string, a number,
a keyword, or a name that starts with a capital letter, which Swift's own naming makes a type.
"""

import html
import re

KEYWORDS = frozenset((
    "actor", "any", "as", "async", "await", "break", "case", "catch", "class", "continue", "default",
    "defer", "do", "else", "enum", "extension", "false", "final", "for", "func", "guard", "if",
    "import", "in", "init", "inout", "is", "let", "nil", "nonisolated", "private", "protocol",
    "public", "repeat", "return", "self", "Self", "some", "static", "struct", "super", "switch",
    "throw", "throws", "true", "try", "typealias", "var", "where", "while",
))  # fmt: skip
TOKEN = re.compile(
    r"(?P<comment>//[^\n]*|/\*.*?\*/)"
    r'|(?P<string>"""(?:.|\n)*?"""|"(?:[^"\\\n]|\\.)*")'
    r"|(?P<keyword>[@#][A-Za-z_]\w*)"
    r"|(?P<number>\b\d[\d_]*(?:\.\d+)?\b)"
    r"|(?P<word>[A-Za-z_]\w*)",
    re.DOTALL,
)


def span(kind: str, text: str) -> str:
    """Returns a piece of code in the colour of its kind."""
    return f'<span class="wp-code-{kind}">{html.escape(text, quote=False)}</span>'


def word(text: str) -> str:
    """Returns a name: coloured when it is a keyword or a type, plain otherwise."""
    if text in KEYWORDS:
        return span("keyword", text)
    if text[0].isupper():
        return span("type", text)
    return html.escape(text, quote=False)


def highlight(code: str) -> str:
    """Returns Swift code as HTML, each piece in the colour of its kind."""
    pieces = []
    position = 0
    for token in TOKEN.finditer(code):
        pieces.append(html.escape(code[position : token.start()], quote=False))
        kind = token.lastgroup or "word"
        pieces.append(word(token[0]) if kind == "word" else span(kind, token[0]))
        position = token.end()
    pieces.append(html.escape(code[position:], quote=False))
    return "".join(pieces)


def plain(code: str) -> str:
    """Returns code that isn't Swift, such as a log, as HTML with no colour."""
    return html.escape(code, quote=False)
