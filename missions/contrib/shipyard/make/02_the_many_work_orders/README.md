# Mission 02 — The Many Work Orders

**Region:** The Workshop  ·  **Skill:** multiple rules + inter-target dependencies  ·  **Tests:** 3

## Objective
One rule is fine for one part. A ship needs several. The student writes
**multiple rules** and wires them together with **inter-target dependencies** so
that building the assembly (`all`) builds its parts in the right order.

## Story beat
The single housing won't fly. Now the order calls for a stack of interdependent
parts — build one, then the parts that depend on it. The student learns that
`make` can reason about *what depends on what*.

## Learning outcomes
- A target can depend on other targets: `all: part1 part2 part3`.
- `make` resolves the dependency graph and builds prerequisites first.
- The default target (`all`, or the first one) triggers the whole build.
- Building a part that's already up-to-date is skipped; building a dependent
  rebuilds dependents.

## Deliverable
- A `Makefile` with several rules and a top-level `all` target listing the parts
  as dependencies.

## Validation (check.sh / test.sh)
- **Test 1:** rules exist but are unlinked (no inter-target deps) → grader fails
  (a dependent part is missing / not built).
- **Test 2:** correct dependency graph → `make all` produces every part in order
  → grader passes.
- **Test 3:** (incremental flavour) removing a part and re-running `all` rebuilds
  it via its dependency → grader passes.
- `test.sh` asserts the fail/pass directions.

## Implementation plan
- `static.sh`: seed the part sources plus a `Makefile` skeleton that is
  deliberately **unlinked** (the student must add the `all: ...` line and the
  per-part prerequisites).
- `check.sh`: run `make all`, assert each part artifact exists, and that a
  dependency edge is real (e.g. deleting one part forces its dependents to
  rebuild).
- `test.sh`: self-verify against stub vs reference solution.
- `clean.sh`: remove all part artifacts.

## Open questions for Nick
- How many parts, and what the dependency topology is (linear, diamond, tree).
- Whether "rebuilt in order" should be *observed* (e.g. a marker file touched at
  build time) or merely *implied* by correct dependencies.
