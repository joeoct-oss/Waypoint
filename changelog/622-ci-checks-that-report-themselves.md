### Added

- For contributors: CI reports more by itself. The **Nightly Apple checks** (`nightly-apple.yml`) test `main` on Apple's platforms every night and keep one issue open while they fail, **Flaky tests** (`flaky-tests.yml`) files an issue for a UI test that passes only on its retry, and **Mark conflicts** (`mark-conflicts.yml`) labels each open pull request that conflicts with `main` `conflict`, until it merges cleanly again.

### Changed

- For contributors: finished pull requests wait in line for CodeRabbit's next review. The **Review turns** workflow (`review-turns.yml`) marks the next one ready when a review is free, and a pull request with `review-next` goes first. Nothing in the package changes.
- For contributors: a pull request adds its changelog entry as a file of its own in `changelog/`, which a release joins into `CHANGELOG.md`, so two pull requests no longer conflict there. `changelog/README.md` says how. Nothing in the package changes.
- For contributors: checks that can share a machine do. The Apple checks ask GitHub for 5 Macs instead of 7, and no UI test waits for another job's Mac any more. The Linux tests, CodeQL and the build caches use one machine each instead of two. Nothing in the package changes.
