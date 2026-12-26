#!/usr/bin/env python3
#
#  ui-test-shards.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Splits the example app's UI test classes into shards for CI.

Each macOS runner then tests a part with one simulator. Every class in
Example/WaypointExampleUITests whose body has a `func test...` goes to exactly one shard: the
classes are taken from the most tests to the fewest, each to the shard with the fewest tests so far
(the lower shard on a tie), so the split is the same on every runner and a new class joins a shard
without anyone listing it.

Prints one `-only-testing:WaypointExampleUITests/<Class>` argument per line for xcodebuild.
`--list` prints every shard with its classes and test counts instead. `--self-check` checks the
split on a made-up set of classes and exits. It fails when a test sits outside the body of an
XCTestCase class, such as in an extension, so no test is ever left out of every shard.

`--pull-request <base>` prints the UI tests a pull request runs itself, before its review, from what
differs between the base commit and HEAD: the tests it adds or edits, then the other tests of a file
whose code outside its tests changed, such as a helper they share. They share one Mac with the
build, on every push, so at most PULL_REQUEST_TESTS run, and the merge queue runs the others.

Usage: scripts/ui-test-shards.py <total> <index from 1>
       scripts/ui-test-shards.py <total> --list
       scripts/ui-test-shards.py --pull-request <base>
       scripts/ui-test-shards.py --self-check
"""

import re
import subprocess
import sys
from collections.abc import Iterator
from pathlib import Path

UI_BUNDLE = "WaypointExampleUITests"
ROOT = Path(__file__).resolve().parent.parent
FOLDER = ROOT / "Example" / UI_BUNDLE
# Keeps the tests near 10 minutes: the runner takes about 7 to start the simulator and the first
# test, and each test takes a bit over a minute.
PULL_REQUEST_TESTS = 3
# Attributes such as `@MainActor` or `@objc` and access or `final` modifiers may come first.
ATTRIBUTES = r"(?:@[A-Za-z_]\w*(?:\([^)\n]*\))?\s+)*"
CLASS = re.compile(
    r"^[ \t]*" + ATTRIBUTES + r"(?:(?:public|internal|private|fileprivate|open|final)\s+)*"
    r"class\s+([A-Za-z_]\w*)\s*:\s*XCTestCase\b",
    re.MULTILINE,
)
# Any `func test...(`, wherever it sits on its line, so a method on the line of its class's `{`
# counts too. A `static` or `class` one isn't an XCTest test, so test_methods() leaves it out.
TEST = re.compile(r"(?<!\w)func\s+(test\w*)\s*\(")
TYPE_METHOD = re.compile(r"(?<!\w)(?:static|class)\s+(?:[A-Za-z_]+\s+)*$")


def test_methods(code: str, start: int = 0, end: int | None = None) -> Iterator[re.Match[str]]:
    """The instance methods named test... in code[start:end]."""
    end = len(code) if end is None else end
    for test in TEST.finditer(code, start, end):
        line_start = code.rfind("\n", 0, test.start()) + 1
        if not TYPE_METHOD.search(code, line_start, test.start()):
            yield test


# A line comment, a block comment, a raw multi-line or one-line string (`#"""..."""#`, `#"..."#`,
# closed by as many `#`), a multi-line string or a one-line string, whichever starts first. A
# nested block comment ends at its first `*/`; a brace after that makes the counts in main()
# disagree, so it fails loudly.
NOT_CODE = re.compile(
    "|".join(
        (
            r"//[^\n]*",
            r"/\*.*?\*/",
            r'(#+)""".*?"""\1',
            r'(#+)".*?"\2',
            r'""".*?"""',
            r'"[^"\\\n]*(?:\\.[^"\\\n]*)*"',
        )
    ),
    re.DOTALL,
)


def code_only(source: str) -> str:
    """The source with comments and string literals blanked out.

    Their braces and text then don't count. Each blanked character becomes a space and line
    breaks stay, so positions still match.
    """
    return NOT_CODE.sub(lambda match: re.sub(r"[^\n]", " ", match.group(0)), source)


def class_body(code: str, match: re.Match[str]) -> tuple[int, int]:
    """Where the class's body starts and ends: its `{` and the `}` that closes it."""
    opening = code.find("{", match.end())
    if opening < 0:
        return match.end(), match.end()
    depth = 0
    for index in range(opening, len(code)):
        if code[index] == "{":
            depth += 1
        elif code[index] == "}":
            depth -= 1
            if depth == 0:
                return opening, index
    return opening, len(code)


