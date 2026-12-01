# Mission 03 — The Freshness Check

**Region:** The Workshop  ·  **Skill:** timestamps / incremental builds  ·  **Tests:** 3

## Objective
Building everything every time is wasteful. The student learns Make's core
superpower: it rebuilds **only** what is out of date, by comparing file
**timestamps**. The mission is about correctness of the dependency-on-source
relationship, not about writing rules from scratch.

## Story beat
The yard just realized it has been re-forging every housing on every order,
even the ones that never changed. Time to make the shop *check freshness* before
it works.

## Learning outcomes
- A target is rebuilt when a prerequisite is **newer** than it.
- Declaring the correct prerequisites is what makes incremental builds correct.
- A target with no prerequisites always runs (the classic footgun).
- `.PHONY` targets aren't fooled by a file of the same name.

## Deliverable
- A `Makefile` where each target depends on its real inputs, so that
  `make` is a no-op when nothing changed and rebuilds the right things when a
  source is touched.

## Validation (check.sh / test.sh)
- **Test 1:** no correct source prerequisite → touching the source still does not
  rebuild → grader fails.
- **Test 2:** correct prerequisites → `make` is a no-op on a clean build, then
  touching a source triggers exactly the right rebuild → grader passes.
- **Test 3:** removing a target artifact forces its rebuild regardless of
  timestamps → grader passes.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: seed sources + a `Makefile` whose targets miss (or misattribute)
  their source prerequisites — the student fixes the timestamp relationship.
- `check.sh`: `make` with unchanged inputs → expect "nothing to do" / no rebuild
  marker; then `touch` a source → expect the dependent to rebuild.
- `test.sh`: self-verify.
- `clean.sh`: reset timestamps / remove artifacts.

## Open questions for Nick
- Concrete signal for "rebuilt" (a build marker file vs. artifact mtime vs.
  build output). Prefer an explicit marker file for a deterministic grader.
- Whether to test the "always runs when no prereqs" footgun as a separate case.
