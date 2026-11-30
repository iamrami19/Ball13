# Project memory — MLB 2K13 native Windows port

Updated 2026-11-30. Maintain this file after every milestone and significant experiment. **Never log game contents, private paths beyond what is necessary, keys, or copyrighted assets.**

## Decisions fixed by owner

- SDK: `rexglue/rexglue-sdk`, tag `v0.10.0` (commit prefix `f5337cd`).
- Work folder: `C:\Project` (not accessible from this session).
- Build goal: native Windows executable using SDK's kernel, D3D12 GPU and audio; no replacement renderer/kernel.
- Ordered milestones: title screen -> crash fixes -> input replay -> frame pacing at 60 fps -> QoL -> source-only GitHub release.
- No game data or generated recompiled code in repository. No installs/deletion/push/publish without prior approval. No test builds while playing.
- Measure before changes. One documented SDK patch diff, retain only improvements.

## Verified externally (source inspection, **not** local runtime)

- Official `v0.10.0` release and tag exist; official release identifies commit prefix `f5337cd`.
- v0.10.0 `rexglue init` requires an existing extracted XEX and accepts `--project-name`, `--project-root`, `--xex-path`, optionally `--game-root`.
- v0.10.0 `rexglue codegen` takes a manifest TOML as positional argument and can auto-discover `*_manifest.toml` in the working directory.
- SDK's v0.10.0 Windows preset includes `win-amd64` and `win-amd64-release`; project init template uses `win-amd64-debug` and `win-amd64-release`.
- SDK license file is BSD-3-Clause.

## Unverified / assumptions

- The user's ISO is from Xbox 360 and contains a usable extracted XEX.
- Exact ISO path, extracted XEX path, GPU model, controller model are placeholders, not facts.
- Clang, Ninja, Git, CMake, Visual Studio C++ tools, D3D12 GPU driver on the Windows PC.
- Successful compilation of the SDK and title codegen and app; game compatibility/boot; frame rate and input mapping.
- Exact downstream native executable path; inspect CMake output after building.

## Milestone summary

| Milestone | Status | Evidence | Next gate |
|---|---|---|---|
| 1 SDK + title screen | PARTIAL | Title capture at 22 s; loading dialogs at 42–65 s; black at 85 s | Usable main menu |
| 2 Crash fixes | IN PROGRESS | Allocation path measured and ruled out | Black screen, invalid writes, stubs |
| 3 Input record/replay | BLOCKED | none | Crash baseline |
| 4 60fps frame pacing | BLOCKED | none | Replay baseline |
| 5 QoL | BLOCKED | none | Stable framerate |
| 6 Publish | PARTIAL | `iamrami19/Ball13` public, commit `555255d` | Source-only releases |

## Experiment log (append only, include rollback)

| Date | Repro ID | Baseline measurement / stack | Patch ID | After measurement | Keep / Revert | Notes |
|---|---|---|---|---|---|---|
| | | | | | | |

## Milestone 1 checklist

- [x] Owner explicitly approves install/build and confirms not playing
- [x] Non-sensitive prerequisites confirmed with read-only script
- [x] Extracted XEX found outside repository, ISO/game dump retained locally
- [x] SDK checked out with `v0.10.0` and actual HEAD hash recorded
- [x] SDK configured, built and installed; logs retained outside Git
- [x] `rexglue init` produced app project with extracted XEX path
- [x] `rexglue codegen` run, warnings and logs recorded locally
- [x] Native game built and booted; screenshot/title screen observed
- [ ] Usable main menu and verified game session
- [x] User reviews results before milestone 2

## External references inspected 2026-11-15

- https://github.com/rexglue/rexglue-sdk/releases/tag/v0.10.0
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/src/rexglue/commands/init_command.cpp
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/src/rexglue/commands/codegen_command.cpp
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/CMakePresets.json
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/resources/templates/init/cmake_presets.inja
- https://raw.githubusercontent.com/rexglue/rexglue-sdk/v0.10.0/LICENSE

## 2026-11-15 — Second session: research, no builds executed

- Repositories consulted: The Bigs 2 Recompiled (the closest example), Army of Two, Splatterhouse and Sonic Unleashed; 360tools for triage.
- Confirmed from tag v0.10.0 the flags `init --project-name --xex-path --game-root --project-root`, `codegen [manifest]` and preset `win-amd64`. The old wiki offers examples with obsolete options.
- Added `docs/RESEARCH.md`, `docs/MILESTONES.md`, `scripts/inspect-game.ps1`; fixed the plan to define `$rex` before codegen and use the explicit CMake prefix.
- No installation, extraction, compilation, codegen, game testing, generated code or publication. Milestone 1 PENDING.
- Waiting for permission for risky operations, real ISO/XEX and confirmation that the owner is not playing.

