# Mission 02 — The Production Standard

**Region:** Fabrication Bay  ·  **Skill:** standardize the build  ·  **Tests:** 6

## Objective
A blueprint that builds once in a demo is not a production standard. The student
adds the conventions a real project needs: pin the **C++ standard**, enable
**warnings**, and standardize **output layout**. This is about making the ship's
build reproducible and sane.

## Story beat
The first blueprint flies in the lab. But different fabricators have different
toolchains and different habits. The yard needs a *standard*: the same standard,
the same warnings, the same output, every time — for the ship.

## Learning outcomes
- `set(CMAKE_CXX_STANDARD 17 CACHE STRING ...)` and `CMAKE_CXX_STANDARD_REQUIRED ON`.
- Warnings via `target_compile_options(... -Wall -Wextra)` or a directory property.
- Output location conventions (e.g. `RUNTIME_OUTPUT_DIRECTORY`,
  `CMAKE_RUNTIME_OUTPUT_DIRECTORY`).
- Generator-expressions / platform-independent flags.

## Deliverable
- A `CMakeLists.txt` that pins the C++ standard, turns on warnings, and places
  the ship's artifacts in the standard location `build/bin/` — all portable
  across toolchains.

## Validation (check.sh / test.sh)

The grade inspects the `CMakeLists.txt` and then checks the build, in this order:

- **Test 1 (inspection):** the standard is pinned. `CMakeLists.txt` declares
  `CMAKE_CXX_STANDARD` to 17, 20, or 23. On GCC 11+ the compiler default is already
  C++17, so behaviour alone can't tell a real pin from a lucky default -- the pin's
  effect only surfaces on an older toolchain, so its presence is the criterion.
- **Test 1b (inspection):** `CMAKE_CXX_STANDARD_REQUIRED ON` is also present.
  Without it the standard is advisory and silently ignored wherever the toolchain
  default is lower.
- **Test 2 (behaviour):** the project configures and builds
  (`cmake -S . -B build && cmake --build build`). If it fails to configure or
  build, the grade fails.
- **Test 3a (inspection):** `-Wall` and `-Wextra` are both applied (via
  `add_compile_options`, `target_compile_options`, or a directory property).
- **Test 3b (behaviour):** a warning-inducing construct actually surfaces -- a
  scratch compile under `-Wall -Wextra` emits at least one `warning:`. This guards
  against a toolchain that silently ignores the flags.
- **Test 4 (behaviour):** the artifact is in the standard location: `build/bin/SpecSheet`
  exists and runs. The student edits only `CMakeLists.txt`, so a present, runnable
  artifact in `build/bin/` is both necessary and sufficient.

`test.sh` asserts both directions (seeded stub fails, reference passes).

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed the **ship** (same sources as mission 01)
  with a `CMakeLists.txt` that lacks the standards. Each restart: `rm -f` the
  seeded files first, then write them.
- `check.sh`: configure + build; assert (a) it compiles with warnings *on*,
  (b) the artifact is in the configured output dir, (c) the ship runs.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Resolved for Nick
- **C++ standard:** 17. Chosen for portability across the yard's toolchains
  (GCC 7+/Clang 5+), not for features -- C++20 would tighten the toolchain bar
  for no gain on a ship build.
- **Warning set:** `-Wall -Wextra` (with `-Wpedantic` optional). Surfaced via
  `target_compile_options(...)` on the target, or a directory property for the
  whole project -- either is acceptable.
- **Output layout:** `build/bin/`, set with
  `set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")`. Keeps output
  out of the source tree and portable across generators; the artifact is
  therefore `build/bin/SpecSheet`.

> **Resolved for Nick (2026-12-02).** The acceptance criteria above are locked in:
> pin the C++ standard (17, `REQUIRED ON`), enable `-Wall -Wextra`, and place the
> ship's artifacts in `build/bin/`. No install targets or import targets this
> mission. `goal.txt` teaches exactly these three standards.
