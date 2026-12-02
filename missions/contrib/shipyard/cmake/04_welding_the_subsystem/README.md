# Mission 04 — Welding the Subsystem

**Region:** Fabrication Bay  ·  **Skill:** `add_library()` + `target_link_libraries()` (the propulsion example)  ·  **Tests:** 4

## Objective
Mission 03 decomposed the ship into sub-projects — but a sub-directory that merely
*contributes its sources* to the root build is not a module. It is a folder with
files in it, and the root compiles those files straight into the ship. In this
mission the student turns **one** subsystem — **propulsion** — into a real
**static library** with `add_library()`, and **welds** it into the ship's executable
with
`target_link_libraries()`.

This mission teaches the *mechanic* on a single subsystem, on purpose. Full
**namespacing** (`propulsion::propulsion`, …) and **interface propagation**
(`target_include_directories(PUBLIC …)`) are deliberately **deferred to mission 05**,
where every subsystem becomes a library and the whole point is a clean, standardised
multi-library build. Keeping 04 to one library keeps the learning load small.

## Story beat
One workshop fired off its first board. Now someone has to **weld** it into the
ship's chassis and make sure the wires connect. A sub-directory that just drops its
sources into the root build is a loose wire — it works until it doesn't. Welding
means turning this one workshop into a proper part (a library) with a labelled
terminal (`propulsion::propulsion`), then bolting it into the ship so the connection
is explicit and safe.

## Learning outcomes
- `add_library(<name> STATIC srcs …)` turns a sub-directory into a static library.
- `target_link_libraries(<exe> <lib>)` welds a library into an executable.
- A **namespaced target name** (`propulsion::propulsion`) — the student gives the
  library a stable, qualified name and links by that name. *Why* namespacing exists
  (uniqueness across the whole tree, avoiding collisions) is mission 05's lesson.
- Target-based linking over raw object/file paths.
- (Interface propagation — a header flowing through the link — is mission 05's
  lesson and is **not** graded here.)

## Deliverable
**propulsion** is a **static library**, and the main `CMakeLists.txt` links it into
the ship with `target_link_libraries()`. The other subsystems still contribute their
sources directly to the root build — they are libraries in mission 05.

## Validation (check.sh / test.sh)
Behavioural — `check.sh` never reads the blueprints; it builds and inspects the
result.

- **Test 1:** propulsion contributes its sources but is **not** a library (or is a
  library that is **not** linked) → no propulsion static-library artifact /
  unresolved propulsion symbol → grader fails.
- **Test 2:** propulsion is `add_library(... STATIC …)` and the main project links
  it by namespaced target via `target_link_libraries()` → the ship links and runs,
  exercising propulsion → grader passes.
- **Test 3:** deleting the `target_link_libraries(propulsion::propulsion)` call
  breaks the build (a missing propulsion symbol) → grader fails (proves the
  dependency is real, not coincidental).
- **Test 4:** propulsion is a real, separable library artifact (e.g. a built static
  library), not just sources compiled inline into the executable → grader passes.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed the **decomposed tree from mission 03**
  (propulsion with its `combustion/`, `propellant/`, `thrust/` sub-subsystems
  contributing sources, the other subsystems contributing sources, a top
  `CMakeLists.txt` that compiles `SpecSheet` from the aggregated sources) but with
  propulsion still just *contributing sources* — no `add_library()`, no
  `target_link_libraries()`. The student turns propulsion into a library and welds
  it in; propulsion's sources stop feeding the root's `add_executable` and now live
  in the library. The `build/bin/` output standard from mission 02 is carried in as
  project boilerplate. `rm -f` before writing.
- `check.sh`: configure + build; assert a propulsion library is produced and linked
  by namespaced target, that deleting the link breaks the build, and that the ship
  runs. Then run `build/bin/SpecSheet` and confirm it assembles the ship.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore seed.
- `auto.sh`: development aid — auto-completes the mission by writing the worked
  reference blueprints, configures and builds it, and grades via `gsh check`. Not
  part of the student play path; not shipped in the distribution archives.

## Scoping decisions
- **Propulsion is one static library.** It stops feeding the root's `SHIP_SOURCES`
  list and becomes a library from its own sources. Its `combustion/`, `propellant/`,
  `thrust/` sub-subsystems remain source folders inside it — not their own libraries
  (that would be more library wiring, intentionally out of scope).
- **STATIC only, PUBLIC deferred.** Propulsion is `STATIC`. `target_include_directories`
  is not touched here — interface propagation is mission 05's lesson.
- **Out of scope.** SHARED libraries, visibility keywords, and anything beyond a single
  welded subsystem are left to students who want to go further; they read the CMake
  docs for that.

## Lesson already baked in
Namespacing and interface propagation are **not** this mission's lesson — that is
mission 05's job. Teaching the mechanic on one subsystem first, with a large part of
the surface intentionally left out, is the whole point.
