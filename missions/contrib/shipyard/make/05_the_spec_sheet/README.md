# Mission 05 — The Spec Sheet (STRETCH)

**Region:** The Workshop  ·  **Skill:** variables + pattern rules  ·  **Tests:** 4

## Objective
Hand-written rules work until the project grows. Now the student abstracts the
build: **variables** for compilers, flags, and output; and a **pattern rule**
(`%.o: %.c`) that builds any object without enumerating every source. This is
the bridge concept that makes CMake's automation feel like relief rather than a
new language.

## Story beat
The yard's got dozens of parts now and the head fabricator is tired of editing
the Makefile by hand for every new order. "There has to be a *spec* — a template
— for this," they say. There is. Enter variables and pattern rules.

## Learning outcomes
- Variables (`CC`, `CFLAGS`, `SRCS`, `OBJDIR`) centralize configuration.
- Automatic prerequisites (`$@`, `$<`) describe a rule once, for all sources.
- A pattern rule (`%.o: %.c`) generates rules for every matching file.
- `-include *.d` / dependency scanning (stretch, optional).

## Deliverable
- A `Makefile` that builds the whole ship from a pattern rule driven
  by variables — no per-file rules.

## Validation (check.sh / test.sh)
- **Test 1:** no pattern rule / no variables → adding a new source requires
  hand-editing → grader fails.
- **Test 2:** variables + `%.o: %.c` → a new source is picked up automatically
  and the project builds → grader passes.
- **Test 3:** changing a variable (e.g. `CFLAGS`) reconfigures the build
  correctly → grader passes.
- **Test 4:** incremental correctness preserved through the abstraction
  (touch a source → only it rebuilds) → grader passes.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed several sources + a `Makefile` with
  explicit per-file rules (the "old way"). The student must replace it with
  variables + a pattern rule. `rm -f` before writing.
- `check.sh`: add an *extra* source at grade time and assert the build picks it
  up without editing the Makefile (proves the pattern rule), then build.
- `test.sh`: self-verify.
- `clean.sh`: remove artifacts.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `Makefile`, builds, and grades via `gsh check`. Not part
  of the student play path; not shipped in the distribution archives.

## Open questions for Nick
- Depth: pattern rules only, or also automatic dependency generation (`-MMD -MP`
  + `-include`)? Lean: pattern rules + variables; dependency scan as optional
  stretch.
- Number and names of seeded sources.
