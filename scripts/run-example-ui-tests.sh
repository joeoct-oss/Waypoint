#!/usr/bin/env bash
#
#  run-example-ui-tests.sh
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#
# Runs the example app's UI tests that scripts/ui-test-shards.py selects, on one simulator of a CI
# runner, from the products scripts/build-example-tests.sh built. A failed test runs once more, and
# scripts/judge-test-results.sh decides. When the test runner stalls or crashes before any test ran,
# which a slow runner sometimes causes, the whole run starts once more; a second such failure counts.
# With UI_TESTS_TIME_LIMIT, in seconds, tests that take longer are stopped and the script passes with
# a warning, for a caller whose tests all run again later. Without it they take the time they need. The result bundle is .build/results/<results name>.xcresult.
# The checks workflow's "Build every target on macOS" job runs it for a pull request's own UI
# tests, and each UI test shard of the Apple stage for its part.
#
# Usage: scripts/run-example-ui-tests.sh <simulator name> <iOS version> <results name> <selection>...
#        <selection> is what scripts/ui-test-shards.py gets, such as `3 1`.

set -euo pipefail

cd "$(dirname "$0")/.."

if [[ $# -lt 4 ]]; then
    echo "usage: scripts/run-example-ui-tests.sh <simulator name> <iOS version> <results name> <selection>..." >&2
    exit 2
fi
simulator="$1"
version="$2"
bundle=".build/results/$3.xcresult"
shift 3

# Read first, so a failing selector stops the run instead of leaving it empty.
selection=$(scripts/ui-test-shards.py "$@")
only=()
while IFS= read -r argument; do
    if [[ -n "$argument" ]]; then
        only+=("$argument")
    fi
done <<< "$selection"
if [[ ${#only[@]} -eq 0 ]]; then
    echo "No UI test to run."
    exit 0
fi
printf 'Running %s\n' "${only[@]}"

limit="${UI_TESTS_TIME_LIMIT:-0}"

# Runs the command, whose status it returns, and ends the script when the time is up. macOS has no
# `timeout` command.
within_limit() {
    "$@" &
    local command=$!
    while kill -0 "$command" 2> /dev/null; do
        if [[ $limit -gt 0 && $SECONDS -ge $limit ]]; then
            kill "$command" 2> /dev/null || true
            sleep 5
            kill -KILL "$command" 2> /dev/null || true
            echo "::warning::The UI tests didn't finish within $((limit / 60)) minutes, so they were stopped. They run in the merge queue."
            exit 0
        fi
        sleep 1
    done
    wait "$command"
}

udid=$(scripts/find-ci-simulator.sh "$simulator" "$version")
xcrun simctl boot "$udid" || true
within_limit xcrun simctl bootstatus "$udid" -b
run_tests() {
    within_limit xcodebuild test-without-building -quiet \
        -testProductsPath .build/WaypointExample.xctestproducts \
        -destination "id=$udid" \
        "${only[@]}" \
        -parallel-testing-enabled NO \
        -retry-tests-on-failure -test-iterations 2 \
        -resultBundlePath "$bundle"
}

# True when the results can be read and hold no test that ran.
no_test_ran() {
    local results
    results=$(xcrun xcresulttool get test-results tests --path "$bundle" 2> /dev/null) || return 1
    ! scripts/flaky-tests.py --any-test-ran <<< "$results"
}

status=0
run_tests || status=$?
if [[ $status -ne 0 ]] && no_test_ran; then
    echo "::warning::The test runner failed before any test ran, so the tests start once more."
    # Kept beside the second run's, since xcodebuild refuses a path that exists.
    mv "$bundle" "${bundle%.xcresult}-no-test-ran.xcresult"
    status=0
    run_tests || status=$?
fi
scripts/judge-test-results.sh "$status" "$bundle"