def count_tests(code: str, match: re.Match[str]) -> int:
    """The number of test methods declared directly in the class's body.

    Tests in an extension, or in another type declared after it, belong to no class here, and the
    check in main() refuses them.
    """
    opening, closing = class_body(code, match)
    count = 0
    for test in test_methods(code, opening, closing):
        depth = code.count("{", opening, test.start()) - code.count("}", opening, test.start())
        if depth == 1:
            count += 1
    return count


def swift_sources(folder: Path) -> list[str]:
    """The text of every Swift file in the folder, in a stable order."""
    return [path.read_text(encoding="utf-8") for path in sorted(folder.rglob("*.swift"))]


def test_classes(sources: list[str]) -> dict[str, int]:
    """Each XCTestCase class with its number of tests, read from the Swift sources."""
    classes: dict[str, int] = {}
    for source in sources:
        code = code_only(source)
        for match in CLASS.finditer(code):
            count = count_tests(code, match)
            if count:
                classes[match.group(1)] = classes.get(match.group(1), 0) + count
    return classes


def split(classes: dict[str, int], total: int) -> list[list[str]]:
    """The shards, each a list of class names, balanced by test count."""
    shards: list[list[str]] = [[] for _ in range(total)]
    loads = [0] * total
    for name, count in sorted(classes.items(), key=lambda item: (-item[1], item[0])):
        index = min(range(total), key=lambda shard: (loads[shard], shard))
        shards[index].append(name)
        loads[index] += count
    return shards


def split_tests(source: str) -> tuple[dict[str, str], str]:
    """Each test of the file's XCTestCase classes, as Class/test, with its text, and the rest."""
    code = code_only(source)
    tests: dict[str, str] = {}
    rest: list[str] = []
    position = 0
    for match in CLASS.finditer(code):
        opening, closing = class_body(code, match)
        for test in test_methods(code, opening, closing):
            if code.count("{", opening, test.start()) - code.count("}", opening, test.start()) != 1:
                continue
            _, end = class_body(code, test)
            tests[f"{match.group(1)}/{test.group(1)}"] = source[test.start() : end + 1]
            rest.append(source[position : test.start()])
            position = end + 1
    rest.append(source[position:])
    return tests, "".join(rest)


def changed_tests(before: str, after: str) -> tuple[list[str], list[str]]:
    """The tests a file adds or edits, and its others when the code outside its tests changed."""
    old_tests, old_rest = split_tests(before)
    new_tests, new_rest = split_tests(after)
    edited = [name for name, text in new_tests.items() if old_tests.get(name) != text]
    others = [name for name in new_tests if name not in edited] if new_rest != old_rest else []
    return edited, others


def git(*arguments: str) -> str:
    """What git prints for the arguments, run in the repository."""
    return subprocess.run(["git", *arguments], cwd=ROOT, capture_output=True, text=True, check=True, timeout=60).stdout


def print_pull_request_tests(base: str) -> int:
    """Prints the xcodebuild arguments for the tests the pull request runs itself."""
    edited: list[str] = []
    others: list[str] = []
    try:
        old_paths = set(git("ls-tree", "-r", "-z", "--name-only", base).split("\0"))
        # A renamed file counts as a new one.
        for path in filter(None, git("diff", "--name-only", "--no-renames", "-z", base, "HEAD", "--").split("\0")):
            file = ROOT / path
            if FOLDER not in file.parents or file.suffix != ".swift" or not file.is_file():
                continue
            before = git("show", f"{base}:{path}") if path in old_paths else ""
            in_file = changed_tests(before, file.read_text(encoding="utf-8"))
            edited += in_file[0]
            others += in_file[1]
    except (subprocess.SubprocessError, OSError) as error:
        print(f"error: what changed since {base} can't be read: {error}", file=sys.stderr)
        return 1
    chosen = [*edited, *others]
    if left := chosen[PULL_REQUEST_TESTS:]:
        print(
            f"::notice::This run has time for {PULL_REQUEST_TESTS} UI tests, so these are left to the merge queue: "
            f"{', '.join(left)}. The run-apple-checks label runs every UI test now.",
            file=sys.stderr,
        )
    for name in chosen[:PULL_REQUEST_TESTS]:
        print(f"-only-testing:{UI_BUNDLE}/{name}")
    return 0


