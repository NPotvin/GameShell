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
- **Test 1:** stub `CMakeLists.txt` (empty, with a `# TODO` note, no `project()`/
  `add_executable()`) → configure/build succeeds but defines no target → the
  executable artifact is missing → grader fails.
- **Test 2:** correct minimal `CMakeLists.txt` → configure + build → the
  product of the build — the executable `SpecSheet` — exists → grader passes.
  The student edits only the build file, never the (fixed, seeded) sources, so a
  present artifact is both necessary and sufficient: any incomplete or wrong
  target fails the link. What the binary prints is not graded.
- **Test 3:** `add_executable()` missing its source (or wrong target name) →
  build fails → grader fails.
- `test.sh` asserts the fail/pass directions.

## Implementation plan
- `static.sh`: creates the world directory only (`mkdir -p "$GSH_HOME"`).
- `init.sh`: regenerate the bench — seed the **ship's real sources** (the eight
  parts, `ShipPart.h`, `IgnitorConfig.h`, `InjectorConfig.h`, and
  `Propeller.cxx`) — NOT a generic `component.cxx` — plus an **empty
  `CMakeLists.txt` carrying a `# TODO` note** (the student's starting point: they
  fill it in, they don't create it from scratch). This is the dynamic content, so
  it is regenerated on every restart: `rm -f` the files first (only on a path
  verified non-empty and intended — see the world README's init.sh `rm`-safety
  rule), then write them. Not the "seed only if absent" `static.sh` guard.
- `check.sh`: `cmake -S . -B build && cmake --build build`; assert the product of
  the build — the executable artifact (e.g. `build/SpecSheet`) — exists. The
  grade is the artifact's existence: the student only edits `CMakeLists.txt`, so a
  present artifact is sufficient. Nothing about what the binary prints is checked.
- `test.sh`: self-verify against stub vs reference solution.
- `clean.sh`: `rm -rf build` and restore the seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- The ship's actual content — what each part's `str()` prints and how
  `Propeller.cxx` assembles them — so the sources are finalized. The *grade* does
  not depend on it (existence is the criterion), but the binary has to print
  something coherent.
- **Resolved:** the student edits only `CMakeLists.txt`, never the seeded sources.
  Seed an empty `CMakeLists.txt` with a `# TODO` note (student fills it in). The
  grade is the product of the build existing; nothing about the printed output is
  graded.

## Lesson already baked in
The stale-World-seed bug (see the world README's "Known lessons") taught this arc
to seed each mission into its own isolated region and to have `test.sh` write its
own correct seed before grading. Every mission now seeds the ship's real sources
into its own region, so the contamination path is closed.
