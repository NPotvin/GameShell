# Mission 03 — The Subsystem Workshop

**Region:** Fabrication Bay  ·  **Skill:** `add_subdirectory()` sub-projects  ·  **Tests:** 4

## Objective
A single `CMakeLists.txt` per project is fine until the ship has distinct
systems. The student decomposes the ship into a **subdirectory sub-project** — a
self-contained target living in its own folder, built as part of the top build.

## Story beat
The ship is getting complex: a combustion subsystem, a propulsion subsystem, a
hull. Nobody wants one giant CMake file. So each system gets its own **workshop**
(directory) with its own blueprint, and the main bay pulls them in with
`add_subdirectory()`. The parts are the same ship components; they just now live
in their own folders.

## Learning outcomes
- `add_subdirectory(<dir>)` builds a nested CMake project as part of the parent.
- Subdirectory targets are visible to the parent (namespacing convention).
- Each sub-project owns its sources and its own target.
- Directory-local vs global scope (`set(... CACHE)` / `target_*`).

## Deliverable
- The ship split into a main project + subsystem subdirectories, wired with
  `add_subdirectory()`.

## Validation (check.sh / test.sh)
- **Test 1:** no subdirectory / everything in one file → grader fails (a system
  must live in its own directory and be included via `add_subdirectory`).
- **Test 2:** `add_subdirectory()` present, subsystem builds as its own target,
  main project builds → grader passes.
- **Test 3:** the subsystem target is a real, buildable target (e.g. library) →
  grader passes.
- **Test 4:** removing the subdirectory breaks the top build → grader fails
  (proves the dependency is real, not coincidental).
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed the ship's components split into
  subsystem subdirectories (e.g. `combustion/`, `propulsion/`, `structure/`),
  each with its own sources and a tiny `CMakeLists.txt`, plus a top
  `CMakeLists.txt` that does **not** yet call `add_subdirectory` (student adds
  it). `rm -f` before writing.
- `check.sh`: configure + build; assert both targets exist and the ship runs.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- How to group the components into subsystems (combustion / propulsion / hull),
  and that each becomes a **static library** (so mission 04 has something to
  `target_link_libraries`).
- Namespacing convention for the sub-targets (e.g. `combustion::combustion`).
