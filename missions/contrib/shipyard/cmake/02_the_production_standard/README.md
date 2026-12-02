# Mission 02 — The Production Standard

**Region:** Fabrication Bay  ·  **Skill:** standardize the build  ·  **Tests:** 4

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
- **Test 1:** the standard is pinned. The grader checks that `CMakeLists.txt`
  declares the standard (`CMAKE_CXX_STANDARD 17`, or 20/23) **and**
  `CMAKE_CXX_STANDARD_REQUIRED ON`. This is verified by inspection, not by
  behaviour: on GCC 11+ the compiler default is already C++17, so a student who
  leaves the standard unpinned still compiles -- behaviour cannot tell a real pin
  from a lucky default. The pin's effect only surfaces on an older toolchain, so
  its presence is the criterion here. `CMAKE_CXX_STANDARD_REQUIRED ON` is graded
  too: without it the standard is advisory and silently ignored wherever the
  default is lower.
- **Test 2:** standard + warnings set → builds clean with warnings enabled,
  artifact in the standard location → grader passes.
- **Test 3:** a warning-inducing construct is actually surfaced (warnings on) →
  grader passes.
- **Test 4:** output lands in `build/bin/`, the location dictated by
  `CMAKE_RUNTIME_OUTPUT_DIRECTORY` → grader passes.
- `test.sh` asserts both directions.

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

> Design intent — confirm with Nick. The precise acceptance criteria above are my
> reconstruction of "production standard"; the exact features (warnings vs
> install layout vs import targets) should be nailed down before coding.
