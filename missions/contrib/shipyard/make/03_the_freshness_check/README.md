# Mission 03 — The Freshness Check

**Region:** The Workshop  ·  **Skill:** incremental builds — `make` is lazy  ·  **Tests:** 3

## Objective

Building everything on every run is wasteful. Make's core superpower is that it
rebuilds **only** what is out of date, deciding that by comparing file
**timestamps**. This mission is about *feeling* that laziness, not about writing
rules from scratch: the student is handed a Makefile with a single broken
freshness relationship, fixes it, and then watches `make` rebuild just the branch
of the dependency graph that changed while the rest of the ship is left untouched.

The mission is about **correct prerequisites**. Prerequisites are what make
laziness depends on — without them, `make` cannot know what is up to date, and it
rebuilds everything (or nothing).

## Story beat

The yard has been re-forging every housing on every order, even the ones that
never changed — burning heat on parts that were already good. Time to make the
shop *check freshness* before it works.

To prove it, a new burner design arrives on the bench: an updated
`Burner.cxx` whose flame now prints bigger. The student swaps the old burner for
the new one — **source only**, the `Burner.h` header is left untouched — and runs
`make all`. With correct prerequisites, `make` rebuilds
exactly **two** things — the changed burner's object file and the propeller that
links it — and leaves the combustion chamber and fuel tank alone. Then the
propeller re-renders with the new flame, so the student *sees* that the rebuild
did something real.

## Learning outcomes

- A target is rebuilt only when a prerequisite is **strictly newer** than it (or
  missing). Equal timestamps mean "up to date".
- Declaring the correct prerequisites is what makes incremental builds possible.
  A target with **no** prerequisites has no freshness information, so it always
  runs — the classic footgun.
- Running `make` twice proves the point: the first run does the work, the second
  is a no-op because everything is now fresh.
- A change deep in the graph (one component) forces only that component and its
  dependents to rebuild — nothing else.

## Deliverable

- **Fix the one broken prerequisite.** The seeded Makefile is the mission-02
  propeller build, but one rule is missing its real inputs — the `CombustionChamber`
  compile rule declares no prerequisites, so `CombustionChamber.o` rebuilds on
  *every* `make`, even when the source never changed. Add the correct
  prerequisites (`CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h`)
  so `make` can be lazy again.
- **The swap experiment.** With the Makefile fixed, swap in the updated burner:
  copy the new source over the old (`cp Burner_new.cxx Burner.cxx` — **not** `mv`,
  which preserves the old timestamp and would fool the freshness check), then run
  `make all`. The student should observe exactly **two** targets rebuilding
  (`Burner.o` and `Propeller`) and the other two object files untouched. Running
  `make all` a second time must report `nothing to be done`.
- **The visible payoff.** The new burner prints a bigger flame, so after `make all`
  `./Propeller` renders the updated flame. If make rebuilt the right things, the
  picture changed; if it rebuilt everything or nothing, it did not.

## Validation (check.sh / test.sh)

- **Test 1 — the break is wasteful.** Against the seeded Makefile, running `make`
  twice rebuilds the prerequisite-less target both times (the combustion chamber
  object, and therefore the propeller) even though nothing changed. A correct,
  lazy build does not. Grader fails until the student adds the prerequisites.
- **Test 2 — laziness works.** After the fix, `make all` is a no-op when nothing
  changed; swapping in the updated burner rebuilds *only* `Burner.o` and
  `Propeller` (the other two object files keep their original timestamps); the
  second `make all` is again a no-op. Grader passes.
- **Test 3 — a missing artifact always rebuilds.** Deleting one object (or the
  propeller) forces that target and its dependents to rebuild regardless of
  timestamps. Grader passes.
- `test.sh` asserts both directions (fails on the broken seed, passes once fixed).

## Implementation plan

- **`static.sh`** seeds the static structure: the full propeller Makefile from
  mission 02 with the single break in the `CombustionChamber` rule, the
  already-compiled `.o` files and the `Propeller` binary built from them, and the
  fresh `Burner_new.cxx` sitting on the bench next to the installed `Burner.cxx`.
  Idempotent (`mkdir -p`, guarded writes).
- **`init.sh`** regenerates the dynamic content on each (re-)start and rebuilds the
  baseline artifacts so the bench always starts with a built propeller. Keeps the
  `g++` and `GSH_HOME` guards from the earlier missions.
- **`check.sh`** grades laziness deterministically: it forces timestamp ordering
  with a `sleep 1` between the baseline build and the swap (sub-second mtimes are
  the usual source of flaky freshness checks), then asserts — via a recipe log or
  explicit mtime check — that the swap rebuilds exactly `Burner.o` and
  `Propeller`, that `CombustionChamber.o`/`FuelTank.o` are untouched, and that
  `./Propeller` prints the new flame; it also asserts a repeated `make all` is a
  no-op.
- **`test.sh`** — self-verify against the broken seed vs. the fixed Makefile.
- **`clean.sh`** — removes the artifacts and resets the bench for the next start.

## Timestamp pitfalls (do not let the demo die silently)

- **`mv` preserves mtime.** Swapping the part with `mv` keeps the new source's old
  timestamp, so it can end up older than the existing object and `make` rebuilds
  nothing. The student must use `cp` (or `cat src > dst`), which writes *now*.
- **`make` needs strictly newer.** Equal timestamps are "up to date". Guard the
  swap with `sleep 1`, or have the grader force the ordering explicitly — do not
  lean on sub-second filesystem resolution.
- **Prefer deterministic grading.** mtime comparisons are inherently racy. A
  recipe log (a marker file each recipe touches when it runs) or explicit sleeps +
  mtime tolerances make the grader reliable.

## Narrative thread (whole world)

Every mission builds a piece of the ship. Mission 03 does not add a piece — it
makes the shop stop wasting work on pieces that are already done. That habit,
"rebuild only what changed," is exactly what scales to the CMake arc: a real build
system exists because hand-building everything stops working once the ship gets
big.
