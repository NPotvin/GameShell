# Mission — Launch The Starship

**Region:** Final  ·  **Skill:** assemble the full ship end-to-end  ·  **Status:** capstone design note (build last)

## Status
Capstone design note. Not implemented, not in the top-level index. Build after
`cmake/06_the_launch_pad` and `cmake/07_the_shake_test`.

## Objective
A single mission that forces the student to assemble **everything** they learned
into one working starship: the multi-directory CMake project (missions 03–05,
decomposing the ship and welding every subsystem into a namespaced library), the
standard/build hygiene (mission 02), the packaging (mission 06), and the tests
(mission 07) — then "launch" the
ship. The ship is the same one the Workshop and Rig forged and the Bay described
and extended; the capstone ties the whole CMake project together and clears it for
launch.

## Story beat
All subsystems are fabricated, welded, guided, packaged, and tested on the
individual workstations. Now they come to the launch pad. The student wires the
whole ship together, runs the full test suite, and clears for launch. If any
piece is missing or mis-linked, the launch fails — no partial credit.

## Learning outcomes
- Reading and orchestrating a **multi-target, multi-directory** CMake project.
- End-to-end: configure → build → test (`ctest`) → install → run.
- Diagnosing a whole build that fails because one dependency is wrong.
- The satisfaction of shipping something that works.

## Deliverable
A complete starship build: subsystems linked as namespaced libraries, installed,
tested, and runnable.

## Validation (check.sh / test.sh) — proposed
- **Test 1:** any required subsystem/module/standard missing → build or test
  fails → grader fails.
- **Test 2:** full project configures, builds, and all registered tests pass via
  `ctest` → grader passes.
- **Test 3:** install places the finished starship; running it yields correct
  output → grader passes.
- `test.sh`: self-verify.

## Implementation plan (proposed)
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed a partially-assembled ship project that
  is **missing** the wiring the student must add (e.g. a subsystem built but not
  linked, a test that isn't registered, no install rule). `rm -f` before writing.
- `check.sh`: configure → build → `ctest` → install → run; assert the whole chain.
- `test.sh`: self-verify.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- How much is pre-seeded vs. student-built (the capstone should be genuinely
  integrative, not a checklist).
- Whether the capstone reuses the exact subsystems/modules from missions 02–07 or
  stands alone.
