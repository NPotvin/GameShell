# Mission 03 — The Subsystem Workshop

**Region:** Fabrication Bay  ·  **Skill:** `add_subdirectory()` sub-projects  ·  **Tests:** 5

## Objective
A single `CMakeLists.txt` per project is fine until the ship has distinct systems.
The student decomposes the ship into **subdirectory sub-projects** — each system its
own folder, its own `CMakeLists.txt`, its own slice of the build, pulled into the top
build with `add_subdirectory()`. The student learns:

- **nested sub-projects** — a subsystem that itself contains sub-subsystems
  (`propulsion/` → `combustion/`, `propellant/`, `thrust/`);
- that a subdirectory's `CMakeLists.txt` is processed *as part of the parent build*,
  so it can contribute its parts (and its own nested sub-directories) without the
  root ever listing them;
- directory-local vs. global scope (`set(... CACHE)` leaks across sub-projects — a
  problem mission 04 solves properly with real targets).

No libraries, no linking — that is mission 04's lesson. Here the top build compiles
the ship from the parts every subdirectory contributes.

## Story beat
The ship just got bigger. A patron gifts the student two pre-built subsystems —
**`landing/`** and **`crew/`** — already packaged as drop-in directories with their
own blueprints (`CMakeLists.txt`), and with two brand-new parts the student never had:
a **parachute** (landing) and a **medbay** (crew). Everything the student did before
lived in one flat bench; now the yard needs it organised into systems, each its own
workshop with its own blueprint.

The student's job, in order:

1. **Finish the two bought subsystems.** Wire each into the build: complete the
   vendor skeleton so `landing/` contributes `LandingLegs` + `parachute` and
   `crew/` contributes `Cockpit` + `medbay`, and pull both into the top build with
   `add_subdirectory()`.
2. **Organise the rest the same way.** Create **`airframe/`** (`NoseCone` + `Fins`)
   and **`propulsion/`** from scratch, using the bought subsystems as templates.
   `propulsion/` is the interesting one — it nests its own sub-subsystems.
3. **Wire the whole ship.** Point the top `CMakeLists.txt` at every subsystem so
   `SpecSheet` compiles all ten parts.

The parts are the same ship components (plus `parachute` and `medbay`); they just now
live in their own folders. Each subdirectory contributes its parts to a shared list
(the root compiles `SpecSheet` from it), so `add_subdirectory()` walks the tree and
collects every part — the student never lists a part twice.

## The ship, decomposed

```
$GSH_HOME/
├── CMakeLists.txt              # top: project(SpecSheet); add_subdirectory(×4); add_executable(SpecSheet Ship.cxx ${SHIP_SOURCES})
├── Ship.cxx                    # main() — the ship's assembly driver
├── ShipPart.h                  # shared interface — every part implements str()
├── propulsion/                 # student creates (template: landing/ + crew/)
│   ├── CMakeLists.txt          #     add_subdirectory(combustion); add_subdirectory(propellant); add_subdirectory(thrust)
│   ├── combustion/             # contributes: CombustionChamber + Burner (+ IgnitorConfig.h)
│   ├── propellant/             # contributes: FuelTank (+ InjectorConfig.h)
│   └── thrust/                 # contributes: Booster
├── airframe/                   # student creates (template: landing/)
│   └── CMakeLists.txt          # contributes: NoseCone + Fins
├── landing/                    # BOUGHT — seeded by init.sh (vendor skeleton; student completes the contribution)
│   └── CMakeLists.txt          # student adds: LandingLegs + parachute
└── crew/                       # BOUGHT — seeded by init.sh (vendor skeleton; student completes the contribution)
    └── CMakeLists.txt          # student adds: Cockpit + medbay
```

**Subsystem map (the ten parts):**

| Subsystem  | Directory                  | Parts                            |
|------------|----------------------------|----------------------------------|
| combustion | `propulsion/combustion/`   | CombustionChamber, Burner        |
| propellant | `propulsion/propellant/`   | FuelTank                         |
| thrust     | `propulsion/thrust/`       | Booster                          |
| airframe   | `airframe/`                | NoseCone, Fins                   |
| landing    | `landing/`                 | LandingLegs, parachute           |
| crew       | `crew/`                    | Cockpit, medbay                  |

