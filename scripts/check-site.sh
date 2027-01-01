#!/usr/bin/env bash
#
#  check-site.sh
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#
# Checks the website's own code in the site folder: its types, its layout and its unit tests.
# It builds no page, so it needs no DocC archive and no Swift, only the Node.js that
# site/package.json names. scripts/build-docs.sh builds the pages and checks their links.
#
# Usage: scripts/check-site.sh
# CI runs it in its fast checks.

set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v npm > /dev/null; then
    echo "error: npm is missing; install the Node.js that site/package.json names" >&2
    exit 1
fi

# npm would install from a shrinkwrap file instead, which CI's dependency review never reads.
if [[ -e site/npm-shrinkwrap.json ]]; then
    echo "error: remove site/npm-shrinkwrap.json; site/package-lock.json is the site's only lock file" >&2
    exit 1
fi

# Exactly the packages of the lock file, with none of their install scripts (site/.npmrc), and
# no usage report sent from the checks.
export ASTRO_TELEMETRY_DISABLED=1
npm --prefix site ci --ignore-scripts
npm --prefix site run check
npm --prefix site test