## 2026-11-15 — Inspection and local preparation

- The project lives in the MLB2K13-Recomp subfolder. The parent folder holds the game files and stays outside the repository.
- default.xex: 4,792,320 bytes, XEX2 header. Full integrity and compatibility still pending. No ISO found in the folder.
- Versions checked: Git 2.56.0, CMake 4.4.4, Clang x64 19.1.5 and Ninja 1.12.1. Clang and Ninja are in VS 2022 Build Tools. Windows SDK located: 10.0.26100.0.
- The SDK has not been installed or compiled. The game has not been initialized, recompiled or launched.
- SDK changes will be consolidated in patches/rexglue-v0.10.0.patch once a verified change exists.
- Windows blocked access to the official win-amd64 ZIP during SHA-256 verification. Its integrity remains unverified.
- Sources downloaded: v0.10.0, commit f5337cdc947ff6d4c4196737e2c807a48f2a1fc2, 23 submodules verified.
- First Release build: failed in lzxd.c because the symlink was left as text. A single diff was saved that uses the original libmspack source and headers.
- The SDK was built in Release, installed locally and its CLI checked.
- CLI verified: 0.10.0. Local XEX SHA-256: F722C338A6BD14E0B6AB8C61502F4398E93E721A43E488E3269ED11795C87D0F.
- rexglue init completed. codegen exit code: 0. Local diagnostic: codegen-phase1.log.
- Port configuration: win-amd64-release. Build result: 0. Diagnostic: build-phase1.log.
- Generated code: 283 files. Warnings: two unimplemented vmaxuw, one unresolved conditional branch and one function exceeding the target generated file size.
- The port linked correctly in Release. Executable: out/build/win-amd64-release/mlb2k13.exe.
- The automated review refused to open the port and requested a specific permission for the launch. The test was not run.
- Authorized boot test: PID 4128. Still alive, window: mlb2k13 [rexglue-v0.10.0-Release]. Diagnostic: boot-phase1.log.
- Second boot with the SDK Xenos plugin. PID 19924. Exited with code 1. Diagnostic: boot-phase1-xenos.log.
- Third boot with rexgpu-xenos.dll next to the executable and --gpu_plugin xenos. PID 20136. Exited with code -1073740791. Diagnostic: boot-phase1-d3d12.log.
- Confirmed that 0x82949080 contains XEX code and was missing from the table. Manifest fixed with range up to 0x82949178. Registration and build verified. New boot: exited with code -1073740791. See boot-function-registration.log.
- The new test passed the call at 0x82949080, initialized audio and stopped on an unregistered call at 0x828E1A30. The title screen is still pending. The MmAllocatePhysicalMemoryEx warnings persist.
- 0x828E1A30 was registered with exclusive end 0x828E1A68. 0x828E1A44 remained as an internal block and the branch resolved to 0x828E1A3C. Release build verified. Boot: exited with code -1073740791. [2026-11-15 13:00:01.565] [critical] [core] [t7668] [FATAL] Call to invalid or unregistered function at guest address 0x82943900. See boot-828e1a30.log.
- XEX audit: 54 indirect targets added to the manifest and checked against the 43775-entry table. Criteria: references in tables with at least three already-known targets, start after a control transfer, and boundaries verified through PPC flow. No further SDK changes. Boot: exited with code -1073741795. See boot-function-audit.log.
- The test passed the failure at 0x82943900. The process exited with 0xC000001D (illegal instruction); the log does not identify the exact instruction and the title screen is still pending. The static audit does not prove full coverage of targets computed at runtime.
- The user heard audio in the previous test before it closed. The diagnostic captured UD2 at mlb2k13.exe+0x1A50EDF, function 0x822ED210, caused by a switch generated with a single case. The XEX table at 0x822ED3CC has twelve targets. Added to the manifest and all twelve cases verified after building.
- New test after fixing the table: still alive, window: mlb2k13 [rexglue-v0.10.0-Release]. See boot-switch-822ed3c8.log.
- Visual confirmation after fixing the table: the game rendered Saving Roster, Saving Difficulty Sliders and Saving MLB Today. Save files were created, including Player Progression.PPF, in out/phase1-user. Last capture: black background; process 21052 was still open and responding. The title screen was not verified. Partial native stack and original exception bytes in debug-illegal-instruction.log.
- With the existing saves, a black screen was reproduced followed by 0xC0000005 after 27–29 s. The debugger captured native RVA 0x1CF660D, which the link map placed in sub_82893818. The PPC instruction at 0x82893868 (stw r9,12(r8)) uses r8=0, read from 8(r4). The origin of the null and its relation to the rejected physical allocations have not been confirmed. See boot-existing-saves.log, debug-null-write.log and boot-null-write-trace.log.
- Clean profile test: black screen without immediate exit; saves were created. Sampling observed an active thread at 0x828F86C0 and several waiting threads. The trace showed successful alternate physical allocations after the two rejections. vmaxuw and the CTR conditional branches to known functions were fixed in the single SDK diff. Build and generated code checked.
- Test with the fixed SDK and existing saves. Exit: -1073741819. See boot-after-ppc-fixes.log.
- Control with a copy of the profile without User.USR or its header. Exit: -1073741819. See boot-profile-without-usr.log.
- After the PPC fixes, the existing profile and a copy without User.USR reproduce the same write at 0x0000000C. Omitting that file does not prevent the failure. Both fixes remove verified translation errors but did not improve boot. Phase 1 open; still to trace who zeroed the block link used by 0x82893868.
- Watchpoint and disassembly: ByteStream::Write overwrote the link while loading a profile setting. 0x63E83FFF stored 1024 bytes and encodes a reservation of 1000. XamUserReadProfileSettings now computes the larger of both sizes and returns the required length when the buffer is insufficient. Runtime rebuilt, single diff updated. Test with existing save: alive after 42 s. See boot-after-profile-buffer.log.
- After fixing the buffer size, with existing saves it passed 42 s without the previous violation; the visual check showed black. Control with a new profile: alive after 45 s. See boot-profile-buffer-new.log.
- Visual check of the new profile: Saving MLB Today appeared and then the screen went black again. The title screen was not confirmed. The buffer fix passed the previous exit time in both controls.
- Black screen: main thread sampling pointed at NtWaitForSingleObjectEx. With temporary instrumentation, event F800009C returned success repeatedly and D3D12 kept receiving swaps (at least 4200, 1280x720). The MLB 2K13 cover was observed with Loading Player Progression during loading and then black. The normal build also showed black, both with presentation on the window thread and with a copy of the profile without Player Progression. The interactive menu is still pending. Next measurement: check whether the guest frame contains color before reaching the window. See boot-black-probe.log and post-save-stacks.log.
- Direct3D 12, presenter pixel readback: sample 2520 had 837239 of 921600 pixels with color; sample 2700 and later fully black, although frame swaps continued. The cover was seen while loading MLB Today / Living Season. Both the ROV path and readback_resolve=full reproduced the transition to 0 colored pixels. The black already exists in the ReXGlue output image before being shown in the window. Still to distinguish whether the game stops emitting UI draws or they are lost during rendering or frame conversion. Temporary diagnostic reverted in sources. Logs boot-pixel-probe.log, boot-pixel-probe-rov.log and boot-pixel-probe-readback.log.

