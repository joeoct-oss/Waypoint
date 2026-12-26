### Changed

- For contributors: a pull request runs the UI tests it adds or edits, 3 at most, before its review, with no label, on the Mac that builds it. Every UI test still runs in the merge queue. A UI test run whose test runner fails before any test ran now starts once more. Nothing in the package changes.
