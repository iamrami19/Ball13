# SDK patches

A single cumulative diff against the pinned SDK **v0.10.0** (commit `f5337cd`):
`rexglue-v0.10.0.patch`.

Rules:

- One patch file only. No per-experiment loose patches.
- Every entry needs a reproducible failure and a before/after measurement recorded in
  `docs/MEMORY.md`.
- Experiments that do not improve the measurement are reverted and recorded in
  `docs/RESEARCH.md`.
- The SDK tree is not included in the repository.

## Current content

| File | Change | Reason |
|---|---|---|
| `thirdparty/simde/simde/x86/sse.h` | `simde_mm_stream_pi` does not use `__builtin_nontemporal_store` on clang < 20 | Clang 19 rejects the non-temporal store on `simde__m64` and the link fails with an undefined `_mm_xor_ps` |

`thirdparty/simde` is a submodule. The change lives in the submodule and must be exported with
`git -C thirdparty/simde diff` when generating the cumulative patch.

## Reverted

- `xboxkrnl_memory.cpp`: accept `X_PAGE_WRITECOMBINE` without `X_PAGE_READWRITE` and treat
  `min_addr_range == 0xFFFFFFFF` as having no lower bound. It did not change visible behavior;
  the allocation still returns 0 for a real lack of a gap. See `docs/BUGS.md`, issue 4.
