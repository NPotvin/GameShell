# Mission 05 — Welding the Ship

**Region:** Fabrication Bay  ·  **Skill:** namespaced libraries + `target_link_libraries()` + interface propagation  ·  **Tests:** 5

## Objective
Mission 04 welded **one** subsystem — propulsion — into the ship. Mission 05 welds the
**whole ship**: every subsystem (propulsion, airframe, landing, crew) becomes a
**namespaced library**, and the root links all of them. Two lessons carry this
mission, and they are why it exists as its own step rather than folding into 04:

- **Namespacing** (`propulsion::propulsion`, `airframe::airframe`, `landing::landing`,
  `crew::crew`): target names are unique across the whole tree, so linking never
  collides and a parent links a subsystem *by name*, not by file path.
- **Interface propagation** (`target_include_directories(<lib> PUBLIC …)`): a
  subsystem's public header flows through the link to the ship automatically — the
  ship consumes every subsystem's headers without re-declaring any include path.

## Story beat
One subsystem is welded. Now the whole chassis needs **every** subsystem bolted on —
and bolted on the same way, every time. If each workshop labels its connector
differently, the assembly line breaks; if a subsystem's interface isn't passed along,
the ship can't see the headers it needs. This mission standardises the welds: every
subsystem is a namespaced library (`subsystem::subsystem`), and every interface is
declared `PUBLIC` so it propagates down the chain to the ship.

## Learning outcomes
- Generalise `add_library()` to **every** subsystem, not just propulsion.
- **Namespacing** (`subsystem::subsystem`): why target names must be unique across the
  whole tree, how a namespace prefix prevents collisions, and how a parent links a
  subsystem by its qualified name rather than a path.
- **Interface propagation:** `target_include_directories(<lib> PUBLIC …)` flows
  through the link — the ship consumes a subsystem's public headers without
  re-declaring the include path. `PUBLIC` is the rule for every subsystem's public
  headers.
- `target_link_libraries(<exe> <namespaced-lib>)` with **transitive** interface
  propagation — linking a subsystem also brings in the include paths its headers
  need.
- What breaks when namespacing is dropped (two libraries sharing a bare target name,
  or a link using a path instead of the qualified name), or when a header the ship
  needs cannot be found because a library's interface did not propagate.

## Deliverable
Every subsystem is a **namespaced static library**; the main `CMakeLists.txt` links all
of them into the ship by namespaced target, and every subsystem's public headers
(`PUBLIC`) propagate to the ship through the link.

## Validation (check.sh / test.sh)
Behavioural — `check.sh` never reads the blueprints; it builds and inspects the
result.

- **Test 1:** any subsystem still only *contributes sources* to the root (not a
  library) → its symbols are missing from the welded ship → grader fails.
- **Test 2:** every subsystem is `add_library(... STATIC …)` and the root links all
  of them by namespaced target → the ship links and runs, exercising every subsystem
  → grader passes.
- **Test 3:** namespacing matters — linking a subsystem by a bare name or a file path
  instead of the qualified `subsystem::subsystem` name fails to configure/build →
  grader fails; qualified names pass.
- **Test 4:** interface propagation — a header from a **non-propulsion** subsystem is
  consumed by the ship's executable without re-declaring that subsystem's include
  directory; it propagated through the `PUBLIC` link → grader passes.
- **Test 5:** deleting any `target_link_libraries` call breaks the build (a missing
  symbol) → grader fails (proves each dependency is real).
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed the **decomposed tree from mission 03** with
  propulsion already a library (mission 04's weld) and the remaining subsystems
  (airframe, landing, crew) still just contributing sources, plus a top
  `CMakeLists.txt` that compiles `SpecSheet` from the aggregated sources and links
  propulsion. The student turns the remaining subsystems into namespaced libraries
  and links them all, adding the `PUBLIC` include declarations. The `build/bin/`
  output standard from mission 02 is carried in as project boilerplate. `rm -f`
  before writing.
- `check.sh`: configure + build; assert every subsystem is a namespaced library, all
  are linked by namespaced target, interface propagation works from a non-propulsion
  subsystem, deleting a link breaks the build, and the ship runs. Then run
  `build/bin/SpecSheet` and confirm it assembles the whole ship.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore seed.
- `auto.sh`: development aid — auto-completes the mission by writing the worked
  reference blueprints, configures and builds it, and grades via `gsh check`. Not
  part of the student play path; not shipped in the distribution archives.

## Scoping decisions
- **Propulsion is one static library.** Its `combustion/`, `propellant/`, `thrust/`
  sub-subsystems stay as source folders inside it (mission 03's decomposition) — not
  their own libraries. The four libraries are `propulsion::propulsion`,
  `airframe::airframe`, `landing::landing`, `crew::crew`.
- **STATIC + PUBLIC only.** Every subsystem is `STATIC`; every subsystem's public
  headers are `PUBLIC`. No `INTERFACE`/`PRIVATE` visibility is taught.
- **Out of scope.** Anything beyond namespaced static libraries with `PUBLIC`
  interfaces — SHARED libs, visibility keywords, deeper namespacing — is left to
  students who want to go further; they read the CMake docs for that.

## Lesson already baked in
Namespacing and interface propagation are the *entire* point of this mission. It
exists because teaching them alongside the first `add_library` (mission 04) would
overload the student — 04 learns the mechanic on one subsystem, 05 generalises it to
the whole ship with a standardised interface contract.
