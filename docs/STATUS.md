# Project status

Last updated: 2026-11-30.

## Milestones

| # | Milestone | Status | What is missing |
|---|---|---|---|
| 1 | SDK installed and the game reaches the title | **Partial** | The title shows, but the interface goes black and there is no usable menu |
| 2 | Crash fixes | **In progress** | Black screen, invalid writes, stub exports |
| 3 | Input record and replay | Not started | — |
| 4 | Stable 60 fps without hitches | Not started | Depends on milestone 1 |
| 5 | Quality of life | Not started | Depends on milestone 1 |
| 6 | Publication | **Done** | Repository public; source-only release `v0.1.0` published |

## Milestone 1 in detail

Completed and verified:

- [x] SDK v0.10.0 (commit `f5337cd`) built and installed in `out/install/win-amd64`.
- [x] `rexglue codegen` over `default.xex` — Title ID `545408AB`, Media ID `3BF30C64`,
      version `0.0.0.2`.
- [x] Port compiled and linked (143/143 objects).
- [x] Boot verified with a window capture at 22 s: title screen and
      "Press START to continue".
- [x] Loading dialogs verified between 42 s and 65 s.

Pending:

- [ ] Main menu visible and navigable.
- [ ] Game session verified.

## Milestone 2 in detail

- [x] `_mm_xor_ps` link failure resolved (empty flags + simde patch on clang < 20).
- [x] `MmAllocatePhysicalMemoryEx` measured and ruled out as the cause of the black screen.
- [x] Allocation overlap ruled out by measuring `Release`.
- [ ] Black screen after loading.
- [ ] Invalid write in `sub_822E8970`.
- [ ] Corrupt pointer in `sub_8258DD60`.
- [ ] Kernel exports left as stubs.

## What is verified and what is not

Verified with tools on this machine: compilation, linking, codegen, boot to the title, loading
dialogs, black screen at 85 s and 150 s, swaps and draws active during the black screen, and the
physical heap allocation and release sequence.

Not verified: that the black screen is an EDRAM resolve problem (it is the main hypothesis,
without proof), the impact of the stub exports, and any behavior on a GPU other than the
reference RX 6600.

## Decision log

- The port links against the **installed** SDK; any change under `_sdk/rexglue-sdk/src`
  requires reinstalling before rebuilding.
- A single cumulative diff for the SDK: `patches/rexglue-v0.10.0.patch`.
- Experiments without a measured improvement are reverted and recorded in `docs/RESEARCH.md`.
- No milestone is declared closed without a window capture that was actually read.
