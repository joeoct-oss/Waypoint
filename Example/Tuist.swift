//
//  Tuist.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// Tuist's settings for the example app. The Tuist version is pinned with mise. The
// project is linked to its Tuist server project, which keeps the selective testing results that
// `scripts/test-mac.sh` uses, and its binary cache;
// the Mac signs in once with `tuist auth login`. `enableCaching` adds Xcode's compilation cache
// settings to the generated project, backed by Tuist's remote cache; `tuist setup cache` installs
// the local proxy it talks to, once per Mac. Every scheme's test action collects code coverage, and
// `tuist test` uploads it to the project's dashboard. The value is the same for
// every run: Tuist puts it in the selective testing hashes, so runs with it off couldn't reuse what
// runs with it on passed. `prefixMapping` keeps the compilation cache shared across clones in
// builds that collect coverage (Xcode 27 or later).
//
// The compilation cache's local stores settle at 10 GB (`storeSizeLimit`): without a
// limit Tuist never prunes them. On 2026-11-25 the Mac's stores held 1.2 GB (Xcode's derived data)
// and 1.3 GB (`.build/example-derived-data`), so 10 GB leaves room for many branches and stays
// bounded. After a change, the Mac runs `tuist setup cache --path Example` again so its proxy reads
// the new value.
//
// The binary cache's default profile is `none`, so `tuist generate` for work in Xcode keeps the
// package's sources editable. `scripts/test-mac.sh` sets TUIST_WAYPOINT_BINARY_CACHE=1 for the runs
// that may take prebuilt binaries: Tuist uses one only when it was built from
// exactly the same sources, build settings and Xcode. The profile decides `tuist generate` only:
// `tuist test` takes as a binary every target outside the tests it runs, the example app's modules
// included, whatever the profile says (on 2026-11-25 a one-line edit in
// `Flows/Cart` on `main` built only `ExampleCart` from source).
//
// Without a sign-in, Tuist refuses to generate a project linked to its server. One CI job has none
// on purpose and sets TUIST_WAYPOINT_SIGNED_OUT=1 (`.github/workflows/apple.yml`), and Tuist then
// skips its server. Everywhere else a missing sign-in still stops the run, so a Mac never loses its
// caches unseen.

import ProjectDescription

let tuistProject = "joeoct91/waypoint"

let binaryCacheProfile: CacheProfileType =
    Environment.waypointBinaryCache.getBoolean(default: false) ? .onlyExternal : .none

let isSignedOut = Environment.waypointSignedOut.getBoolean(default: false)

let tuist = Tuist(
    fullHandle: tuistProject,
    xcodeCache: .xcodeCache(storeSizeLimit: .gigabytes(10)),
    testInsights: .testInsights(coverage: .coverage(upload: true)),
    project: .tuist(
        generationOptions: .options(
            optionalAuthentication: isSignedOut,
            enableCaching: true,
            coverage: .coverage(enabled: true, prefixMapping: true)
        ),
        cacheOptions: .options(profiles: .profiles(default: binaryCacheProfile))
    )
)
