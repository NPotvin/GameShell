# Mission 02 — The Many Work Orders

**Region:** The Workshop  ·  **Skill:** multiple rules + inter-target dependencies  ·  **Tests:** 2

## Objective
One rule is fine for one part. A ship needs several. The student wires
**multiple rules** together with **inter-target dependencies** so that building
the assembly (`all`) builds its components together, in the right order.

## Story beat
Mission 01 forged the combustion chamber; now the order calls for more. The
fuel tank and the burner are now on the bench too, alongside the chamber. The
**propeller** (`Propeller.cxx`, the base rocket of the ship) is the one program
this mission ships: it links the three components together and prints their
ASCII art joined into a single propeller picture, so its `main()` already lives
in `Propeller.cxx`. The components are already coded -- the student's job is
only the fabricator's instruction sheet: the `Makefile` that tells `make` how to
compile each component and link them.

## Learning outcomes
- A target can depend on other targets: `all: part1 part2 part3`.
- `make` resolves the dependency graph and builds prerequisites first.
- The default target (`all`, or the first one) triggers the whole build.
- An assembly target (the propeller) must depend on the *compiled* components so
  they are built before the propeller is linked.

## Deliverable
- The **`Makefile`** is the student's only deliverable. The C++ components
  (combustion chamber, fuel tank, burner -- headers and sources, art only -- no
  `main()`) and the propeller's assembly code (`Propeller.cxx`, with the single
  `main()`) are provided scaffolding, never written by the student. The object
  files and the executable are a consequence of running `make`, not something
  the student hand-produces.
- Within that `Makefile`: a compile rule for the fuel tank, a compile rule for
  the burner, a propeller rule that depends on the three compiled components (an
  inter-target dependency), and an `all:` target that links the whole base
  rocket.

## Validation (check.sh / test.sh)
- **Test 1:** the bench is seeded with the chamber worked-example rule, the
  remaining compile/link commands only as comment hints (no finished rule to
  uncomment), and the propeller's code -- there is no `all:` rule. `make all`
  builds nothing → a required component is missing → grader fails.
- **Test 2:** the worked Makefile compiles the fuel tank and the burner, links
  the propeller from the three objects, and wires everything into one `all:`
  target → `make all` produces the propeller, which forges the base rocket →
  grader passes.
- The grade checks the dependencies in the Makefile: `make all` must succeed,
  the propeller must be produced, and it must genuinely assemble the three
  components. It never checks timestamps or build order.
- `test.sh` asserts both directions.

## Implementation plan
- **`init.sh`**: seeds every component on the bench -- the combustion chamber
  (Mission 01's result), the fuel tank and burner (headers + sources, art only),
  and the propeller's assembly code (`Propeller.cxx`, holding the single `main()`)
  -- plus a `Makefile` with the chamber rule as a worked example and the
  remaining compile/link commands given as raw hand-typed hints (no finished
  rules to uncomment). The
  components are deliberately **provided**, not student work; the student's only
  deliverable is the `Makefile`.
- **`check.sh`**: run `make all`, assert the propeller is produced, and assert
  it runs and forges the base rocket. A missing or partial `all:` line (or a
  propeller that does not depend on the three components, so it will not link)
  leaves the base rocket unbuilt and the grade fails.
- `test.sh`: self-verify against stub vs reference Makefile.
- `auto.sh`: writes the worked Makefile (the full dependency graph) and grades
  it.
- `clean.sh`: remove all part artifacts.

## Open questions for Nick
- Resolved: the propeller (base rocket) is the single program of the mission;
  it links the combustion chamber, the fuel tank, and the burner and prints
  their ASCII art joined into one propeller picture. The grade checks only the
  Makefile dependencies and that `make all` produces a working propeller, never
  timestamps or build order. The combustion chamber is seeded (previous
  mission's result); the fuel tank and burner are **provided** (headers +
  sources, art only), not student TODO work; the propeller's code is seeded with
  the mission's single `main()`. The student's sole deliverable is the
  `Makefile`.
