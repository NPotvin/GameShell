# The Fabrication Rig — region plan

**Theme:** the bridge. This single mission is the pivot of the whole world.

Hand-written Makefiles work until they don't. The Workshop taught the full mental
model of `make` — targets, dependencies, incremental builds, phony targets,
pattern rules — so the student has the vocabulary. **The Fabrication Rig** is the
moment the head fabricator admits the by-hand approach doesn't scale for a real
ship, and brings in a build-system *generator*: CMake.

## Mission

- `00_the_fabrication_rig` — **Why CMake, and configure a build.** The student
  sees a hand-written Makefile that has grown unwieldy, then configures and
  generates an out-of-source build with CMake instead. The takeaway is
  *motivation* plus the mechanics of `cmake -S . -B build && cmake --build build`.

## Outcome
The student can explain *why* CMake exists (portability + generation from a
single source of truth) and can configure + generate + build a project. This
makes the Fabrication Bay missions that follow feel like upgrades, not a new
language.

## Grading contract
Same convention: `init.sh` (world seed — the hand-written `Makefile` + source,
regenerated each restart) · `static.sh` (the mission directory only) ·
`check.sh` (grader) · `test.sh` (self-verifying). 3 tests. See the world
`README.md`.
