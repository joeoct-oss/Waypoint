#!/usr/bin/env python3
#
#  build-site-pages.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Writes the website's pages from the site folder and the archive DocC built of the docs.

The work is in scripts/sitebuilder; site/README.md is the map of what comes from where. It needs
Python 3.12 or later and nothing else, so it runs wherever the archive is.

Usage: python3 -I scripts/build-site-pages.py <archive> <site folder>
       python3 -I scripts/build-site-pages.py --self-check   checks the build's own promises
"""

import sys
from pathlib import Path

# -I keeps this folder off the import path, so the package beside this script is named here.
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sitebuilder.build import main

if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