def check(condition: bool, message: str) -> None:
    """Fails the self-check with the message when the condition is false.

    Not `assert`, which `python3 -O` would skip.
    """
    if not condition:
        raise AssertionError(message)


def self_check_pull_request() -> None:
    """Checks which tests a pull request runs, on made-up sources."""
    before = (
        "final class Foo: XCTestCase {\n    private let wait = 1\n    func testOne() { tap() }\n"
        "    func testTwo() {\n        tap()\n    }\n}\n"
    )
    check(changed_tests(before, before) == ([], []), "a file that didn't change runs no test")
    check(changed_tests("", before) == (["Foo/testOne", "Foo/testTwo"], []), "every test of a new file")
    check(
        changed_tests(before, before.replace("func testOne() { tap() }", "func testOne() { swipe() }"))
        == (["Foo/testOne"], []),
        "an edited test alone",
    )
    check(
        changed_tests(before, before.replace("wait = 1", "wait = 2")) == ([], ["Foo/testOne", "Foo/testTwo"]),
        "every test when the code they share changed",
    )


def self_check() -> None:
    """Checks the split and the class reading on made-up sources."""
    classes = {"A": 11, "B": 8, "C": 7, "D": 4, "E": 3, "F": 3, "G": 2, "H": 1, "I": 1, "J": 1}
    shards = split(classes, 3)
    names = sorted(name for shard in shards for name in shard)
    check(names == sorted(classes), "every class goes to exactly one shard")
    loads = [sum(classes[name] for name in shard) for shard in shards]
    check(max(loads) - min(loads) <= 1, f"shards balanced by test count: {loads}")
    check(split(classes, 3) == shards, "the same split every time")
    check(split({"A": 1}, 3) == [["A"], [], []], "more shards than classes leaves shards empty")
    sample = (
        "final class Foo: XCTestCase {\n    func testOne() {}\n    @MainActor func testTwo() {}\n"
        "    func helper() {}\n}\nprivate final class Bar: NSObject {}\n"
        "class Baz: XCTestCase {\n    func testThree() async throws {}\n}\n"
    )
    found = {match.group(1): count_tests(sample, match) for match in CLASS.finditer(sample)}
    check(found == {"Foo": 2, "Baz": 1}, f"reads the test classes and their tests: {found}")
    hidden = (
        "final class Foo: XCTestCase {\n    func testOne() {}\n}\nclass Bar: BaseTests {\n    func testTwo() {}\n}\n"
    )
    found = {match.group(1): count_tests(hidden, match) for match in CLASS.finditer(hidden)}
    check(found == {"Foo": 1}, f"a test in a class that isn't an XCTestCase counts for no class: {found}")
    marked = (
        "@MainActor\nfinal class Foo: XCTestCase {\n    @objc func testOne() {}\n"
        "    override func testTwo() {}\n    // func testNotOne() {}\n"
        '    let text = "} func testNotTwo() {"\n    func helper() { func testNested() {} }\n}\n'
    )
    code = code_only(marked)
    found = {match.group(1): count_tests(code, match) for match in CLASS.finditer(code)}
    check(found == {"Foo": 2}, f"reads marked tests, not comments, strings or nested functions: {found}")
    extended = (
        "final class A: XCTestCase {}\nfinal class B: XCTestCase {\n    func testB() {}\n}\n"
        "extension A {\n    func testA() {}\n}\n"
    )
    code = code_only(extended)
    found = {match.group(1): count_tests(code, match) for match in CLASS.finditer(code)}
    check(found == {"A": 0, "B": 1}, f"a test in an extension counts for no class: {found}")
    check(len(list(test_methods(code))) == 2, "the whole-folder count still sees the extension's test")
    raw = 'final class Foo: XCTestCase {\n    let text = #"a " } // "#\n    func testOne() {}\n}\n'
    code = code_only(raw)
    found = {match.group(1): count_tests(code, match) for match in CLASS.finditer(code)}
    check(found == {"Foo": 1}, f"a raw string's quote and brace don't end the class: {found}")
    multiline = (
        'final class Foo: XCTestCase {\n    let text = #"""\n"#\n"""#\n    func testOne() {}\n}\n'
        "final class Bar: XCTestCase {\n    func testTwo() {}\n}\n"
    )
    code = code_only(multiline)
    found = {match.group(1): count_tests(code, match) for match in CLASS.finditer(code)}
    check(found == {"Foo": 1, "Bar": 1}, f"a raw multi-line string doesn't end early: {found}")
    inline = (
        "final class Hidden: XCTestCase { func testHidden() {} }\n"
        "final class Shown: XCTestCase {\n    func testShown() {}\n    static func testNot() {}\n}\n"
    )
    code = code_only(inline)
    found = {match.group(1): count_tests(code, match) for match in CLASS.finditer(code)}
    check(found == {"Hidden": 1, "Shown": 1}, f"reads a test on its class's line, not a static one: {found}")
    self_check_pull_request()
    print("ok: a pull request runs the UI tests it adds or edits")
    print("ok: UI test shards take every class once, balanced and the same every time")


