# Mission 00 — The Fabrication Rig

**Region:** The Rig (transition)  ·  **Skill:** why CMake, and configure a build  ·  **Tests:** 3

## Objective
The single pivot mission of the world. The student takes an unwieldy
by-hand `Makefile` (the endpoint of the Workshop) and rewrites the build with
CMake — configuring, generating, and building an **out-of-source** build. The
goal is *motivation* plus the mechanics, so the Fabrication Bay that follows
feels like an upgrade rather than a new language.

## Story beat
The head fabricator has a Makefile with forty rules and no idea which one builds
the guidance board. They've mastered `make` — and they know it isn't scaling.
The yard brings in the **Fabrication Rig**: a build-system generator. One
blueprint, generated build files, any toolchain.

## Learning outcomes
- *Why* CMake exists: one source-of-truth build description, generated for any
  platform/toolchain; no more hand-maintained rule files.
- The out-of-source workflow: `cmake -S . -B build`, `cmake --build build`.
- The difference between a *written* Makefile and a *generated* build tree.
- Reading a generated build is less scary than maintaining 40 hand rules.

## Deliverable
- A `CMakeLists.txt` equivalent for the build that configures and
  generates cleanly, replacing the hand-written Makefile.

## Validation (check.sh / test.sh)
- **Test 1:** no CMake input (only the old Makefile) → the student must create a
  `CMakeLists.txt`; grader fails until one exists and configures.
- **Test 2:** a `CMakeLists.txt` present → `cmake -S . -B build` configures and
  `cmake --build build` produces the artifact → grader passes.
- **Test 3:** the generated build actually runs the artifact (correct output) →
  grader passes.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed the old, bloated hand-written `Makefile`
  + the source, and leave **no** `CMakeLists.txt` (student creates it). `rm -f`
  the seed files before writing.
- `check.sh`: `cmake -S . -B build && cmake --build build`; assert the executable
  exists and runs.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore the seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- How "bloated" the starter Makefile should be (enough to motivate, not so much
  it's tedious to read).
- Whether to also have the student *explain* (in a comment or note) why CMake is
  better, or keep it purely mechanical.
