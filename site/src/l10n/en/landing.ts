//
//  landing.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

export const landing = {
  eyebrow: "Swift 6 · iOS 17+ · SwiftUI and UIKit",
  lead: "Typed, testable navigation for SwiftUI and UIKit. Screens report what happened, and coordinators decide where to go.",
  readDocumentation: "Read the documentation",
  installLabel: "Package.swift",
  installCopy: "Copy the package address",
  mark: "The Waypoint mark: an arrow pushed from stop to stop around a planet, arriving next to a star",
  replay: "Replay the journey",

  covers: {
    eyebrow: "What it covers",
    title: "Every route, from tap to test",
    lead: "One navigation model for pushes, flows, links and tests. Each part has a guide.",
  },
  features: {
    routes: {
      title: "Routes are values",
      text: "Name each screen with a small value type, and register it by its type. No central switch.",
    },
    stack: {
      title: "Stack navigation",
      text: "Push, pop and replace screens with a stack router, and know what every call did.",
    },
    flows: {
      title: "Coordinators and child flows",
      text: "Group screens into flows, nest them, and get a result back when a flow ends.",
    },
    links: {
      title: "Deep links",
      text: "Turn URLs, push taps and shortcuts into navigation, applied in one step.",
    },
    testing: {
      title: "Testing without a UI",
      text: "Test coordinators and view models on any platform Swift runs on, with real routers.",
    },
    events: {
      title: "Events and logging",
      text: "See what changed, where it came from, and why a call did not do what you asked.",
    },
  },

  modules: {
    eyebrow: "Modules",
    title: "Two modules, one navigation model",
    lead: "The core holds the state. The renderers draw it, in SwiftUI or UIKit, or both in one app.",
    waypointcore: {
      text: "The UI-agnostic navigation state engine behind Waypoint: stacks, presentations and tabs as plain, observable values.",
      more: "Explore the core",
    },
    waypoint: {
      text: "Draw Waypoint navigation with SwiftUI or UIKit, and mix them in one app.",
      more: "Coordinators and renderers",
    },
  },

  example: {
    eyebrow: "Example",
    title: "A route is a value",
    lead: "Name each screen with a small type, push it, test it, and read what happened in the log.",
    tabs: "Example",
    console: "Console",
    snippets: { route: "Route", router: "Router", test: "Test", log: "Log" },
  },

  learn: {
    eyebrow: "Learn it",
    title: "Two ways in",
    lead: "Read the guides from the first route on, or open a finished flow and read how it is built.",
    tutorials: {
      label: "Tutorials",
      title: "Push your first route",
      text: "Add Waypoint to an app, name two screens with routes, and move between them with a stack router.",
      more: "See what is planned",
      note: "Planned",
    },
    examples: {
      label: "Examples",
      title: "Five flows from the example app",
      text: "Login then tabs, a detail push, a sheet that returns a result, a deep link. Each one with its whole code.",
      more: "Browse the examples",
      note: "5 flows",
    },
  },

  closing: {
    title: "Start with one route",
    lead: "Add a route type, register its screen, and push it. The guide walks through it in a few minutes.",
    primary: "Read the routes guide",
    secondary: "Stack navigation",
  },
};
