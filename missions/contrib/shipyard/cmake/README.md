# The Fabrication Bay — region plan

**Theme:** the automated build line. Now the yard runs on CMake. This region
teaches CMake top to bottom, **always through the ship** — the same starship the
Workshop and the Rig forged, described here with real CMake build systems.

**Reuse principle.** The Fabrication Bay does not reforge the ship. It reuses the
Workshop/Rig ship **verbatim** — the same components (`ShipPart.h`, the eight
parts, `IgnitorConfig.h`, `InjectorConfig.h`, `Propeller.cxx`) and the single
`main()` in `Propeller.cxx` — so each mission changes only the *build
description*, exactly as the Rig did over `make`. Missions 03–05 decompose and
extend the ship (subsystems, a linked library, an external guidance module);
06–07 package, test, and launch it.

**Skill arc (in order):**

1. `01_first_blueprint` — a minimal `CMakeLists.txt`: `project()` +
   `add_executable()` — build the ship.
2. `02_the_production_standard` — standardize: C++ standard, warnings, output
   conventions — make the blueprint production-grade.
3. `03_the_subsystem_workshop` — decompose the ship into sub-projects with
   `add_subdirectory()`.
4. `04_welding_the_subsystem` — make one subsystem a static library and link it
   into the ship via `target_link_libraries()`.
5. `05_the_external_guidance_module` — pull in the ship's external guidance
   dependency with `find_package()` (Eigen), version-check it, and link it.
6. `06_the_launch_pad` — packaging / install to get the ship launch-ready.

**Outcome:** by the end, the student has a real multi-directory CMake project
that builds, links, consumes an external library, installs, and tests the ship —
exactly what the final capstone (`final/00_launch_the_starship`) assembles.

**Design notes at the end of the arc (build last):**

- `07_the_shake_test` — `enable_testing()` / `add_test()` / `ctest`. Belongs to
  the Fabrication Bay arc; it is the last teaching step before the capstone.
- `final/00_launch_the_starship` — capstone: assemble the ship, wire in the
  subsystems, the external guidance module, and the tests, and "launch" it.

**Grading contract:** each mission ships `init.sh` (the dynamic content —
sources + `CMakeLists.txt`, regenerated on every restart), `static.sh` (the
mission's directory plus any fixed boilerplate, idempotent), `check.sh` (grader)
and `test.sh` (self-verifying). The dynamic content is the student's starting
state, so it always lives in `init.sh`, never `static.sh`. See the world
`README.md`.

## Status

|| Mission | Skill | State |
|---------|-------|-------|
| `01_first_blueprint` | Minimal `CMakeLists.txt` (`project()` + `add_executable()`) | **Coded & self-verified — `test.sh` self-verifies both directions; the reference forges `build/bin/SpecSheet`.** |
| `02_the_production_standard` | Standardize the build (C++ standard, warnings, output layout) | **Coded & self-verified — `test.sh` self-verifies both directions; the reference forges `build/bin/SpecSheet`.** |
| `03_the_subsystem_workshop` | `add_subdirectory()` sub-projects | **Design note — not yet coded.** |
| `04_welding_the_subsystem` | `target_link_libraries()` | **Design note — not yet coded.** |
| `05_the_external_guidance_module` | `find_package()` (Eigen) | **Design note — not yet coded.** |
| `06_the_launch_pad` | Packaging / install | **Design note — not yet coded.** |
| `07_the_shake_test` | `enable_testing()` / `add_test()` / `ctest` | **Design note — build last, not yet coded.** |
