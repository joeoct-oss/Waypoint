### Added

- For contributors: CI reports more by itself. The **Nightly Apple checks** (`nightly-apple.yml`) test `main` on Apple's platforms every night and keep one issue open while they fail, **Flaky tests** (`flaky-tests.yml`) files an issue for a UI test that passes only on its retry, and **Mark conflicts** (`mark-conflicts.yml`) labels each open pull request that conflicts with `main` `conflict`, until it merges cleanly again.

### Changed

- For contributors: a pull request adds its changelog entry as a file of its own in `changelog/`, which a release joins into `CHANGELOG.md`, so two pull requests no longer conflict there. `changelog/README.md` says how. Nothing in the package changes.
