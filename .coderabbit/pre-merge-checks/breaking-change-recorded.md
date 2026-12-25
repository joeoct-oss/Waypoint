---
id: breaking-change-recorded
name: "Breaking change recorded"
mode: error
report: coderabbit
paths:
  - "Sources/**/*.swift"
  - "Package.swift"
---

# Breaking change recorded

Fail if the PR removes or renames a public or open declaration under Sources/, changes a public signature, argument label, default argument, generic constraints or isolation, removes a public protocol conformance (Sendable included), adds a protocol requirement without a default to a protocol that existed before the PR, adds a case to a public enum that existed before the PR, or raises a platform minimum or swift-tools-version in Package.swift, and neither a file added under changelog/ nor a line added under Unreleased in CHANGELOG.md says it is breaking. Additions that match none of the items above pass.