## 2026-11-29 — Draw calls during the black screen
- The port keeps emitting draws. In the first sample, on switching to black the 180-frame interval went from about 12000 to 159080 draw calls and kept 180 copies.
- Second diagnostic copy: every observed call reached the final success return of IssueDraw (timeline line 2741); no error returns or early discards were observed. This verifies the SDK CPU path; it does not prove that every draw produces pixels.
- Disabling d3d12_bindless through a test argument kept the process alive for 55 seconds and the visual check showed black again.
- Instrumentation was reverted in the sources. The single patch keeps the previous fixes. The menu is still pending. Logs boot-draw-probe.log, boot-draw-reasons.log and boot-no-bindless.log.
- Next concrete diagnostic: compare color write masks, active shaders and the gamma ramp between the loading image and the black scene to locate the stage that removes color.
- 2026-11-29: ColorProbe confirmed a stable gamma (red table mean 503, max 1023; PWL mean 33024, max 65472) and zero draws with an empty color mask in the measured intervals. Draws with a pixel shader and color write continue during the transition.
- The ColorProbe test ended with an invalid write at 0x4806A87C. The same exit was reproduced with the normal build under debugging. RVA 0x2932EB1, function 0x822E8970. The disassembly places it at stw r10,124(r11), after reading link 116(r29); the target implies r11=0x4806A800. Still to capture who writes that link. This corruption has not been shown to be the cause of all black-screen cases.
- New evidence: boot-color-probe.log, debug-scene.log and boot-scene-debug.log. Temporary instrumentation restored in sources; the fixes patch stays single. Phase 1 remains open.

