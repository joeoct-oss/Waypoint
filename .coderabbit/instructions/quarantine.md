---
id: quarantine
paths:
  - "Example/quarantine.json"
---

# Quarantined UI tests

The quarantined UI tests (`TESTING.md`, "Flaky tests and quarantine"). Flag an entry whose `issue`
isn't a whole issue number, more than 3 entries, or an entry 7 or more days old, which `scripts/flaky-tests.py` no longer honours.
