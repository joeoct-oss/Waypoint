### Changed

- For contributors: the stale navigator tests hold their late reply on an Understudy spy's held call (`holdNextCall()`), in place of the hand-written `Gate` actor, and check that the reply was in flight before the flow closed. Nothing in the package changes.
