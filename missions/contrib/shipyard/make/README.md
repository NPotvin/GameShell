# The Workshop — region plan

**Theme:** the hand-tool fabrication shop. Before the shipyard had build
systems, fabricators made parts one order at a time with plain `make` and a
hand-written `Makefile`. This region teaches the complete mental model of the
Make build tool, end to end — building the student's own ship piece by piece.
Each piece is a small C++ component with a `str()` method that returns the
piece's ASCII-art representation. Mission 01 forges the **combustion chamber**
(`CombustionChamber.cxx`/`.h`); later missions add the rest of the components
and subsystems.

**Skill arc (in order):**

1. `01_the_work_order` — a single rule that builds the target.
2. `02_the_many_work_orders` — multiple rules tied together with inter-target
   dependencies (`all: part1 part2 part3`).
3. `03_the_freshness_check` — rebuild only what changed, using timestamps.
4. `04_the_scrapping_rule` — clean up: `.PHONY` targets and `make clean`.
5. `05_the_spec_sheet` (STRETCH) — abstract the build with variables and
   pattern rules.
6. `06_chain_reaction` (STRETCH) — automatic dependency tracking so a header
   change rebuilds every dependent (no silent under-build).

**Outcome:** by the end of this region the student can read and write a Makefile
that builds, rebuilds incrementally, cleans, and stays maintainable. That skill
is exactly what makes the transition to CMake in the next region *feel*
necessary — which is the whole point of the arc.

**Grading contract:** each mission ships the standard GameShell set (see the
world `README.md`): `goal.txt` (required goal text), `init.sh` (the mission's
dynamic C++ component sources — for mission 01, the `CombustionChamber` source
and a `Makefile` scaffold that gives the compile recipe as a hint (the rule is
left for the student), regenerated each restart),
`static.sh` (static structure + any fixed boilerplate), `check.sh` (the grade),
`clean.sh`, and — for development — `auto.sh` and `test.sh` (the
self-verifying grader).

## Status

| Mission | Skill | State |
|---------|-------|-------|
| `01_the_work_order` | A single Makefile rule | **Coded & validated** — `test.sh` self-verifies; both directions exercised. |
| `02_the_many_work_orders` | Multiple rules + inter-target deps (assembles the propeller) | **Coded & validated** — `test.sh` self-verifies; both directions exercised. |
| `03_the_freshness_check` | Timestamps / incremental builds | **Coded & validated** — `test.sh` self-verifies; both directions exercised. |
| `04_the_scrapping_rule` | `.PHONY` + `clean` | **Coded & validated** — `test.sh` self-verifies; both directions exercised through the real `gsh test` runtime. |
| `05_the_spec_sheet` (STRETCH) | Variables + pattern rules | **Coded & self-verified** — `test.sh` self-verifies; both directions exercised through the real `gsh test` runtime. |
| `06_chain_reaction` (STRETCH) | Automatic dependency tracking | **Coded & validated** — `test.sh` self-verifies; both directions exercised through the real `gsh test` runtime. |
