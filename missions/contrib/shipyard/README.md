# Shipyard — GameWorld rebuild plan

A GameShell educational world that teaches **build automation**, told as a
starship shipyard. Students start as apprentice fabricators hand-writing `make`
files in the **Workshop**, move through the **Fabrication Rig** that bridges hand
tools to a build generator, and end up in the **Fabrication Bay** writing real
CMake build systems — then testing them and, finally, assembling and launching a
complete starship.

This file is the **plan**. It is not the code. Each mission below is a planning
README describing what the student produces and how it will be graded. Once
Nick reviews and adapts it, we rebuild the actual mission files — `goal.txt`,
`init.sh`, `static.sh`, `check.sh`, `clean.sh`, `auto.sh`, `test.sh` — under
each mission directory.

---

## The framing

The shipyard is a starship manufacturing yard. The students have to build
**their own ship** piece by piece. Each piece is a small C++ component with a
`str()` method returning a string — the piece's representation in ASCII art. (e.g. `CombustionChamber.cxx`,
`CombustionChamber.h`, and `main.cxx` in the first mission)

Every mission is a station in the yard where the student learns the skill that
station needs; the grade is earned by producing a working artifact, not by
answering questions. The pieces the student build — the combustion chamber, the
subsystems, the modules — are all wired together by the capstone into one ship.

- **The Workshop** — hand tools. Writing `Makefile` rules by hand. The makefile
  is "consumed" by the **fabricator**, the world's basic build tool (this is
  `make`, in-world).
- **The Fabrication Rig** — the bridge: why hand-written Makefiles stop scaling
  and CMake is brought in.
- **The Fabrication Bay** — the automated line. Writing CMake build systems:
  projects, standards, sub-projects, linking, namespacing, interfaces, packaging.
- **Testing & Launch** (design notes) — registering tests with CTest, then a
  capstone that assembles everything and "launches" the starship.

---

## Regions and play order

Play top-to-bottom. Each region is a self-contained skill arc.

| # | Mission (directory)                              | Region     | Teaches                        | Tests in grader |
|---|--------------------------------------------------|------------|--------------------------------|-----------------|
| 1 | `make/01_the_work_order`                         | Workshop   | A single Makefile rule         | 2 |
| 2 | `make/02_the_many_work_orders`                   | Workshop   | Multiple rules + inter-target deps | 2 |
| 3 | `make/03_the_freshness_check`                    | Workshop   | Timestamps / incremental builds | 3 |
| 4 | `make/04_the_scrapping_rule`                     | Workshop   | `.PHONY` + `clean`             | 3 |
| 5 | `make/05_the_spec_sheet` (STRETCH)               | Workshop   | Variables + pattern rules      | 4 |
| 6 | `make/06_chain_reaction` (STRETCH)               | Workshop   | Automatic dependency tracking  | 5 |
| 7 | `transition/00_the_fabrication_rig`              | The Rig    | Why CMake; configure a build   | 3 |
| 8 | `cmake/01_first_blueprint`                       | Fabrication Bay | Minimal `CMakeLists.txt`   | 3 |
| 9 | `cmake/02_the_production_standard`               | Fabrication Bay | Compiler standards / conventions | 6 |
| 10| `cmake/03_the_subsystem_workshop`                | Fabrication Bay | `add_subdirectory()` sub-projects | 5 |
| 11| `cmake/04_welding_the_subsystem`                 | Fabrication Bay | Propulsion → library (`add_library` + `target_link_libraries`) | 4 |
| 12| `cmake/05_welding_the_ship`                        | Fabrication Bay | Namespaced libraries + interface propagation | 5 |
| 13| `cmake/06_the_launch_pad`                        | Fabrication Bay | Packaging / install / advanced config | 4 |
| 14| `cmake/07_the_shake_test`                        | Fabrication Bay | Testing (enable_testing / add_test / ctest) | 5 |

**Design notes (not yet coded, not indexed — build these last):**

- `cmake/07_the_shake_test` — `enable_testing()` / `add_test()` / `set_tests_properties()` / `ctest`. **Coded & self-verified** (see Status); build before the capstone.
- `final/00_launch_the_starship` — capstone: assemble every subsystem, wire
  tests in, build and "launch." Re-wires the `final/` region back into the
  top-level index.

---

## The grading contract (how each mission is validated)

