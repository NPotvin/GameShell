# Mission 01 — The First Blueprint

**Region:** Fabrication Bay  ·  **Skill:** minimal `CMakeLists.txt`  ·  **Tests:** 3

## Objective
The student writes the smallest possible CMake project: `project()` to declare
it, and `add_executable()` to build the executable from its source. Then
they configure, generate, and build an **out-of-source** build and run the result.

## Story beat
The old Makefile is a mess. Time for a blueprint — a single `CMakeLists.txt`
that describes the ship. One project, one executable, three lines.

## Learning outcomes
- `project(<name> VERSION ... LANGUAGES CXX)` declares the project.
- `add_executable(<name> src.cxx)` maps a target to its sources.
- The out-of-source workflow: `cmake -S . -B build`, `cmake --build build`,
  then run the produced binary.
- CMake *generates* the build files; you don't hand-write them.

## Deliverable
- `CMakeLists.txt` with `project()` + `add_executable()` for the ship.

## Validation (check.sh / test.sh)
- **Test 1:** no `CMakeLists.txt` → `cmake` configure fails → grader fails.
- **Test 2:** correct minimal `CMakeLists.txt` → configure + build → the
  executable exists and runs (correct `sqrt` output) → grader passes.
- **Test 3:** `add_executable()` missing its source (or wrong target name) →
  configure/build fails → grader fails.
- `test.sh` asserts the fail/pass directions.

## Implementation plan
- `static.sh`: creates the world directory only (`mkdir -p "$GSH_HOME"`).
- `init.sh`: seed `component.cxx` — a **simple** program using `sqrt()` (NOT the
  Eigen variant; see the stale-seed lesson). This is the dynamic content, so it
  is regenerated on every restart: `rm -f` the file first (only on a path
  verified non-empty and intended — see the world README's init.sh `rm`-safety
  rule), then write it. Not the "seed only if absent" `static.sh` guard.
- `check.sh`: `cmake -S . -B build && cmake --build build`; assert the executable
  exists and its output matches the expected sqrt value.
- `test.sh`: self-verify against stub vs reference solution.
- `clean.sh`: `rm -rf build` and restore the seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- Exact source content and the expected numeric output to assert.
- Whether to also seed a stub `CMakeLists.txt` (empty/wrong) or leave the file
  absent so the student must create it.

## Lesson already baked in
This mission was the site of the **stale World seed** bug: its `component.cxx`
leaked the Eigen "guidance module" source from a later mission, so it failed to
compile (no system `Eigen/Dense`). Because every cmake mission seeds `component.cxx`
into the same region and `static.sh` won't overwrite an existing file, the wrong
version stuck. Mitigation: keep each mission's seed isolated and have `test.sh`
write its own correct `component.cxx` before grading.
