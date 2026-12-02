# Mission 06 — The Launch Pad

**Region:** Fabrication Bay  ·  **Skill:** packaging / install / advanced config  ·  **Tests:** 4

## Objective
The ship is built. Now it has to ship. The student adds the finishing touches:
**install** rules, output directories, and the kind of project configuration
that turns "it builds on my machine" into "it installs and runs anywhere."

## Story beat
The ship is assembled, guided, and powered. Before it clears the launch pad it has
to be packaged properly — installed to a real prefix, laid out so its
dependencies follow, and ready to hand off. This is the last fabrication step
before the capstone.

## Learning outcomes
- `install(TARGETS ... RUNTIME DIRECTORY ...)` and install of headers/config.
- `install(DIRECTORY ...)` for config files.
- `CMAKE_INSTALL_PREFIX` and relocatable layout thinking.
- Optional: `configure_file()` / `generate_export_header()`-style packaging.

## Deliverable
- A `CMakeLists.txt` with working `install()` rules and a sane output layout for
  the ship's build.

## Validation (check.sh / test.sh)
- **Test 1:** no `install()` rules → `cmake --install` (or `make install`)
  installs nothing → grader fails.
- **Test 2:** `install(TARGETS ...)` works → running install places the binary
  at the expected path → grader passes.
- **Test 3:** a config/header is installed alongside the binary → grader passes.
- **Test 4:** install honors a non-default `CMAKE_INSTALL_PREFIX` → grader passes.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed the full ship project (main + linked
  subsystem from missions 03–04 + the external Eigen guidance module from 05)
  with a `CMakeLists.txt` that lacks `install()`. `rm -f` before writing.
- `check.sh`: configure, build, `cmake --install --prefix <tmp>`, assert artifacts
  landed at the expected paths.
- `test.sh`: self-verify.
- `clean.sh`: `rm -rf build` + restore seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `CMakeLists.txt`, configures and builds it, and grades
  via `gsh check`. Not part of the student play path; not shipped in the
  distribution archives.

## Open questions for Nick
- Depth: plain `install(TARGETS)` only, or also config-file generation / header
  install (which raises the test count/complexity).
- Whether to tie this to a real install prefix or just assert install succeeds.

> Design intent — confirm with Nick. This mission's precise scope is my
> reconstruction of "get it launch-ready"; the exact install targets should be
> decided before coding.
