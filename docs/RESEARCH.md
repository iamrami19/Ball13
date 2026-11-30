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

## elripalda/mlb2k7-recomp — same engine family, working port (2026-11-30)

Reference: https://github.com/elripalda/mlb2k7-recomp — MLB 2K7 (Xbox 360) recompiled with
ReXGlue, GPL-3.0, reported 1440p at a locked 60 FPS. Same engine lineage as 2K13, so its
workarounds were tested here one variable at a time.

What it contains:

- `project/src/gpu_fix.cpp`: rewrites `k_8_8_8_8_GAMMA` colour targets to `k_8_8_8_8` by hooking
  `CommandProcessor::WriteRegister` / `WriteRegistersFromMem` through vtable slots. Fixes
  washed-out colours and faded jersey numbers, not a black screen.
- `project/src/mlb_app.cpp`: sets `direct_host_resolve=false` ("the direct path hangs at the
  first loading screen"), `occlusion_query_enable=false`, `use_fuzzy_alpha_epsilon=true`.
- `sdk/rexglue-sdk-0.10.1.patch`: only a once-per-frame log guard in
  `src/graphics/util/draw.cpp`, version overrides and FidelityFX defines. Nothing about resolve
  or colour output.
- Built against SDK **0.10.1**; this port is pinned to 0.10.0.

Experiments run on 2K13 (one variable each, capture at 22/45/85 s):

| Flag | Result | Verdict |
|---|---|---|
| `--direct_host_resolve=false` | Black at 85 s, identical to baseline (`dhr-85s.png`, 10143 bytes) | Discarded |
| `--use_fuzzy_alpha_epsilon=true` | Process died at ~53 s: `Unhandled guest access violation: read of guest 0x1F8C8078` | Discarded |

Not tested: the gamma render target rewrite. It targets colour accuracy, and the ColorProbe
already showed a stable gamma ramp, so it does not explain a fully black frame.

Open lead: the 2K7 port builds against SDK 0.10.1 while this port is pinned to 0.10.0. Whether
0.10.1 changes resolve or presentation behaviour is unverified and would require re-pinning.

## 2026-11-30 — What is failing: measured state after the GPU probes

Build is healthy. The failure is in the guest's rendering output.

Verified this session (each experiment one variable, capture at 22/45/85 s):

| Experiment | Result | Verdict |
|---|---|---|
| Baseline restored (SDK 0.10.0, clean generated code) | 144/144 objects, 0 errors, title at 22 s, black at 45 s | Reference |
| `--direct_host_resolve=false` | Black at 85 s, identical to baseline | Discarded |
| `--use_fuzzy_alpha_epsilon=true` | Crash at ~53 s: read of guest `0x1F8C8078` | Discarded |
| Depth func forced to `ALWAYS` in `pipeline_cache.cpp` | Black at 45 s, then crash at `0x1F8C8078` | Discarded |
| SDK 0.12.0 (downloaded `win-amd64`) | Cannot link: `IMPORTED_IMPLIB not set` for `rex::filesystem`, `rex::apu`, `rex::hid`, `rex::ui`, `rex::gpu` | Blocked, package defect |

Probe measurements (temporary, reverted, grep count 0):

- `[DRAW-PROBE]` in `D3D12CommandProcessor::IssueDraw`: late draws are `prim=6`
  (`kTriangleStrip`), `idx=4` and `idx=47`, `vp=(0,0,1280,720)`, `sc=(0,0,1280,720)`.
  Geometry covers the whole screen; viewport and scissor are not the cause.
- `[RESOLVE-PROBE]` in `D3D12RenderTargetCache::Resolve`: 8400+ resolves, alternating
  `copy_dest_base=0x282a000` (`dest_info=0x1000300`, the front buffer) and
  `copy_dest_base=0xfc11000`/`0xfd12000` (`dest_info=0x1000302`). Resolves keep running
  through the black.
- `[DEPTH-PROBE]`: first depth state is `func=7` (`kGreaterEqual`), `write=1`.

Conclusion: draws cover the screen, resolves write to the front buffer, swaps continue, and
the frame is still black. The remaining candidates are the source render target contents
(cleared to black or never written) and the resolve's source sampling. The depth test is
ruled out.

Open defect: `0x1F8C8078` guest read appears in two independent experiments. It is a low,
non-heap address, consistent with a corrupted pointer rather than a legitimate allocation.
