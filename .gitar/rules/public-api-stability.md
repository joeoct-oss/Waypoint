---
title: "Breaking changes are recorded"
description: "A break in the public API reaches every app with the next release, so its changelog entry must say so"
type: check
when: "PRs that change Swift files under Sources/, or Package.swift"
actions: "Mark the check unmet and name each breaking change that no changelog entry records as breaking"
---

# Breaking changes are recorded

Every change merged to `main` goes out in the next release, so a break reaches every app that
updates.

A change is breaking when it:

- removes or renames a `public` or `open` declaration, or changes its signature, argument label,
  default argument, generic constraints or isolation;
- drops a public protocol conformance, `Sendable` included;
- adds a protocol requirement without a default, or a case to a public enum;
- changes what a public router, coordinator or flow does in a way an app can see: the order in
  which navigation is delivered, what is cancelled, or what a result returns;
- raises a platform minimum or `swift-tools-version` in `Package.swift`.

The check is met when the PR has no breaking change, or an entry file it adds under `changelog/`, or a line
it adds under `## Unreleased` in `CHANGELOG.md`, says the change is breaking and what apps change.
Additions that match none of the items above pass.
