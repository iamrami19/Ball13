# Milestones and checks
Building while the owner is playing is forbidden. Do not clone/install/delete/build/publish without permission. Approval is requested at the end of each milestone.

## 1. SDK + title
- [x] Tools, version, tag hash and hardware identified.
- [x] With authorization: build and install ReXGlue v0.10.0 under `_sdk/` (ignored).
- [x] Own ISO extracted **outside** `C:\Users\RAMII\Desktop\MLB 2K13\MLB2K13-Recomp`; `default.xex` verified as XEX2; local hash saved without distributing the file.
- [x] With authorization: `rexglue init` and `rexglue codegen`; errors and timings saved, without inventing function hints.
- [x] With authorization: build, launch and check the title screen **visually** on PC (capture at 22 s).
- [ ] Main menu visible and navigable; game session verified. Blocked by the black screen (`docs/BUGS.md`, issue 1).
- [x] Deliver a short summary of what was verified and what was assumed; request approval.

## 2. Crash fixes
- [ ] Reproducible failure, call stack and baseline before touching code.
- [ ] Resolve function boundaries, FP exceptions and unregistered functions only according to concrete failures.
- [ ] Keep only measured improvements; single SDK patch `patches/rexglue-v0.10.0.patch` if needed.

## 3. Input record/replay
- [ ] Instrument the input available in ReXGlue, do not create a parallel subsystem.
- [ ] Reproduce the same game sequence with consistent logs and results.

## 4. 60 FPS without hitches
- [ ] Fixed replay, capture >=60 seconds; median, p95, p99, worst hitch, frames >16.67 and >33.3 ms.
- [ ] Verify simulation speed (avoid 2× speed if logic runs at 30 Hz).
- [ ] Document before/after results; revert experiments without benefit.

## 5. Quality of life
- [ ] In-game menu; local ISO selector; original icon; desktop shortcut; configuration persistence.

## 6. GitHub
- [x] Confirm account and visibility; licenses and README 'bring your own copy'.
- [x] Audit history and files: never ISO/XEX/PK4, assets or generated code; source-only releases.
- [x] Publish: public repository `iamrami19/Ball13`, commit `555255d`, 25 files synchronized.
- [x] Source-only release `v0.1.0` (prerelease): tag `v0.1.0`, no binary assets, source archive 48 KB / 25 files audited.