A mission is just a directory under `missions/contrib/<world>/` holding a set of
files. When we rebuild, each mission ships at least the following. **All `.sh`
files are *sourced* by GameShell** (not executed), so a script can inspect
aliases, change the working directory, or set variables — which is why the
convention is to put the logic in a `_mission_*()` function with *parentheses*
(so it runs in a subshell and leaves nothing behind).

- **`check.sh`** — the **only required file.** Sourced when the player runs
  `gsh check`. It must end with a command returning `0` on success and non-zero
  on failure (with an explanatory message on failure). Convention:
  `_mission_check() { ... } ; _mission_check`. This is the source of truth for
  the grade. A failed check *resets* the mission.
- **`goal.txt`** — **required.** A UTF-8 text file shown when the player runs
  `gsh goal` (it is reflown to the terminal width). It explains the station's
  goal pedagogically — this is where the "what a Makefile is" intro lives for
  mission 01. For a randomized goal, use `goal.sh` instead (a script sourced on
  `gsh goal`).
- **`init.sh`** — seeds the mission's **dynamic** content and is sourced every
  time the mission is (re-)started — **never** during global GameShell
  initialisation (that's `static.sh`'s job). This is where the mission's
  **C++ component sources** live (e.g. the CombustionChamber `.cxx`/`.h`, or the
  FuelTank `.cxx`/`.h`): regenerated on each restart, which also means
  students cannot share a single brute-forced solution — exactly what GameShell
  uses `init.sh` for. Two consequences: because `static.sh` is sourced just
  before it, `init.sh` may depend on the static structure already existing; and
  **if `init.sh` returns a non-zero value the mission is cancelled**, so it is
  the right place to assert dependencies (e.g. `make`/`cmake`/`ctest` are
  present) and print a helpful error otherwise. Before rewriting, remove any
  stale file first — and with extreme care: run `rm -f` **only on a path you
  have just verified expands to exactly what you intend, and is non-empty** —
  never on a bare or unexpanded variable (guard it or print it first). This is
  the lesson from this morning's catastrophe, where an `rm -f` on an empty or
  unexpected variable deleted the wrong path. Mission 01 also seeds its starting
  scaffold here — the `Makefile` scaffold, which for mission 01 gives the
  compile recipe as a comment hint and leaves the rule to the student —
  because that scaffold is
  specific to the first mission and is regenerated whenever mission 01 (re-)starts.
- **`static.sh`** — seeds the **static** parts: creates the mission's directory
  in `$GSH_HOME` (the "place" the mission takes place in) and any fixed
  boilerplate the student inherits before starting (e.g. a broken `CMakeLists.txt`
  handed back for a later mission to fix). It is sourced at GameShell init
  **and** on every (re-)start of its mission, so it must be idempotent:
  `mkdir -p` for directories and a `if [ ! -f "$file" ]` guard for any file it
  writes. Use absolute `$GSH_HOME` paths; `$MISSION_DIR` points at the mission's
  own directory (useful for copying files in).
- **`clean.sh`** — removes the parts no longer needed (the dynamic leftovers
  that `init.sh` regenerates, once the mission is over). It is sourced after
  `gsh check` (whether it passed or failed), on `gsh skip`, on `gsh goto N`, and
  on exit. Before it runs, `GSH_LAST_ACTION` tells it which of those triggered it.
- **`auto.sh`** — an **automation / test** script, sourced by the
  `gsh auto` command. It should perform the steps that complete the mission and
  then call `gsh check`. It is mainly useful to auto-verify a mission during
  development (or when `gsh skip` is not enough); it is **not** included in
  distribution archives by default.
- **`test.sh`** — the **self-verifying grader**, sourced by `gsh test` (debug
  mode only). It uses `gsh assert check true` / `gsh assert check false` to
  assert, of its own `check.sh`, that the grader fails without a solution and
  passes with one. A mission whose `test.sh` cannot prove this is not done. Also
  not included in distribution archives.

Grading in practice:

```
gsh check                 # grade the current mission (sources check.sh)
gsh auto                  # if present: auto-complete the mission, then gsh check
gsh test                  # if present: run the self-verifying test.sh (debug mode)
```

`gsh test` prints the number of successful tests and an exit code. A mission is
**coded and validated** when its `test.sh` reports all tests passing with a
solution present and (per its own assertion) failing without one.

---

## Current status

