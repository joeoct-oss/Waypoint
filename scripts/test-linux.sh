#!/usr/bin/env bash
#
#  test-linux.sh
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#
# Runs the WaypointCore checks that must pass on Linux: the import check, the concurrency guard
# rail, the Mac test script's run lock check, the merge batch check, the flaky-test verdict and
# quarantine check, the checks of how CI files flaky tests and reports the nightly run, the UI test
# shard checks, the text publisher, pull request rules, reviewer approval, CI leg rules, merge
# queue passes, conflict label, label rules, Swift style fixer and stored defaults self-checks,
# the public text check, one build with warnings as errors that the compile-fixture check and the
# unit tests reuse, and the unit tests again under the thread sanitizer.
# The renderer targets compile empty on Linux, so this covers the core only.
#
# The script checks need no Swift, only bash, git, perl, python3 and procps, so CI runs them on
# the runner host with --checks-only and the Swift part in the Swift container with --swift-only.
# With neither flag, both run, as a local run needs.
#
# Usage: scripts/test-linux.sh [--checks-only | --swift-only] [extra swift test arguments]

set -euo pipefail

cd "$(dirname "$0")/.."

part=all
case "${1:-}" in
    --checks-only)
        part=checks
        shift
        ;;
    --swift-only)
        part=swift
        shift
        ;;
esac

if [ "$part" != swift ]; then
    echo "==> Checking WaypointCore imports"
    scripts/check-core-imports.sh

    echo "==> Checking comment line width"
    scripts/check-comment-width.sh

    echo "==> Checking the concurrency guard rail"
    scripts/check-concurrency.sh

    echo "==> Checking the example app's isolation"
    scripts/check-example-isolation.sh

    echo "==> Checking that app code imports Waypoint once"
    scripts/check-single-import.sh

    echo "==> Checking the example app's folder order"
    scripts/check-example-module-edges.sh

    echo "==> Checking the Mac test script's run lock"
    scripts/check-test-mac-lock.sh

    echo "==> Checking the package's xcodebuild wrapper"
    scripts/check-package-xcodebuild.sh

    echo "==> Checking merge batches"
    scripts/check-merge-batch.sh

    echo "==> Checking the flaky-test verdict and the quarantine"
    scripts/check-flaky-tests.sh

    echo "==> Checking how CI files flaky tests"
    python3 -I scripts/file-test-issues.py --self-check
    echo "==> Checking how CI reports the nightly run"
    python3 -I scripts/report-scheduled-run.py --self-check

    echo "==> Checking the UI test shards"
    scripts/ui-test-shards.py --self-check
    scripts/ui-test-shards.py 3 --list
    scripts/ui-test-shards.py --pull-request HEAD

    echo "==> Checking the text publisher"
    python3 -I scripts/publish-github-text.py --self-check

    echo "==> Checking the pull request rules"
    python3 -I scripts/check-pr-rules.py --self-check

    echo "==> Checking the reviewer approval rules"
    python3 -I scripts/check-reviewer-approvals.py --self-check

    echo "==> Checking the CI leg rules"
    python3 -I scripts/ci-legs.py --self-check

    echo "==> Checking which merge queue passes count"
    python3 -I scripts/merge-queue-passes.py --self-check

    echo "==> Checking how conflicts are marked"
    python3 -I scripts/mark-conflicts.py --self-check

    echo "==> Checking how review turns are given out"
    python3 -I scripts/review-turns.py --self-check

    echo "==> Checking how changelog entries are joined, and this branch's entries"
    python3 -I scripts/join-changelog.py --self-check
    python3 -I scripts/join-changelog.py --check

    echo "==> Checking the label rules"
    python3 -I scripts/sync-labels.py --self-check

    echo "==> Checking the Swift style fixer"
    python3 -I scripts/fix-swift-style.py --self-check

    echo "==> Checking the stored defaults check"
    python3 -I scripts/check-stored-defaults.py --self-check

    echo "==> Checking the public text for private references"
    scripts/check-public-text.sh

    if [ "$part" = checks ]; then
        echo "==> Linux script checks passed"
        exit 0
    fi
fi

# One build with warnings as errors serves the build check, the fixture check and the tests, as in
# scripts/test-mac.sh: a plain `swift build` first would only build the same code a second time.
SWIFT_FLAGS=(-Xswiftc -warnings-as-errors)

echo "==> swift build --build-tests with warnings as errors"
swift build --build-tests "${SWIFT_FLAGS[@]}"

echo "==> Checking compile fixtures"
WAYPOINT_SWIFT_BUILD_FLAGS="${SWIFT_FLAGS[*]}" scripts/check-compile-failures.sh

echo "==> swift test with warnings as errors"
swift test "${SWIFT_FLAGS[@]}" "$@"

echo "==> swift test under the thread sanitizer"
swift test --sanitize=thread --scratch-path .build/thread-sanitizer "$@"

echo "==> Linux checks passed"