## 2026-11-29 — Real window, swap and surface captures
- Verified access to the machine and all paths. No mlb2k13 or rexgpu processes were running.
- Internal date test (out\guest-date-probe, 2013-06-01): no effect. Same pattern as boot-pixel-probe-readback.log, content up to frame ~2160 and black at 2340. See boot-guest-date-probe.log.
- Real window captures with PrintWindow (work\capture-window.ps1): 22 s cover with "Press START to continue"; 45–65 s Loading Player Progression and Loading User Profile dialogs; 85 s and 150 s pure black with the process alive. It is not a long transition. See out\window-capture\.
- Control without --gpu_allow_invalid_fetch_constants at the same marks: image at 65 s, further than with the flag (black at 45 s). The flag is not the cause; the difference was timing. Discarded.
- 150 s run: zero invalid accesses. The black screen does not depend on failures A/B/C.
- IssueSwap probe: the front buffer never changes, 0x0282A000 at 1280x720 across 2641 swaps. No swap change. See boot-swap-probe.log.
- IssueDraw probe: before and after the black screen, edram=4, pitch=1280, z_en=1, z_func=3 (less-equal), z_write=0, zb=0x000002D0, zfmt=0, cb=0x00000000, cfmt=0. No color or depth surface change. Later draws are small triangle strips (idx=4, 9, 15, 82), consistent with UI quads. See boot-surf-probe.log.
- Failure C confirmed at the instruction: sub_8258EC58 passes r4=r31+80 and r3=*(r31); sub_8258DD60 compares r4 with *(r3+1716)+80 and, if they match, reads *(r4+20) and *(r4+24). Trace: r4=0xBB1CE220, +20=0x65F99DAF, +24=0x01DE0999, and the violation occurs on the first call. The object at 0xBB1CE1D0 has garbage at +100 and +104. It is intermittent: it did not appear in the 150 s run.
- MmAllocatePhysicalMemoryEx rejects two calls at boot because protect_bits does not include X_PAGE_READONLY (0x2) or X_PAGE_READWRITE (0x4) and returns 0. Code in _sdk\rexglue-sdk\src\kernel\xboxkrnl\xboxkrnl_memory.cpp:355. Still to record the real bits the title passes.
- Temporary instrumentation reverted in generated\default\mlb2k13_recomp.{47,132,133}.cpp and in _sdk\rexglue-sdk\src\graphics\d3d12\command_processor.cpp. Verified with grep: zero leftovers.
- Toolchain: the link failed with an undefined _mm_xor_ps. Cause: CMakeCache.txt retained CMAKE_CXX_FLAGS=-isystem .../MSVC/14.44/include, which put MSVC's xmmintrin.h ahead of clang's. With vcvars64 from VS2022 and an empty CMAKE_CXX_FLAGS the link completes 146/146. It was also necessary to exclude simde_mm_stream_pi on clang < 20 in simde/x86/sse.h.
- A failed link deletes mlb2k13.exe. Intact copy at out\guest-date-baseline\mlb2k13.exe, SHA-256 1395f7a3eb3115a08bd47eb393a7ad610a611868d0111af14b4e3a09b014b395.
- Next concrete step: record the real protect_bits of MmAllocatePhysicalMemoryEx and determine whether the title uses the returned 0; and check whether the UI quads after the black screen arrive with off-screen vertices or with a black texture.

## 2026-11-29 — MmAllocatePhysicalMemoryEx: real bits and allocation overlap

Measured facts (not hypotheses), with the port built against the installed SDK:

1. The title requests two 4 MB write-combined blocks aligned to 64 MB:
   `size=0x400000 protect=0x20000400 min=0xFFFFFFFF max=0x04000000 align=0x4000000`.
   `0x20000000` = `X_MEM_LARGE_PAGES`, `0x400` = `X_PAGE_WRITECOMBINE`; it does not include
   `X_PAGE_READWRITE`. Callers: `sub_8287A278` (recomp.103.cpp:29161), at
   `lr=8287A2E8` and `lr=8287A314`, both via `sub_82924C38` (recomp.14.cpp).
   Temporary `[PROTECT-PROBE]` probe in `sub_82924CC0`/`sub_82924C38`: 2 lines, then reverted.

