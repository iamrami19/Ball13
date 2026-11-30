# Contributing to Ball13

Thanks for wanting to help. The project is blocked on one specific bug — the black screen after
loading — and any extra pair of hands counts. These rules exist so that conclusions can be
checked, not to get in the way.

## First: do not bring the game

Do not upload ISO, XEX, PK4, extracted assets, captures showing recognizable game assets, or
generated C++ code. Pull requests that include them are closed without review. Bring your own
copy and point at it with `--game_data_root`.

## Environment

| Piece | Version used and verified |
|---|---|
| Windows | 10.0.26300 x64 |
| Visual Studio Build Tools | 2022, MSVC 14.44.35207 |
| Clang | 19.1.5 (`VC\Tools\Llvm\x64\bin`) |
| CMake | ≥ 3.25 with Ninja |
| ReXGlue SDK | v0.10.0, commit `f5337cd` |
| Reference GPU | AMD RX 6600, Direct3D 12 |

Other machines are welcome, but say so in the issue: a GPU bug does not reproduce the same way
across vendors.

## Working rules

1. **One variable per experiment.** One change, one measurement, one conclusion.
2. **Measure before changing.** A log, capture or call stack of the failure, and the same log
   afterwards. Without a before/after number there is no demonstrated improvement.
3. **Revert what does not improve.** Discarded experiments are recorded in `docs/RESEARCH.md`
   so nobody repeats them.
4. **Do not simulate success.** "It compiles", "audio plays" or "it stays open" do not prove
   anything works. A screen is verified with a capture that was actually read, not a guess.
5. **Do not touch the user's game.** No deleting data, no changing the system date, no modifying
   original files.
6. **One SDK patch, one diff.** Any SDK fix goes into `patches/rexglue-v0.10.0.patch`,
   cumulative and minimal, with the reproducible failure that justifies it.

## Pull request flow

```bat
git clone https://github.com/iamrami19/Ball13.git
cd Ball13
git checkout -b fix/short-description
```

1. Describe the bug and how you reproduced it.
2. Apply the minimal change.
3. Attach the before and after measurement in the PR description.
4. Update `docs/BUGS.md` or `docs/RESEARCH.md` if your change alters what they state.
5. Open the PR against `main`. Do not merge it yourself: the owner reviews it.

## Where help is needed

- **Black screen at ~85 s.** This is the blocker. See `docs/BUGS.md`, issue 1.
- **EDRAM resolve to the front buffer.** Draws and swaps continue; the suspect is the resolve,
  not geometry submission.
- **Invalid-address writes** in `sub_822E8970` and `sub_8258DD60`.
- **Kernel exports left as stubs** that the title queries at boot.
- **Deterministic input replay** so runs can be compared (milestone 3).

## Code style

- C++20, no new dependencies without justifying them in the PR.
- Comments in Spanish or English, but consistent within a file.
- No temporary instrumentation in a PR: revert it before submitting.
- Logs and captures go to `out/`, which is ignored by Git.

## License of your contribution

By submitting a pull request you agree that your contribution is distributed under
**GPL-2.0-or-later**, the same license as the project.
