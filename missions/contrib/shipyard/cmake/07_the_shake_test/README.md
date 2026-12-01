# Mission 07 — The Shake Test  (DESIGN NOTE — not coded, not indexed)

**Region:** Fabrication Bay  ·  **Skill:** `enable_testing()` / `add_test()` / `ctest`

## Status
Design note only. Not implemented, not in the top-level index. Build after
mission 06 and before the capstone.

## Objective
A ship that passes build but never fails a test is a liability. The student
**enables testing** in CMake, **registers** tests with `add_test()`, and runs
them with `ctest`. This teaches the CMake/CTest integration that every real
project relies on.

## Story beat
Everything's welded and installed. Before launch, the yard runs the **shake
test**: a suite of automated checks that must pass or the ship stays on the pad.
CMake's built-in testing makes this first-class.

## Learning outcomes
- `enable_testing()` at the top level (or per directory).
- `add_test(NAME ... COMMAND ...)` registers a test.
- Passing arguments/args to tests; `CMAKE_TESTING_ROOT`.
- `ctest` / `ctest --output-on-failure` runs the suite and reports.
- (Stretch) `add_test` with expected pass/fail, `PASS_REGULAR_EXPRESSION`.

## Deliverable
- A `CMakeLists.txt` with `enable_testing()` + at least one `add_test()` that
  runs under `ctest`.

## Validation (check.sh / test.sh) — proposed
- **Test 1:** testing not enabled → `ctest` finds nothing / fails → grader fails.
- **Test 2:** at least one registered test passes under `ctest` → grader passes.
- **Test 3:** a deliberately failing test is caught by `ctest` (non-zero exit) →
  grader passes.
- `test.sh`: self-verify.

## Implementation plan (proposed)
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed the ship + a test program/script and a
  `CMakeLists.txt` without `enable_testing()`/`add_test()`. `rm -f` before writing.
- `check.sh`: `cmake -S . -B build` with `-DENABLE_TESTING=ON`, `ctest` in
  `build`; assert the suite runs and passes.
- `test.sh`: self-verify.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- Test language/implementation (a C++ test binary vs a shell script test).
- Depth of assertions.
