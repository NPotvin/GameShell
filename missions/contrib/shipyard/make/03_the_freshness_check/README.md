# Mission 03 — The Freshness Check

**Region:** The Workshop  ·  **Skill:** incremental builds — `make` is lazy  ·  **Tests:** 3

## Objective

Building everything on every run is wasteful — but the *silent* failure is worse.
Make's core superpower is that it rebuilds **only** what is out of date, deciding
that by comparing file **timestamps**. This mission is about *feeling* that
laziness, and about the one thing it depends on: **prerequisites**. The student is
handed a Makefile with a single broken freshness relationship, fixes it, and then
watches `make` rebuild just the branch of the dependency graph that changed while
the rest of the ship is left untouched.

The mission is about **correct prerequisites**. Prerequisites are what make's
laziness depends on. A target with no prerequisites has no freshness information:
make never considers it stale, so when its inputs change it is silently rebuilt
*never* — the object is left stale and the program keeps running with old code.
That silent under-build is the footgun this mission is built around.

## Story beat

The yard has been re-forging every housing on every order, even the ones that
never changed — burning heat on parts that were already good. But the deeper problem
is subtler: because one component's rule declares no inputs, `make` cannot tell when
that component changes, so a fix to it is quietly ignored and the rocket is shipped
with a stale part. Time to make the shop *check freshness* before it works.

To prove it, an updated combustion chamber arrives on the bench: a new
`CombustionChamber.cxx` whose housing now prints bigger. The student swaps the old
chamber for the new one — **source only**, the `CombustionChamber.h` header is left
untouched — and runs `make all`. With correct prerequisites, `make` rebuilds exactly
**two** things — the changed chamber's object file and the propeller that links it —
and leaves the fuel tank and burner alone. Then the propeller re-renders with the new
chamber, so the student *sees* that the rebuild did something real.

## Learning outcomes

- A target is rebuilt only when a prerequisite is **strictly newer** than it (or
  missing). Equal timestamps mean "up to date".
- Declaring the correct prerequisites is what makes incremental builds possible.
  A target with **no** prerequisites has no freshness information, so make never
  rebuilds it when its inputs change — it silently goes stale, and nobody notices.
- Running `make` twice proves the point: the first run does the work, the second
  is a no-op because everything is now fresh.
- A change to one component forces only that component and its dependents to
  rebuild — nothing else in the ship is disturbed.

## Deliverable

- **Fix the one broken prerequisite.** The seeded Makefile is the mission-02
  propeller build, but one rule is missing its real inputs — the `CombustionChamber`
  compile rule declares no prerequisites, so `make` cannot tell when its source
  changes and will leave `CombustionChamber.o` (and therefore the propeller) stale
  after any source edit. Add the correct prerequisites
  (`CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h`) so `make` can
  be lazy again.
- **The swap experiment.** With the Makefile fixed, swap in the updated combustion
  chamber: copy the new source over the old
  (`cp CombustionChamber_new.cxx CombustionChamber.cxx` — **not** `mv`, which
  preserves the old timestamp and would fool the freshness check), then run `make
  all`. The student should observe exactly **two** targets rebuilding
  (`CombustionChamber.o` and `Propeller`) and the other two object files untouched.
  Running `make all` a second time must report `nothing to be done`.
- **The visible payoff.** The new chamber prints a bigger housing, so after `make
  all` `./Propeller` renders the updated chamber. If make rebuilt the right things,
  the picture changed; if it missed the rebuild (the broken rule) it did not.

## Validation (check.sh / test.sh)

- **Test 1 — prerequisites are what laziness depends on.** Force the combustion
  chamber's source to be newer than its object (the grader makes it strictly newer
  with a `sleep` + `touch`). A correct rule rebuilds the chamber object and the
  propeller that links it; the prerequisite-less rule rebuilds *neither* and the
  propeller is left stale. The grader fails until the student declares the
  prerequisites. (This is the silent under-build the lesson is about, not an
  over-build.)
- **Test 2 — laziness and precise incremental rebuild.** With nothing changed, a
  second `make all` does no work; the grader asserts no object or the propeller was
  rebuilt. Then swapping in the updated combustion chamber rebuilds *only*
  `CombustionChamber.o` and `Propeller` (the other two object files keep their
  timestamps), and `./Propeller` actually prints the new chamber. The grader passes.
- **Test 3 — a missing artifact always rebuilds.** Deleting the propeller forces it
  to be rebuilt regardless of timestamps. The grader passes.
- `test.sh` asserts both directions: it fails on the broken seed and passes once
  fixed. Because the grader intentionally mutates the bench (it swaps a source and
  deletes an artifact), `test.sh` re-seeds before each assertion so the two
  directions cannot contaminate each other.

## Implementation plan

- **`static.sh`** creates the world directory only. All dynamic content is seeded
  by `init.sh`, because `init.sh` regenerates the bench on every (re-)start while
  `static.sh` uses guarded writes that would otherwise keep the student's fixed
  Makefile instead of resetting to the broken seed.
- **`init.sh`** regenerates the dynamic content on each (re-)start and rebuilds the
  baseline propeller so the bench always starts complete. It seeds the combustion
  chamber, the fuel tank and the burner (headers + sources), the updated bench part
  (`CombustionChamber_new.cxx`) waiting on the bench, the propeller's assembly code
  (`Propeller.cxx`), and the seeded **broken** Makefile, then runs a baseline
  `make all`. Keeps the `g++` and `GSH_HOME` guards from the earlier missions.
- **`check.sh`** grades laziness deterministically. Because the student authors the
  Makefile, the grader cannot rely on a recipe marker, so it compares an artifact's
  mtime before and after each build. Freshness relationships are forced explicitly
  (a `sleep 1` + `touch` makes a source strictly newer than its object; a `sleep 1`
  + `cp` makes a swap strictly newer than the object it replaces), so the grader
  does not lean on sub-second filesystem resolution. It asserts the prerequisite
  catch (Test 1), that a repeated `make all` is a no-op (Test 2a), that a swap
  rebuilds only the changed branch and the output actually changes (Test 2b), and
  that a missing artifact rebuilds (Test 3).
- **`test.sh`** — self-verify against the broken seed vs. the fixed Makefile,
  re-seeding between the two phases.
- **`clean.sh`** — removes the artifacts and resets the bench for the next start.

## Timestamp pitfalls (do not let the demo die silently)

- **`mv` preserves mtime.** Swapping the part with `mv` keeps the new source's old
  timestamp, so it can end up older than the existing object and `make` rebuilds
  nothing. The student must use `cp` (or `cat src > dst`), which writes *now*.
- **`make` needs strictly newer.** Equal timestamps are "up to date". Guard the
  swap with `sleep 1`, or have the grader force the ordering explicitly — do not
  lean on sub-second filesystem resolution.
- **Prefer deterministic grading.** mtime comparisons are inherently racy, so the
  grader forces the ordering explicitly (sleep + touch / sleep + cp) rather than
  trusting whatever the filesystem hands it.

## Narrative thread (whole world)

Every mission builds a piece of the ship. Mission 03 does not add a piece — it
makes the shop stop wasting work on pieces that are already done, and — more
importantly — stops trusting a build that silently ships stale parts. That habit,
"rebuild only what changed and know it actually happened," is exactly what scales to
the CMake arc: a real build system exists because hand-building everything stops
working once the ship gets big.
