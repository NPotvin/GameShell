# Mission 01 — The First Blueprint

**Region:** Fabrication Bay  ·  **Skill:** minimal `CMakeLists.txt`  ·  **Tests:** 3

## Objective
The student writes the smallest possible CMake project: `project()` to declare
it, and `add_executable()` to build the ship's executable from its source. Then
they configure, generate, and build an **out-of-source** build and run the result.

## Story beat
The old Makefile is a mess. Time for a blueprint — a single `CMakeLists.txt`
that describes the ship. One project, one executable, three lines. The ship is
the same one the Rig forged (`Propeller.cxx` + the eight parts + the config
headers); this mission only adds the CMake that builds it.

## Learning outcomes
- `project(<name> VERSION ... LANGUAGES CXX)` declares the project.
- `add_executable(<name> src.cxx ...)` maps a target to its sources.
- The out-of-source workflow: `cmake -S . -B build`, `cmake --build build`,
  then run the produced binary.
- CMake *generates* the build files; you don't hand-write them.

## Deliverable
- `CMakeLists.txt` with `project()` + `add_executable()` for the ship.

## Validation (check.sh / test.sh)
- **Test 1:** no `CMakeLists.txt` → `cmake` configure fails → grader fails.
- **Test 2:** correct minimal `CMakeLists.txt` → configure + build → the
  executable exists and runs, printing the assembled ship → grader passes.
- **Test 3:** `add_executable()` missing its source (or wrong target name) →
  configure/build fails → grader fails.
- `test.sh` asserts the fail/pass directions.

## Implementation plan
- `static.sh`: creates the world directory only (`mkdir -p "$GSH_HOME"`).
- `init.sh`: regenerate the bench — seed the **ship's real sources** (the eight
  parts, `ShipPart.h`, `IgnitorConfig.h`, `InjectorConfig.h`, and
  `Propeller.cxx`) — NOT a generic `component.cxx`. This is the dynamic content,
  so it is regenerated on every restart: `rm -f` the files first (only on a path
  verified non-empty and intended — see the world README's init.sh `rm`-safety
  rule), then write them. Not the "seed only if absent" `static.sh` guard.
- `check.sh`: `cmake -S . -B build && cmake --build build`; assert the executable
  exists and its output matches the assembled ship.
- `test.sh`: self-verify against stub vs reference solution.
- `clean.sh`: `rm -rf build` and restore the seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- The exact expected ship output to assert (the assembled `Propeller` art).
- Whether to also seed a stub `CMakeLists.txt` (empty/wrong) or leave the file
  absent so the student must create it.

## Lesson already baked in
The stale-World-seed bug (see the world README's "Known lessons") taught this arc
to seed each mission into its own isolated region and to have `test.sh` write its
own correct seed before grading. Every mission now seeds the ship's real sources
into its own region, so the contamination path is closed.
