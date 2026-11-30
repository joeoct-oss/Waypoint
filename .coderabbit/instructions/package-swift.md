---
id: package-swift
paths:
  - "Package.swift"
---

# Package.swift

Flag: swift-tools-version above 6.2; swiftLanguageVersions instead of swiftLanguageModes; a raised platform minimum above iOS 17 or macOS 14 (semver-major); unsafeFlags; exact, branch or revision dependency requirements; a new dependency; a product, or a non-test target other than a test support target that only test targets depend on (such as `WaypointTestSupport`), that depends on Understudy, which is the only dependency and is for the test targets only, so apps never fetch it; a `WaypointCore` dependency on a module that `scripts/check-core-imports.sh` doesn't allow, since the core builds and tests on Linux.
