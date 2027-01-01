### Changed

- For contributors: the example app's unit tests use `AccountGateSpy`, an account gate that Understudy's `@GenerateSpies` writes, in place of the hand-written `FakeAccountGate`. `AccountGateSpy(isSignedIn: true)` runs each action at once, a guest's runs none, and `reasons` lists what the gate was asked for. The test support target takes Understudy. Nothing in the package changes.