Combustion lives *inside* propulsion (the combustion chamber is the heart of the
engine), which is why `propulsion/` is the one subsystem with its own nested
blueprint — it is the "more interesting" branch of the tree. `propellant/` is the
fuel storage + injection (`InjectorConfig`), `thrust/` is the booster.

## Mechanics (the bits that trip people up)

- **The shared interface is at the root.** `ShipPart.h` lives at `$GSH_HOME/` and
  every part — in any subdirectory — `#include`s it. A subdirectory's parts do not
  automatically see the source root, so the top `CMakeLists.txt` must put it on the
  include path:
  ```cmake
  include_directories(${CMAKE_CURRENT_SOURCE_DIR})
  ```
- **`SHIP_SOURCES` accumulates locally, propagates once.** In each `CMakeLists.txt`
  list the parts, then push the whole list up one level with `PARENT_SCOPE`:
  ```cmake
  set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/CombustionChamber.cxx")
  set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Burner.cxx")
  set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
  ```
  `PARENT_SCOPE` *replaces* the parent's variable with what the child sees; it does
  not append to it. Two `set(... PARENT_SCOPE)` calls in the same file therefore do
  not add up — the second overwrites the first. To contribute several parts, gather
  them locally and propagate the whole list once (as above), or make one call with
  every part. This is the directory-local vs. global-scope lesson in miniature.
- **Nesting re-propagates.** `propulsion/` lists no parts itself; its three
  sub-subsystems each propagate into `propulsion/`, and `propulsion/` re-propagates
  its gathered list into the root. The root never names a sub-subsystem directly.