- **Design READMEs written:** all 15 missions + 4 regions + world README.
- **Coded & validated:** Missions 01–06 of the Workshop region —
  `01_the_work_order`, `02_the_many_work_orders`, `03_the_freshness_check`,
  `04_the_scrapping_rule`, `05_the_spec_sheet`, and `06_chain_reaction`.
  Each mission's `test.sh` self-verifies (it asserts the grade fails without a
  solution and passes with one), and both directions have been exercised
  through the real `gsh test` runtime. Mission 03 grades incremental,
  timestamp-driven builds: it forces freshness ordering explicitly (a `sleep`
  plus `touch` / `cp`) rather than leaning on sub-second filesystem resolution,
  and its grade-defining test checks that a source change is actually picked up
  by `make` once the prerequisites are declared — the silent under-build (make
  rebuilding nothing when a source changes) being the footgun this mission is
  built around.
- **`00_the_fabrication_rig`** (The Rig) teaches *why* CMake — the same hand-written Makefile from the Workshop, now too tangled to maintain. The grade is behavioural and runs three checks: the seeded Makefile (no `CMakeLists.txt`) fails configure; a correct out-of-source build produces the `SpecSheet` executable without cluttering the source tree; and running it prints the assembled ship. Its components (`ShipPart.h`, the eight parts, `IgnitorConfig.h`, `InjectorConfig.h`, `Propeller.cxx`) are reused verbatim from the Workshop, so this mission changes only the build description — exactly the bridge it should be. Both directions are exercised through the real `gsh test` runtime.
- `04_the_scrapping_rule` teaches `.PHONY` targets and `clean`: the student
  declares `.PHONY: clean all` and adds a re-runnable `clean` rule. The grade is
  behavioural (check.sh never reads the Makefile) — it drops a stale file named
  `clean` and asserts `make clean` still removes every artifact (the real
  footgun: a rule that shares its name with an existing file is skipped unless it
  is `.PHONY`), that `clean` is idempotent, and that `make all` rebuilds the
  propeller from scratch as the aggregate entry point. Both directions are
  exercised through the real `gsh test` runtime.
- **`05_the_spec_sheet`** teaches variables and a pattern rule — the build becomes
  *abstract*: compilers, flags, and the object list are variables, and a
  `%.o: %.cxx` rule builds any object, so a component dropped into the bench
  compiles and links with no `Makefile` edit. The grade is behavioural (check.sh
  never reads the sheet): at grade time it drops a fresh component (`Wing`) and
  asserts the build picks it up without editing the sheet, that a `CXX` wrapper
  reconfigures the toolchain, and that a source change still rebuilds only that
  object. Both directions are exercised through the real `gsh test` runtime.
