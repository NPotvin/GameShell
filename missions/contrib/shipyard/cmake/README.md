# The Fabrication Bay — region plan

**Theme:** the automated build line. Now the yard runs on CMake. This region
teaches CMake top to bottom, always through the ship, each mission
adding one layer of real build-system engineering.

**Skill arc (in order):**

1. `01_first_blueprint` — a minimal `CMakeLists.txt`: `project()` +
   `add_executable()`.
2. `02_the_production_standard` — standardize: C++ standard, warnings, output
   conventions — make the blueprint production-grade.
3. `03_the_subsystem_workshop` — decompose into sub-projects with
   `add_subdirectory()`.
4. `04_welding_the_subsystem` — link the subsystem into the main target via
   `target_link_libraries()`.
5. `05_the_external_guidance_module` — pull in an external dependency with
   `find_package()` (Eigen) and version-check it.
6. `06_the_launch_pad` — packaging / install / advanced configuration to get the
   build launch-ready.

**Outcome:** by the end, the student writes a real multi-directory CMake project
that builds, links, consumes external libraries, and installs. That is exactly
what the final capstone (`final/00_launch_the_starship`) assembles.

**Design notes at the end of the arc (build last):**

- `07_the_shake_test` — `enable_testing()` / `add_test()` / `ctest`.
- `final/00_launch_the_starship` — capstone: assemble subsystems + external
  modules + tests and "launch".

**Grading contract:** each mission ships `init.sh` (the dynamic content —
sources + `CMakeLists.txt`, regenerated on every restart), `static.sh` (the
mission's directory plus any fixed boilerplate, idempotent), `check.sh` (grader)
and `test.sh` (self-verifying). The dynamic content is the student's starting
state, so it always lives in `init.sh`, never `static.sh`. See the world
`README.md`.
