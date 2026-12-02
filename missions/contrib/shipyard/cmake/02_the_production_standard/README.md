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
  the ship's artifacts in a standard location — all portable across toolchains.

## Validation (check.sh / test.sh)
- **Test 1:** no standard pin → builds with an implementation default → grader
  fails (e.g. uses a C++17 feature that a lower default rejects).
- **Test 2:** standard + warnings set → builds clean with warnings enabled,
  artifact in the standard location → grader passes.
- **Test 3:** a warning-inducing construct is actually surfaced (warnings on) →
  grader passes.
- **Test 4:** output lands where the standard dictates → grader passes.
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

## Open questions for Nick
- The specific C++ standard (17 vs 20) and warning set.
- Where the "standard output layout" should be (bin/ next to source? a
  dedicated build dir?).

> Design intent — confirm with Nick. The precise acceptance criteria above are my
> reconstruction of "production standard"; the exact features (warnings vs
> install layout vs import targets) should be nailed down before coding.