- **`06_chain_reaction`** teaches automatic dependency tracking — the build is
  already abstract (mission 05's variables and pattern rule), but the pattern rule
  names only the source, so a header edit makes `make` say "nothing to be done"
  and the objects link stale. The student teaches `make` to keep the ledger itself
  — `-MMD -MP` makes the compiler emit a `.d` file listing every header each
  object includes, and `-include *.d` pulls those ledgers in. The grade is
  behavioural (check.sh never reads the sheet) and runs five checks: editing the
  shared `ShipPart.h` relinks the whole ship (the seeded sheet, with no tracking,
  fails this); touching either component-only header (`IgnitorConfig.h`,
  `InjectorConfig.h`) rebuilds only its own part; the shared header rebuilds every
  dependent; and the `.d` ledgers are generated from cold. Both directions are
  exercised through the real `gsh test` runtime.
- **`cmake/01_first_blueprint`** (Fabrication Bay) teaches the minimal blueprint —
  `project()` + `add_executable()` — to build the ship the Rig forged. The grade is
  behavioural: a seeded stub `CMakeLists.txt` (no `project()`/`add_executable()`)
  forges nothing — the executable artifact is missing — so the grader fails; a
  correct minimal `CMakeLists.txt` forges `build/bin/SpecSheet`, so the grader
  passes. Self-verified via `test.sh` (both directions).
- **`cmake/02_the_production_standard`** (Fabrication Bay) teaches standardizing the
  blueprint: pin the C++ standard (`CMAKE_CXX_STANDARD` + `..._REQUIRED ON`), enable
  warnings (`-Wall -Wextra`), and standardize output location
  (`CMAKE_RUNTIME_OUTPUT_DIRECTORY` → `build/bin/`). The grade is inspection *and*
  behaviour: it inspects the `CMakeLists.txt` for the pinned standard, the required
  flag, and the warning flags (on GCC 11+ the default is already C++17, so behaviour
  alone can't tell a real pin from a lucky default), then builds to confirm it
  compiles with warnings on, a warning actually surfaces, and the artifact lands in
  `build/bin/` and runs. Self-verified via `test.sh` (both directions).
- **Coded & self-verified:** `cmake/03_the_subsystem_workshop` (decompose into
  sub-projects) and `cmake/04_welding_the_subsystem` (propulsion turned into a
  static library and welded into the ship via `add_library()` +
  `target_link_libraries()`) carry a self-verifying `test.sh`. `cmake/05_welding_the_ship`
  (every subsystem a namespaced static library, all welded into SpecSheet by
  qualified names) and `cmake/06_the_launch_pad` (plain `install(TARGETS)` -- the
  ship and its static libraries install under the prefix, honoring
  `CMAKE_INSTALL_PREFIX`) do too. `cmake/07_the_shake_test` (enable the test
  runner and register a shake test that runs the ship under `ctest`) does too.
- **Design notes / pending:** the **Fabrication Bay (cmake)** arc is now fully
  coded and self-verified through `cmake/07_the_shake_test`. The remaining
  design-only work is `final/00_launch_the_starship`, and the entire `final/`
  region is currently un-indexed from the top-level index.

## Known lessons (don't repeat the mistakes)

1. **Stale World seed.** `init.sh` is re-sourced on every (re-)start, but a
   "seed only if absent" guard (a `static.sh` idiom) will refuse to overwrite a
   stale file — so when a later mission's source leaked into an earlier mission's
   region, the earlier mission kept building the wrong component and failed to
   compile. Fixes: (a) in `init.sh`, `rm -f` any regenerated file *before*
   writing it — GameShell's own guidance to avoid stale or duplicated versions
   (and, per this morning's catastrophe, only `rm -f` a path you've verified
   expands to exactly the intended, non-empty target — never a bare variable);
   (b) seed each mission into an isolated region path; (c) each `test.sh` writes
   its own correct seed before checking (self-contained grader).
2. **Environment holes masquerading as content bugs.** The whole cmake arc once
   failed at `cmake configure` — not because the content was wrong, but because
   `cmake`/`ctest` were not installed. Always verify the toolchain before
   blaming mission content. `init.sh` is the right place to assert this (a
   non-zero return cancels the mission with a helpful message).
3. **Shell portability.** GameShell sources call `readlink -f`; on systems where
   `/bin/sh` is `dash` that breaks. Provide a `readlink -f` shim (or call
   `readlink` carefully) and don't rely on bash-only syntax in scripts that run
   under `sh`.

---

## How this world is edited

This world lives and is edited in place under the GameShell mission path — there
is no separate staging tree. Everything below is authored directly at
`missions/contrib/shipyard/`:

```
missions/contrib/shipyard/
├── README.md                    # this world plan (framing, play order, contract)
├── make/                        # Workshop region (hand-written Makefiles)
│   ├── README.md                # region plan
│   └── 01_the_work_order/       # mission = a directory of the graded scripts
│       ├── goal.txt
│       ├── init.sh
│       ├── static.sh
│       ├── check.sh
│       ├── clean.sh
│       ├── auto.sh            # (dev) auto-solve
│       └── test.sh            # (dev) self-verifying grader
├── transition/                  # the bridge region (why CMake)
├── cmake/                       # Fabrication Bay region (real CMake builds)
└── final/                       # Testing & Launch (design notes: ctest, capstone)
```

**Editing loop.** To change a mission, edit the files in that mission's
directory and re-run the engine against it:

```
gsh goto make/01_the_work_order    # land in the mission
gsh test                           # run its test.sh (self-verifying grader, debug mode)
```

`gsh test` must pass with a solution and fail without one — that's the "done"
gate. For a quick end-to-end check of the whole world in play order, iterate
`gsh goto` through each mission and run `gsh check`.

Because GameShell re-sources `static.sh`/`init.sh` on every (re-)start, changes
to those scripts take effect on the next `gsh goto` / `gsh reset` — no copy step,
no staging directory to drift out of sync.
