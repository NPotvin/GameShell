# Mission 02 — The Many Work Orders

**Region:** The Workshop  ·  **Skill:** multiple rules + inter-target dependencies  ·  **Tests:** 2

## Objective
One rule is fine for one part. A ship needs several. The student writes
**multiple rules** and wires them together with **inter-target dependencies** so
that building the assembly (`all`) builds its parts together, in the right order.

## Story beat
Mission 01 forged the combustion chamber; now the order calls for more. The
student forges two new components — a fuel tank and a burner — alongside the
chamber from Mission 01, then assembles the **propeller** (the base rocket of the
ship). The propeller is already coded (`Propeller.cxx` on the bench): it runs the
three parts and combines their ASCII art into a single propeller picture. The
student's job is to write the fuel tank and burner, and to wire every part into
one `all:` target so a single `make all` forges the whole base rocket.

## Learning outcomes
- A target can depend on other targets: `all: part1 part2 part3`.
- `make` resolves the dependency graph and builds prerequisites first.
- The default target (`all`, or the first one) triggers the whole build.
- Every part is its own rule; the `all` target lists the parts as prerequisites.

## Deliverable
- `FuelTank.h` / `FuelTank.cxx` and a Makefile rule that forges the fuel tank.
- `Burner.h` / `Burner.cxx` and a Makefile rule that forges the burner.
- A `Makefile` whose `all:` target (through the propeller) lists the combustion
  chamber, the fuel tank, and the burner as dependencies, so `make all` builds
  the whole base rocket.

## Validation (check.sh / test.sh)
- **Test 1:** the bench is seeded with only the combustion chamber and the
  propeller's code -- no `all:` rule. `make all` builds nothing → a required
  part is missing → grader fails.
- **Test 2:** the student forges the tank and burner and wires the dependency
  graph → `make all` produces the chamber, the tank, the burner, and the
  propeller, which assembles them into one base rocket → grader passes.
- The grade checks the dependencies in the Makefile, not timestamps or build
  order: every part must be a real, runnable artifact, and the propeller must
  genuinely assemble the three.
- `test.sh` asserts both directions.

## Implementation plan
- **`init.sh`**: seed the forged combustion chamber (Mission 01's result) and the
  propeller's assembly code (`Propeller.cxx`), plus a `Makefile` with the chamber
  rule and three TODO notes. The fuel tank and burner are deliberately **not**
  seeded -- they are the student's work.
- **`check.sh`**: run `make all`, assert every part (chamber, tank, burner) is a
  real executable that runs, and assert the propeller runs and assembles them.
  A missing or partial `all:` line leaves a part unbuilt and the grade fails.
- `test.sh`: self-verify against stub vs reference solution.
- `auto.sh`: writes the worked solution (the tank and burner sources + the full
  dependency graph) and grades it.
- `clean.sh`: remove all part artifacts.

## Open questions for Nick
- Resolved: the propeller (base rocket) is an aggregation of the three parts --
  it runs the chamber, the fuel tank, and the burner and combines their ASCII
  art into one propeller picture. The grade checks only the Makefile
  dependencies and that the propeller genuinely assembles them, never timestamps
  or build order. The combustion chamber is seeded (previous mission's result);
  the fuel tank and burner are the student's TODO work; the propeller's code is
  seeded for the student.
