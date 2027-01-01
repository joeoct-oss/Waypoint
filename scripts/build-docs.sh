#!/usr/bin/env bash
#
#  build-docs.sh
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#
# Builds the website: the WaypointCore and Waypoint catalogs, built for iOS so the renderer
# pages have their symbols and merged into one archive, then every page of the site built from
# that archive by the project in the site folder: the start page, the documentation, the
# tutorials overview, the examples, the page a wrong address gets, the sitemap, robots.txt and
# llms.txt. site/README.md is the map of the site folder.
#
# Usage: scripts/build-docs.sh
# Output: .build/docs-site (upload it with scripts/deploy-docs.sh).
# Runs on a Mac with Xcode and the Node.js that site/package.json names. On Linux the renderers
# compile empty, so the site would have no SwiftUI or UIKit symbols.

set -euo pipefail

cd "$(dirname "$0")/.."

MODULES=(WaypointCore Waypoint)
WORK_DIR=.build/docs-work
SITE_DIR=.build/docs-site

rm -rf "$WORK_DIR" "$SITE_DIR"
mkdir -p "$WORK_DIR"

echo "==> xcodebuild docbuild Waypoint-Package for iOS"
# With Tuist's generated package project moved aside, if the example app was generated.
scripts/package-xcodebuild.sh docbuild -quiet \
    -scheme Waypoint-Package \
    -destination "generic/platform=iOS" \
    -derivedDataPath "$WORK_DIR/DerivedData"

ARCHIVES=()
for module in "${MODULES[@]}"; do
    archive=$(find "$WORK_DIR/DerivedData/Build/Products" -type d -name "$module.doccarchive" -print -quit)
    if [[ -z "$archive" ]]; then
        echo "error: no $module.doccarchive in the build products" >&2
        exit 1
    fi
    ARCHIVES+=("$archive")
done

echo "==> docc merge ${MODULES[*]}"
xcrun docc merge "${ARCHIVES[@]}" \
    --synthesized-landing-page-name Waypoint \
    --output-path "$WORK_DIR/Waypoint.doccarchive"

echo "==> site pages"
if ! command -v npm > /dev/null; then
    echo "error: npm is missing; install the Node.js that site/package.json names" >&2
    exit 1
fi
# Exactly the packages of the lock file, and no usage report sent from the build.
npm --prefix site ci --ignore-scripts
WAYPOINT_DOCS_ARCHIVE="$PWD/$WORK_DIR/Waypoint.doccarchive" ASTRO_TELEMETRY_DISABLED=1 \
    npm --prefix site run build -- --outDir "$PWD/$SITE_DIR"

echo "Website built in $SITE_DIR"
