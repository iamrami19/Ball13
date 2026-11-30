# Known issues

Each entry separates **verified** (measured with a log, capture or stack) from **hypothesis**
(still to be confirmed). Guest addresses are stable; native addresses change on every
recompilation, so they are cited by generated function name.

---

## 1. Black screen after loading — BLOCKING

**Verified.**

| Time | Window |
|---|---|
| 22 s | Title, "Press START to continue", "Loading Settings from Dummy HDD" |
| 42–65 s | "Loading Player Progression", "Loading User Profile" |
| 85 s | Uniform black, process alive |
| 150 s | Uniform black, process alive |

Also checked:

- **It is not a long transition.** At 150 s it is still black.
- **Swaps continue.** `IssueSwap` probe: the front buffer stays at `0x0282A000`, 1280×720, for
  2641 swaps. No surface change.
- **Draws continue.** `IssueDraw` probe: state before and after the black screen is identical
  (`edram=4`, `pitch=1280`, `z_en=1`, `z_func=3`, `z_write=0`, `zb=0x2D0`, `zfmt=0`, `cb=0`,
  `cfmt=0`). Late draws are small triangle strips (indices 4, 9, 15, 82), consistent with UI
  quads.
- **It does not depend on issues 2, 3 and 4.** A 150 s run finished with zero
  "Unhandled guest access violation".

**Main hypothesis:** the EDRAM resolve to the front buffer stops writing, or writes to a surface
that is no longer presented. The UI quads would arrive with off-screen vertices or sampling a
black texture; the two possibilities are not yet distinguished.

**Next experiment:** instrument the resolve in `src/graphics/d3d12/command_processor.cpp` and
count resolves before and after the black screen.

---

## 2. Write to invalid address `0x078B3702`

**Verified in an instrumented run.**

- Function: `sub_822E8970` (`generated/default/mlb2k13_recomp.132.cpp`, around line 6546).
- Instruction: `stw r10,124(r11)`.
- The path reaching it is the one that assigns the alternate resource to object field `+116`.

**Hypothesis:** `r11` comes from an object whose `+116` field was never initialized because the
previous allocation returned 0. Not confirmed.

---

## 3. Corrupt pointer read in `sub_8258DD60`

**Verified in an instrumented run.**

- `sub_8258EC58` passes `r4 = r31+80` and `r3 = *(r31)`.
- `sub_8258DD60` checks `r4 == *(r3+1716)+80` and then reads `*(r4+20)` and `*(r4+24)`.
- Trace: `r4=0xBB1CE220`, `+20=0x65F99DAF`, `+24=0x01DE0999` → violation on the first call.
- Object `0xBB1CE1D0` has garbage at `+100` and `+104`.

**Hypothesis:** same origin as issue 2 — object fields left uninitialized by a failed
allocation. The structure is initialized in `sub_8258D860` (`mlb2k13_recomp.14.cpp`, lines
17720–18355), which writes `+100`/`+104` from the stack.

---

## 4. `MmAllocatePhysicalMemoryEx` returns 0 for 4 MB write-combined

**Verified, and ruled out as the cause of the black screen.**

Actual request from the title, captured with a temporary probe:

```
size=0x400000  protect=0x20000400  min=0xFFFFFFFF  max=0x04000000  align=0x4000000
```

`0x20000000` = `X_MEM_LARGE_PAGES`, `0x400` = `X_PAGE_WRITECOMBINE`. It does not include
`X_PAGE_READWRITE`, which is why the SDK logged `bad protection bits` and returned 0. Callers:
`sub_8287A278` (`mlb2k13_recomp.103.cpp:29161`), at `lr=8287A2E8` and `lr=8287A314`.

Real sequence for heap `0xa0000000`, size `0x20000000`, page `0x10000`:

| Step | Measurement |
|---|---|
| alloc 1 `0x1eb80000` | `parent_address=0x1120000`, `free_after=295` |
| Release parent heap | `base_page=4384 pages=125824 free_after=126119` |
| Release heap `0xa0000000` | `base_page=274 pages=7864 free_after=8140` |
| alloc 2 `0x1da80000` | `parent_address=0x2220000`, `free_after=4647` |
| 4 MB alloc aligned to 64 MB | fails: only 4647 pages (~18 MB) remain |

The title **does free** the 492 MB block before requesting the 474 MB one. There is no overlap
and no allocator defect. Real hardware behaves the same way: 474 MB plus the rest leaves no gap
for 4 MB aligned to 64 MB. Returning 0 is the expected behavior and the title handles it.

Xenia applies the same rejection (`xboxkrnl_memory.cc`), and issue
[rexglue#97](https://github.com/rexglue/rexglue-sdk/issues/97) shows the same pair of lines in
ChromeHounds, closed as title-specific behavior.

**Conclusion:** do not pursue this path. The `protect_bits` and `min_addr_range` changes that
were tried were reverted for producing no measurable improvement.

---

## 5. Missing `UPDATE:\` device

**Verified.**

```
[warning] [fs] VFS: 'UPDATE:\' -> [no device]
[error]   [fs] ResolvePath(UPDATE:\) failed - device not found
```

The title probes an update drive that does not exist in the port. Whether the title skips
dependent initialization after that "no" has not been checked.

---

## 6. Kernel exports left as stubs

**Verified in the boot log.**

- `XFileFsDeviceInformation` — stub.
- `IoDismountVolumeByFileHandle(0xf800004c)` — stub, twice.

These are boot-time queries; their impact on issue 1 has not been measured.

---

## How to add an issue

Open an issue with the bug template and include: SDK version, GPU, `--game_data_root` path
(without attaching files), log from `out/`, capture if applicable, and the call stack. Without
evidence the issue stays as "unconfirmed".
