## What changes

<!-- One sentence. If it touches several issues, split it into several PRs. -->

## Issue it fixes

<!-- Link to the issue or to the entry in docs/BUGS.md. -->

## Measurement

| | Before | After |
|---|---|---|
| Metric | | |
| How it was measured | | |

<!-- Without a before/after number the PR stays as unverified. -->

## Checks

- [ ] A single variable changed.
- [ ] Temporary instrumentation reverted (grep returns no matches).
- [ ] No game files or generated code in the diff.
- [ ] `docs/BUGS.md` or `docs/RESEARCH.md` updated if what they state changes.
- [ ] Builds with `cmake --build out\build\win-amd64-release --target mlb2k13`.
- [ ] If it touches the SDK, the change is in `patches/rexglue-v0.10.0.patch` and the SDK was reinstalled.

## Verified / not verified

<!-- Say what you checked with a capture or a log and what you only assumed. -->
