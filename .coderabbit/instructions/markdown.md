---
id: markdown
paths:
  - "**/*.md"
---

# Markdown docs

The shared Markdown rules come from the organization's code guidelines. These docs are for package
users and contributors, in plain short English.

Waypoint's own rules:

- A fact's home: the organization's shared rules for code style, `.coderabbit/instructions/` and
  `.gitar/rules/` for Waypoint's own rules, `TESTING.md` for how tests run, and the script or
  workflow for a limit or a rule. Flag a doc that restates it instead of linking to it.
- Flag a mention of a private repository, a plan, a decision or a planning issue number (an
  issue in a repository ending in -planning). Public `#n` references to this repository pass.
- Flag a fact the pull request changes in code, a workflow or a script that a doc still states
  the old way.
- In DocC articles (`Sources/**/*.docc/`), the README files and `docs-theme/`: flag a relative
  link or anchor that points to a file or heading that doesn't exist, a code sample that uses API
  the package doesn't have, and a heading level that skips a level. Swift snippets there follow the
  shared naming and layout rules and the single import rule in `example-app.md`.
- Files under `.coderabbit/` and `.gitar/` are review config: check them against the tool's format,
  not these rules.
