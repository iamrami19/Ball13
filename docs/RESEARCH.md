# Comparative research — Xbox 360 static recompilation
Date: 2026-11-15. This document contains research results, not game tests.

## Architecture decision
ReXGlue SDK **v0.10.0** is the only base: PowerPC→C++ recompilation, kernel, D3D12 GPU, audio and input. Do not create another renderer/kernel and do not use XenonRecomp as a replacement. External tools are aids for extraction, inspection and debugging.

| Reference | Usable techniques | Caution |
|---|---|---|
| The Bigs 2 Recompiled: https://github.com/mdomangue26/The-Bigs-2-Recompiled | 2K baseball game with ReXGlue; `default.xex` extraction, TOML manifest, builds, hooks, frame pacing tweaks, logs and performance tests | Own SDK with patches: do not copy or apply without measuring |
| Army of Two: https://github.com/nikolaygorb/ArmyOfTwoRecomp | ReXGlue, extract-xiso, controller configuration, D3D12 render, integration points | Game-specific hooks |
| Splatterhouse: https://github.com/0c0de/splatterhouse-decomp | ReXGlue and a flow that asks the owner for their ISO; menu/config and 60 fps reported | Functionality reported by the maintainer, not verified here |
| Sonic Unleashed: https://github.com/hedge-dev/UnleashedRecomp | Port and build best practices | XenonRecomp + XenosRecomp and its own runtime: do NOT reuse that runtime |
| 360tools: https://github.com/sp00nznet/360tools | `xex_info.py`, `UnresolvedCall` diagnostics, harness example | Its guide is for v0.8.0 and the flags do not necessarily match v0.10.0 |

## Tools for MLB 2K13
1. `xdvdfs` (https://github.com/antangelo/xdvdfs): extract the personal ISO into `C:\GameData\MLB2K13` or any path **outside** the repo.
2. ReXGlue SDK v0.10.0: `rexglue init`, `rexglue codegen` and runtime (already includes kernel/D3D12/audio).
3. Git, CMake >=3.25, Ninja, Clang 20+, Visual Studio 2022 C++/LLVM.
4. `360tools` as **optional** inspection if ReXGlue output needs diagnostics; do not run a harness that builds without permission.
5. Logs and call stacks before any change; per-frame timing benchmark in phase 4.

## Commands verified in the exact v0.10.0 source
- `src/rexglue/commands/init_command.cpp`: `--project-name`, `--xex-path` required; `--project-root`, `--game-root` optional; requires the XEX to exist and be inside game-root.
- `src/rexglue/commands/codegen_command.cpp`: `rexglue codegen [manifest.toml]`; manifest auto-discoverable in CWD.
- `CMakePresets.json`: `win-amd64` (Ninja Multi-Config), `out/build/win-amd64`, install `out/install/win-amd64`.
- The old `Getting Started` wiki still contains `--app_name` and `--app_root` examples: do not use them with v0.10.0.

## Status
**Confirmed:** existence and documentation of the references; upstream v0.10.0 CLI arguments; source-only content of this package.
**Unchecked:** path/version/hash of the real MLB 2K13, effective GPU compatibility, extraction, C++ generation, boot, title screen, performance, replay and stability. No build or installation was done on the owner's PC at the time of writing.

## Main sources
- https://github.com/rexglue/rexglue-sdk/releases/tag/v0.10.0
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/src/rexglue/commands/init_command.cpp
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/src/rexglue/commands/codegen_command.cpp
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/CMakePresets.json
- https://github.com/mdomangue26/The-Bigs-2-Recompiled/blob/master/docs/BUILDING.md
- https://github.com/sp00nznet/360tools/blob/main/docs/rexglue-workflow.md
- https://consolemods.org/wiki/Xbox_360:ISO_Extraction

## Sources and discarded experiments (2026-11-29)

References consulted in this round:

- https://github.com/sp00nznet/xboxrecomp — `docs/pipeline/06-debugging.md`. Provides the pattern
  "the title probed a device, got a no and silently skipped its initialization" and the crash
  address range table. Nothing specific about `MmAllocatePhysicalMemoryEx`.
- https://github.com/xenia-project/xenia — `src/xenia/kernel/xboxkrnl/xboxkrnl_memory.cc`.
  Same `protect_bits` check and same `sat_sub` for `min_addr_range`.
- https://github.com/rexglue/rexglue-sdk/issues/97 — ChromeHounds, same two
  `bad protection bits` lines, closed as title behavior.
- https://github.com/hedge-dev/XenonRecomp and https://github.com/freefrank/LostOdysseyRecomp —
  consulted as workflow references; no code from them was used.

Discarded experiments (do not repeat):

- `--gpu_allow_invalid_fetch_constants`: the timing difference was attributed to run-to-run
  variation; the flag is not the cause of the black screen.
- Guest date probe (2013-06-01): no effect; same pattern of content up to frame ~2160 and black
  at ~2340.
- `work\simde_compat.h` with `-include`: breaks `_mm_xor_ps`; do not use.

Pending consolidation into `patches/rexglue-v0.10.0.patch`:

- `simde/x86/sse.h`, `simde_mm_stream_pi`: exclude `__builtin_nontemporal_store` on clang < 20.
  Applied in the source submodule and reinstalled; must be exported with
  `git -C thirdparty/simde diff`.
- `xboxkrnl_memory.cpp`: write-combined bits imply READWRITE and `min_addr_range == 0xFFFFFFFF`
  has no lower bound. Reverted: no measurable improvement.
