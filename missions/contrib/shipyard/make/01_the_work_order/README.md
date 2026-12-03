# Mission 01 — The Work Order

**Region:** The Workshop  ·  **Skill:** a single Makefile rule  ·  **Tests:** 2

## Objective
The student receives a work order and must produce a `Makefile` with **one rule**
that builds the requested artifact from the given source. This is the "hello
world" of Make: what a target is, what a recipe is, and how `make <target>`
invokes it.

## Story beat
The yard's simplest order: forge the first component of their own ship — a
**combustion chamber** for the rocket. One input, one output, one rule. Every
workshop in the yard builds a piece of this ship; here they lay the foundation,
and by the end of the world they'll have assembled a full, launchable vessel.

## Learning outcomes
- A Makefile line is `target: prerequisites`, followed by a tab-indented recipe.
- Running `make` with no target builds the *first* (default) target.
- Recipes run under the shell; each line is a separate shell invocation.
- The pre-seeded source is **consumed by the fabricator** — the world's basic
  build tool that the student is now scripting (this is `make`, in-world).

## Deliverable
- `Makefile` containing a single rule that turns the provided CombustionChamber
  source into the required output artifact.

## Validation (check.sh / test.sh)
- **Test 1:** the seeded `Makefile` holds only clue comments — the compile
  recipe given as a hint, no rule written — so `make` builds nothing and the
  grader fails.
- **Test 2:** a correct single-rule `Makefile` → `make` produces the artifact →
  grader passes.
- `test.sh` must assert both directions.

## Implementation plan
- **`init.sh`**: seed the C++ source — a `CombustionChamber` class split across
  `CombustionChamber.h` (class declaration + `str()` signature) and
  `CombustionChamber.cxx` (the `CombustionChamber::str()` implementation, which
  returns the chamber as ASCII art) plus a small `main.cxx` that prints it — and
  the pre-seeded `Makefile` scaffold
  (mission-01 only), which gives the compile recipe as a comment hint and
  leaves the rule structure for the student.
  Both are regenerated each restart, so the student always starts clean and never
  inherits a stale file (see the world README's init.sh `rm`-safety rule before
  regenerating any file). The source is pre-seeded; the student writes the
  **Makefile**, not the program.
- **`goal.txt`**: a pedagogical intro to what a Makefile is and how `make` consumes
  it, so this is genuinely their first one.
- **`check.sh`**: run `make` (or `make <target>`), assert the artifact exists (and,
  ideally, runs / has expected output).
- **`test.sh`**: run `check.sh` twice — once against the seeded hint Makefile
  (no rule; must fail), once against a reference solution (must pass).
- **`clean.sh`**: restore the pristine seed.

## Open questions for Nick
- The output artifact name (the binary / `make` target the student produces).
- The exact ASCII art `str()` returns — size and how detailed the combustion
  chamber should be.

## Narrative thread (whole world)
Every mission builds a piece of the ship. Mission 01 is the combustion chamber;
the later Workshop and Fabrication Bay missions build the remaining components
and subsystems, which the capstone (`final/00_launch_the_starship`) assembles
into a full, launchable starship.