- **`Ship.cxx` is not edited, and it includes every part by its *bare* header name**
  (`CombustionChamber.h`, `NoseCone.h`, …) -- never a path. Because the parts are
  filed into subdirectories, the build must locate each one by putting its directory
  on the include path (the source root for `ShipPart.h`, plus every subsystem
  directory, including propulsion's `combustion/`, `propellant/` and `thrust/`). This
  bare-name style is deliberate: a *relative-path* include resolves against the source
  file's own directory and would let the entry program find its headers even after a
  subsystem's `target_include_directories(PUBLIC …)` is removed -- which is exactly
  what mission 05's grade checks for. Keep the bare includes; locating the parts is
  the build's job.

Namespacing (`propulsion::propulsion`, …) is **not** a mission 03 skill — there are
no targets yet. It belongs to mission 05, where every subsystem becomes a namespaced
library and the parent links them.

## Learning outcomes
- `add_subdirectory(<dir>)` processes a subdirectory's `CMakeLists.txt` as part of
  the parent build, and a subdirectory may itself `add_subdirectory()` its children.
- Each sub-directory is an independent sub-project that owns its sources; the root
  never lists them individually.
- Directory-local vs. global scope (`set(... CACHE)` leaks across sub-projects — the
  reason mission 04 introduces real targets).
- Buying a subsystem (it ships with a blueprint) vs building one from scratch — both
  are wired into the top build the same way.

## Deliverable
The ship split into a main project + four subsystem subdirectories (one of them
nested three deep), wired with `add_subdirectory()` — no libraries, no linking.

## Validation (check.sh / test.sh)
Behavioural — `check.sh` never reads the blueprints; it configures, builds, and
inspects what the tree produces.

- **Test 1:** nothing decomposed — everything still in one `CMakeLists.txt` →
  **fail**. At least one system must live in its own directory and be pulled in via
  `add_subdirectory`.
- **Test 2:** `landing/` and `crew/` exist as real sub-directory sub-projects that
  contribute their parts to the build → **pass**. A bought subsystem left un-extended
  (its parts not wired in) fails.
- **Test 3:** `airframe/` and `propulsion/` exist as sub-projects, and `propulsion/`
  is genuinely nested — its sub-subsystems contribute as part of the top build →
  **pass**.
- **Test 4:** removing any sub-directory drops its parts from the ship → **fail**
  (proves the parts really live in the sub-project, not on the root bench).
- **Test 5:** the produced artifact is `build/bin/SpecSheet`, it compiles all ten
  parts, and it runs — assembling the whole ship, including the new `parachute` and
  `medbay`.
- `test.sh` asserts both directions (seeded stub fails, reference passes).

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench. Seed:
  - the top `CMakeLists.txt` with `project(SpecSheet …)`, an
    `include_directories(${CMAKE_CURRENT_SOURCE_DIR})` line for the shared
    `ShipPart.h`, and an `add_executable(SpecSheet Ship.cxx …)` line that is
    **missing** the `add_subdirectory()` wiring and the contributed parts (student
    adds them);
  - `Ship.cxx` and `ShipPart.h` at the top;
  - the `build/bin/` output standard from mission 02 carried in as project
    boilerplate (so `SpecSheet` lands in `build/bin/`); the student's
    decomposition task does not touch it;
  - the two **bought** subsystems, `landing/` and `crew/`, each with a vendor
    skeleton `CMakeLists.txt` and its two parts (LandingLegs + parachute;
    Cockpit + medbay) already present, their contribution to `SHIP_SOURCES`
    incomplete (student finishes it);
  - the loose remaining parts at the top (`CombustionChamber` + `IgnitorConfig.h`,
    `Burner`, `FuelTank` + `InjectorConfig.h`, `Booster`, `NoseCone`, `Fins`) for
    the student to file into the subsystems they create;
  - `airframe/` and `propulsion/` **absent** — the student creates them.
  `rm -f` the regenerated files before writing (paths verified, non-empty).
- `check.sh`: configure + build; assert the tree is decomposed and nested as
  required, every subsystem contributes its parts, and `SpecSheet` compiles and runs
  with all ten.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore seed.
- `auto.sh`: development aid — auto-completes the mission by writing the worked
  reference blueprints, configures and builds it, and grades via `gsh check`. Not
  part of the student play path; not shipped in the distribution archives.

## Resolved for Nick
- **Scope — decomposition only.** Mission 03 wires sub-projects together with
  `add_subdirectory()` and compiles the ship from the parts they contribute. No
  libraries and no `target_link_libraries`: those are mission 04 (propulsion →
  library). Namespacing (`propulsion::propulsion`, …) is therefore a mission 05 skill
  and is not graded here.
- **Subsystem grouping — four.** `propulsion` (nested: `combustion`, `propellant`,
  `thrust`), `airframe`, `landing`, `crew`. "Hull" became `airframe` (NoseCone and
  Fins are control surfaces, not the pressure body). Combustion stays *inside*
  propulsion rather than as a top-level subsystem — the combustion chamber is the
  engine's heart, and pulling it out leaves propulsion as just "fuel tank + booster."
- **The bought subsystems.** `landing` and `crew` are seeded with their parts and a
  vendor-skeleton `CMakeLists.txt`; the student finishes those two, then uses them as
  templates to create `airframe` (flat, one-for-one with `landing`) and `propulsion`
  (nested). This is what gives the tree depth instead of a single flat layer.
- **New parts.** `parachute` joins `landing`, `medbay` joins `crew` — the two
  purchased additions. Ten parts total.
- **Naming.** `Ship.cxx` is the ship's assembly driver for this region (the ten-part
  vessel); `Propeller.cxx` reverts to the eight-part *base-rocket* driver used in
  missions 01 and 02. The produced *artifact* is `SpecSheet` everywhere —
  make/05, make/06 and the Fabrication Rig were renamed to match, and all three were
  re-graded through the real GameShell engine (seed fails, solution passes). The
  banner already reads `H.M.S. SPEC SHEET`.

## Lesson already baked in
The stale-World-seed bug (see the world README's "Known lessons") taught this arc to
seed each mission into its own region and to have `test.sh` write its own correct
seed before grading. The bought subsystems reinforce it: `landing/` and `crew/` are
seeded fresh on every restart (a vendor skeleton, never a stale solution), so the
self-contained grader stays self-contained.
