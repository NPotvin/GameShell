# The Fabrication Bay — region plan

**Theme:** the automated build line. Now the yard runs on CMake. This region
teaches CMake top to bottom, **always through the ship** — the same starship the
Workshop and the Rig forged, described here with real CMake build systems.

**Reuse principle.** The Fabrication Bay does not reforge the ship. It reuses the
Workshop/Rig ship **verbatim** as its starting point — the same components
(`ShipPart.h`, the eight parts, `IgnitorConfig.h`, `InjectorConfig.h`,
`Propeller.cxx`) and the single `main()` in `Propeller.cxx` — the base-rocket's
assembly driver. Missions 01 and 02 change only the *build description* over this
reused base-rocket ship, exactly as the Rig did over `make`. Missions 03–07 then
assemble, weld, and launch it: 03 decomposes the ship into subsystems and adds two
new parts — a parachute for the landing subsystem and a medbay for the crew
subsystem — and promotes the assembly driver from `Propeller.cxx` to `Ship.cxx`; 04
welds propulsion into a library; 05 welds every subsystem into a namespaced library
and standardises the interfaces between them; and 06–07 package, test, and launch it.

**Skill arc (in order):**

1. `01_first_blueprint` — a minimal `CMakeLists.txt`: `project()` +
   `add_executable()` — build the ship.
2. `02_the_production_standard` — standardize: C++ standard, warnings, output
   conventions — make the blueprint production-grade.
3. `03_the_subsystem_workshop` — decompose the ship into sub-projects with
   `add_subdirectory()`.
4. `04_welding_the_subsystem` — turn one subsystem (propulsion) into a library and
   link it via `add_library()` + `target_link_libraries()`.
5. `05_welding_the_ship` — make **every** subsystem a namespaced library and
   standardise linking (`subsystem::subsystem`) and interface propagation
   (`target_include_directories(PUBLIC …)`).
6. `06_the_launch_pad` — packaging / install to get the ship launch-ready.

**Outcome:** by the end, the student has a real multi-directory CMake project that
builds, links every subsystem as a namespaced library, standardises the interfaces
between them, installs, and tests the ship — exactly what the final capstone
(`final/00_launch_the_starship`) assembles.

**Design notes at the end of the arc (build last):**

- `07_the_shake_test` — `enable_testing()` / `add_test()` / `set_tests_properties()` / `ctest`. Belongs to
  the Fabrication Bay arc; it is the last teaching step before the capstone. **Coded & self-verified** (see Status).
- `final/00_launch_the_starship` — capstone: assemble the ship, wire in the
  subsystems (namespaced libraries), the tests, and "launch" it.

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
| `03_the_subsystem_workshop` | `add_subdirectory()` sub-projects | **Coded & self-verified — `test.sh` self-verifies both directions; the reference forges `build/bin/SpecSheet` with all ten parts across the four sub-projects.** |
| `04_welding_the_subsystem` | `add_library()` + `target_link_libraries()` (propulsion) | **Coded & self-verified — `test.sh` self-verifies both directions; the reference forges `build/bin/SpecSheet` with propulsion a static library welded in by namespaced target.** |
| `05_welding_the_ship` | Namespaced libraries + interface propagation | **Coded & self-verified — `test.sh` self-verifies both directions; the reference welds every subsystem into SpecSheet by qualified name.** |
| `06_the_launch_pad` | Packaging / install (plain `install(TARGETS)`) | **Coded & self-verified — `test.sh` self-verifies both directions; the reference installs the ship and its libraries and honors `CMAKE_INSTALL_PREFIX`.** |
| `07_the_shake_test` | `enable_testing()` / `add_test()` / `set_tests_properties()` / `ctest` | **Coded & self-verified — `test.sh` self-verifies all five directions (seed fails; reference passes; forgetting `enable_testing()`, forgetting `add_test()`, and a registered test that fails all fail the grade); the reference registers a shake test that runs the ship under ctest and it passes.** |
