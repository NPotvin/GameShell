# Mission 05 — The External Guidance Module

**Region:** Fabrication Bay  ·  **Skill:** `find_package()` + external libraries  ·  **Tests:** 4

## Objective
Not everything is built in-house. The student pulls in an **external dependency**
with `find_package()` — the canonical case is **Eigen** (a C++ linear-algebra
library) used by the ship's guidance math — and links it, version-checked.

## Story beat
The chassis and guidance are ready, but the guidance math is someone else's — a
third-party **guidance module**. The yard doesn't vendor the source; it *finds*
the installed module, checks it's new enough, and links against it.

## Learning outcomes
- `find_package(Eigen3 REQUIRED)` (or the module's config package) and
  `find_package(... VERSION ... REQUIRED)`.
- Consuming the imported target's interface (`Eigen3::Eigen`).
- Version checking and failure when the dependency is absent.
- The difference between a vendored library (mission 03/04) and an external one.

## Deliverable
- A `CMakeLists.txt` that `find_package()`s the external guidance library,
  version-checks it, and links it into the ship.

## Validation (check.sh / test.sh)
- **Test 1:** no `find_package` / dependency absent → configure fails → grader
  fails.
- **Test 2:** `find_package(<ext> ...)` present and dependency available → build
  links and runs the guidance computation → grader passes.
- **Test 3:** requested version newer than what's installed → configure fails →
  grader fails (proves the version gate works).
- **Test 4:** the imported target interface is used correctly (no manual
  include/link flags needed) → grader passes.
- `test.sh` writes its own correct `component.cxx` before checking (self-contained
  grader).

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed `component.cxx` that uses the external
  lib's API (Eigen `.matrix` / `VectorXf` etc.) and a `component_config.h` with a
  version string. Keep it isolated and self-contained — this is exactly the
  standing fix for the stale-seed bug — and `rm -f` before writing.
- `check.sh`: `cmake -S . -B build && cmake --build build`; assert it links the
  external lib and the output is correct.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- Exact dependency: Eigen3 (confirmed from prior build) — and which version to
  require.
- Whether to simulate "dependency too old" via a `find_package(VERSION ...)`
  gate in the grader.

## Lesson already baked in
The Eigen source seeded for this mission is exactly what **contaminated**
mission 01's `component.cxx` (the stale-seed bug). Keeping this mission's seed
isolated and self-contained is the standing fix.
