# Mission 04 — Welding the Subsystem

**Region:** Fabrication Bay  ·  **Skill:** `target_link_libraries()`  ·  **Tests:** 4

## Objective
A subsystem only helps if the main target actually uses it. The student **welds**
the subsystem library into the executable with
`target_link_libraries()`, and learns that linking carries the compile/link
interfaces with it.

## Story beat
The guidance workshop fired off its first board. Now someone has to **weld** it
into the ship's chassis and make sure the wires connect. Welding = linking.

## Learning outcomes
- `target_link_libraries(<exe> <lib>)` connects a library to an executable.
- Interface propagation: `include_directories()` / `target_include_directories`
  flow through a linked library.
- Library vs executable; static vs shared (brief).
- Order and target-based linking (prefer targets over raw paths).

## Deliverable
- The main `CMakeLists.txt` links the subsystem library produced in mission 03
  into the executable.

## Validation (check.sh / test.sh)
- **Test 1:** library built but not linked → the executable doesn't use the subsystem /
  link error → grader fails.
- **Test 2:** `target_link_libraries()` present → the executable links and runs using the
  subsystem → grader passes.
- **Test 3:** deleting the link breaks the build (proves the dependency is real)
  → grader fails.
- **Test 4:** interface headers propagate (subsystem include dirs work from the
  executable without re-declaring them) → grader passes.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed the main target + the subsystem library
  from mission 03, but a `CMakeLists.txt` that **omits** the
  `target_link_libraries` call. `rm -f` before writing.
- `check.sh`: build; assert the executable links and behaves per the subsystem.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- Confirm reuse of the mission-03 subsystem as the linked library (continuity).
- Whether to exercise header propagation explicitly (needs the subsystem to
  expose a public header).