2. Xenia applies the same rejection (`bad protection bits` → return 0), so the 0 is not
   exclusive to ReXGlue. Issue rexglue#97 (ChromeHounds) shows the same pair of lines
   and was closed as title-specific behavior.

3. Change kept in the SDK (`src/kernel/xboxkrnl/xboxkrnl_memory.cpp`):
   - if READONLY/READWRITE are missing but WRITECOMBINE or NOCACHE is present, READWRITE is added
     (write-combined memory is still readable/writable);
   - `min_addr_range == 0xFFFFFFFF` is treated as "no lower bound" instead of
     `sat_sub` → 0.
   With this the allocation is no longer rejected at the check, but **it still returns 0**
   because the heap finds no contiguous range. It does not change visible behavior.

4. **Correction of a previous finding of mine (it was wrong).** With tracing in
   `PhysicalHeap::AllocRange` and in `BaseHeap::Release` the real sequence is visible:
   - alloc 1 `size=0x1eb80000` → `parent_address=0x1120000`, `free_after=295`
   - `Release self=<parent heap> base_page=4384 pages=125824 free_after=126119`
   - `Release self=<heap 0xa0000000> base_page=274 pages=7864 free_after=8140`
   - alloc 2 `size=0x1da80000` → `parent_address=0x2220000`, `free_after=4647`
   The title **does free** the 492 MB block before requesting the 474 MB one. There is no
   overlap and no allocator bug: my previous conclusion was incorrect and is annulled.
   `MmFreePhysicalMemory` does not appear in the trace because the release arrives through
   another path.

5. Real consequence: after alloc 2 there are 4647 free 4 KB pages (~18 MB) in the 512 MB heap,
   and the 4 MB block aligned to 64 MB does not fit. Real hardware behaves the same way
   (474 MB + the rest > 512 MB), so returning 0 is the expected behavior and the title handles
   it. **This allocation is not the cause of the black screen.**

6. Status: all probes reverted. `git checkout` of `xmemory.cpp` and
   `xboxkrnl_memory.cpp`; 0 matches for `HEAP-PROBE`/`PROTECT-PROBE`. The `protect_bits` change
   and the `min_addr_range` change were also reverted for producing no measurable improvement.
   Only the simde patch remains, in the `thirdparty/simde` submodule.

Next line of investigation (not the allocation): the black screen with draws and swaps active
points at the EDRAM resolve to the front buffer. Instrument the resolve in
`src/graphics/d3d12/command_processor.cpp` and count resolves before and after the black screen.

## 2026-11-30 — Publication

- Public repository `iamrami19/Ball13`, commit `555255d` (25 files, 1948 lines), then `a8d58b7`
  for the milestone update. Local and `origin/main` identical.
- Source audit `scripts/verify-source-only.ps1`: no forbidden paths, largest file 24 KB.
- Description and topics configured; issues enabled, wiki disabled.
- Repository content translated to English (commit `18d9540`).
- Source-only release `v0.1.0` published as a prerelease: tag `v0.1.0` on `b01f78d`, no binary
  assets, source archive 48 KB / 25 files audited with zero forbidden paths.

## 2026-11-30 — Cross-check against elripalda/mlb2k7-recomp

- Reference port of MLB 2K7 on ReXGlue, reported working at 60 FPS. Same engine family.
- `--direct_host_resolve=false` (their workaround for a hang at the first loading screen):
  tested on 2K13, still black at 85 s, capture identical in size to the baseline. Discarded.
- `--use_fuzzy_alpha_epsilon=true`: tested, process died at ~53 s with
  `Unhandled guest access violation: read of guest 0x1F8C8078`. Discarded.
- Their `gpu_fix.cpp` rewrites `8_8_8_8_GAMMA` colour targets to `8_8_8_8`; it targets
  washed-out colours, not a black frame. Not applied.
- Their SDK patch is a once-per-frame log guard plus version and FidelityFX defines. Nothing
  about resolve or colour output.
- They build against SDK 0.10.1; this port is pinned to 0.10.0. Unverified lead, would require
  re-pinning the SDK.
- No source change kept. Captures: `out/window-capture/dhr-*.png`, `fuzzy-*.png`.
