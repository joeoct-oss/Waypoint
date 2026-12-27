//
//  tutorials.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

export const tutorials = {
  eyebrow: "Tutorial",
  title: "Meet Waypoint",
  lead: "Build the navigation of a small shop app from an empty project: routes, a stack, a flow, and the tests that prove it.",
  description:
    "The Waypoint tutorials build the navigation of a small shop app step by step: routes, a stack, a flow and its tests. They are planned; until then, read the guides and the draft example flows.",
  planned: "Planned",
  statusLabel: "Note",
  status:
    "The tutorials are being written and arrive with a later release of the package. Until then, the guides cover the same ground and the examples show five flows as drafts.",
  start: "Read the routes guide",
  examples: "Browse the examples",
  chapter: (number: number) => `Chapter ${number}`,
  mark: "The Waypoint mark",

  chapters: {
    essentials: {
      title: "Essentials",
      text: "One app, built up across three tutorials. Each one starts from where the last one ended.",
    },
    further: { title: "Going further", text: "More tutorials as the package grows." },
  },

  list: {
    "first-route": {
      title: "Push your first route",
      text: "Add Waypoint to an app, name two screens with routes, and move between them with a stack router.",
    },
    flow: {
      title: "Group screens into a flow",
      text: "Put the shop screens under one coordinator, and let a screen report what happened instead of navigating.",
    },
    testing: {
      title: "Test a flow without a UI",
      text: "Drive the coordinator from a test with a real router, and read the outcome of every call.",
    },
    links: { title: "Open a screen from a link", text: "Arrives with deep links in the package." },
  },
};