def shards_or_error(total: int) -> tuple[dict[str, int], list[list[str]]] | str:
    """The UI test classes and their shards, or an error message.

    The error comes when the split would leave a test out.
    """
    sources = swift_sources(FOLDER)
    classes = test_classes(sources)
    if not classes:
        return f"no UI test classes in {FOLDER}"
    # A test outside the body of an XCTestCase subclass, such as one in an extension or in a
    # class that subclasses a base test class, would run in no shard, so the split refuses it.
    every_test = sum(len(list(test_methods(code_only(source)))) for source in sources)
    if every_test != sum(classes.values()):
        return (
            f"{every_test} UI tests in {FOLDER}, but only {sum(classes.values())} sit in the "
            "body of a class that subclasses XCTestCase; the shards would leave the others out. "
            "Move each into its class's body; if it is there, a nested block comment or an "
            "unusual string may hide where the class ends"
        )
    # Blanking that swallowed a class declaration would hide its tests from both counts above, so
    # every class declared in the files must still be seen.
    declared = sum(len(CLASS.findall(source)) for source in sources)
    seen = sum(len(CLASS.findall(code_only(source))) for source in sources)
    if seen != declared:
        return (
            f"{declared} XCTestCase classes in {FOLDER}, but only {seen} outside comments and "
            "strings; a string or comment the script misreads may hide a class"
        )
    return classes, split(classes, total)


def main(argv: list[str]) -> int:
    """Prints the shard the arguments name, every shard with --list, or a pull request's own tests.

    Returns:
        The exit status: 0 on success, 1 when the split fails, 2 for wrong arguments.
    """
    match argv:
        case ["--self-check"]:
            self_check()
            return 0
        case ["--pull-request", base]:
            return print_pull_request_tests(base)
        case _:
            return print_shards(argv)


def print_shards(argv: list[str]) -> int:
    """Prints one shard's arguments, or every shard with --list. Returns the exit status."""
    if len(argv) != 2 or not argv[0].isdigit() or int(argv[0]) < 1:
        usage = "usage: scripts/ui-test-shards.py <total> <index>|--list, or --pull-request <base>"
        print(__doc__ or usage, file=sys.stderr)
        return 2
    total = int(argv[0])
    result = shards_or_error(total)
    if isinstance(result, str):
        print(f"error: {result}", file=sys.stderr)
        return 1
    classes, shards = result
    if argv[1] == "--list":
        for number, shard in enumerate(shards, start=1):
            tests = sum(classes[name] for name in shard)
            listed = ", ".join(f"{name} ({classes[name]})" for name in shard)
            print(f"Shard {number}: {tests} tests: {listed}")
        return 0
    if not argv[1].isdigit() or not 1 <= int(argv[1]) <= total:
        print(f"error: the shard index must be 1 to {total}", file=sys.stderr)
        return 2
    for name in shards[int(argv[1]) - 1]:
        print(f"-only-testing:{UI_BUNDLE}/{name}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
