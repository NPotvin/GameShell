# Mission 05 — The Spec Sheet (STRETCH)

**Region:** The Workshop  ·  **Skill:** variables + pattern rules  ·  **Tests:** 4

## Objective
Hand-written rules work until the project grows. Now the student abstracts the
build: **variables** for compilers, flags, and outputs; and a **pattern rule**
(`%.o: %.cxx`) that builds any object without enumerating every source. This is
the bridge concept that makes CMake's automation feel like relief rather than a
new language.

## Story beat
A patron ships a crate of new components — more `.cxx`/`.h` files than the
fabricator can hand-rule, and every new part means another edit to the Makefile.
"There has to be a *spec* — a template — for this," they say. There is: a
template rule plus a few variables. The detail that pays off later: these parts
all share a mounting header, `ShipPart.h`, which turns "add a new part" into the
pattern-rule proof in Test 2 — and later into the dependency footgun mission 06
grades.

## Learning outcomes
- Variables (`CXX`, `CFLAGS`, `SRCS`, `OBJS`) centralize configuration.
- Automatic prerequisites (`$@`, `$<`) describe a rule once, for all sources.
- A pattern rule (`%.o: %.cxx`) generates a rule for every matching file, so a
  newly added source is picked up with no Makefile edit.
- Header dependency tracking is intentionally deferred — that's mission 06,
  "Chain Reaction." This mission abstracts the *rules*; it does not yet track
  *what changed* between headers.

## Deliverable
A `Makefile` that builds the whole ship from a pattern rule driven by
variables — no per-file rules, and no per-file header prerequisites.

## Validation (check.sh / test.sh)
- **Test 1:** hand-written per-file rules (no pattern rule / no variables) →
  adding a new source requires a hand-edit → grader fails.
- **Test 2:** variables + `%.o: %.cxx` → a new source is picked up automatically
  and the project builds → grader passes. *(This is the pattern-rule proof: the
  grader drops a fresh component at grade time.)*
- **Test 3:** changing a variable (e.g. `CFLAGS`) reconfigures the build
  correctly → grader passes.
- **Test 4:** incremental correctness preserved through the abstraction (touch a
  **source** → only that object rebuilds) → grader passes.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed several components (all sharing
  `ShipPart.h`) + a `Makefile` with explicit per-file rules (the "old way"). The
  student must replace it with variables + a pattern rule. `rm -f` before
  writing.
- `check.sh`: add an *extra* source at grade time and assert the build picks it
  up without editing the Makefile (proves the pattern rule), then build.
- `test.sh`: self-verify.
- `clean.sh`: remove artifacts.
- `auto.sh`: development aid — auto-completes the mission by writing the worked
  reference `Makefile`, builds, and grades via `gsh check`. Not part of the
  student play path; not shipped in the distribution archives.

## Design decisions
- **Five new components — ten files (`*.cxx`/`*.h`):** NoseCone, Fins, Booster,
  LandingLegs, and Cockpit. All share the base-class header `ShipPart.h`,
  extending the base rocket (CombustionChamber + FuelTank + Burner → SpecSheet)
  into a crewed ship — which also sets up the later CMake capstone.
- **Two components own a config header.** `CombustionChamber.h` includes
  `IgnitorConfig.h` and `FuelTank.h` includes `InjectorConfig.h` — each a
  header-only, component-specific config (not the shared mounting interface,
  `ShipPart.h`). They are seeded with the components and carried unchanged into
  mission 06, so the "new" ship the fabricator rebuilds is the *same* ship it
  assembled here — only the way its Makefile is written changes.
- **Dependency tracking is mission 06's job.** This mission stays
  pattern-rules + variables only; the shared `ShipPart.h` change is the
  silent-under-build footgun mission 06 grades.
