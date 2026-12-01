# Mission 04 — The Scrapping Rule

**Region:** The Workshop  ·  **Skill:** `.PHONY` targets and `clean`  ·  **Tests:** 3

## Objective
A shop that only builds is half a shop. The student adds **phony meta-targets**
— most importantly `clean` — and learns why target names that clash with file
names are dangerous.

## Story beat
Production leaves scrap everywhere. Before the yard can move to the next order,
someone has to clear the floor. But the floor-clearing rule has a trap: if you
name a target after a file that exists, Make thinks the work is already done.

## Learning outcomes
- `.PHONY: clean all` declares targets that are never real files.
- `clean` removes build artifacts and must work even when nothing was built.
- A rule named `app` silently breaks if a file called `app` exists.
- Order of operations: clean must be robust and re-runnable.

## Deliverable
- A `Makefile` with a correct `.PHONY` declaration and a `clean` rule that
  reliably removes artifacts.

## Validation (check.sh / test.sh)
- **Test 1:** `clean` without `.PHONY` and with a stale file of the same name →
  `make clean` reports "nothing to do" / does not remove → grader fails.
- **Test 2:** `.PHONY` + `clean` → artifacts removed even when target "exists"
  and when nothing was built → grader passes.
- **Test 3:** `clean` is idempotent / re-runnable → grader passes.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: seed sources + a `Makefile` that defines a `clean` rule **without**
  `.PHONY`, and drop a file named after a target into the region so the bug is
  live.
- `check.sh`: create a same-named file, run `make clean`, assert it is removed.
- `test.sh`: self-verify.
- `clean.sh`: restore pristine seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `Makefile`, builds, and grades via `gsh check`. Not part
  of the student play path; not shipped in the distribution archives.

## Open questions for Nick
- Whether to also cover `all` as a phony meta-target or keep focus on `clean`.
- The exact "trap" file name to seed.
