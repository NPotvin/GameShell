# Mission 04 — The Scrapping Rule

**Region:** The Workshop  ·  **Skill:** `.PHONY` targets and `clean`  ·  **Tests:** 3

## Objective
A shop that only builds is half a shop. The student adds **phony meta-targets**
— `clean` to clear the floor and `all` as the aggregate entry point — and learns
why a target whose name clashes with a real file silently stops working. This
mission is not about building a new part of the ship; it is about **keeping the
workshop organized** — a canonical "build everything" target and a reliable way to
clear the scrap without a new component.

## Story beat
The Workshop builds parts, and parts pile up. Before the yard can trust its own
bench, it has to keep it organized: one reliable "build everything" target so nobody
has to remember the right command, and a `clean` that actually clears the floor
instead of pretending to. But the floor-clearing rule has a trap: if you name a
target after a file that exists, Make thinks the work is already done.

## Learning outcomes
- `.PHONY: clean all` declares targets that are **never real files** — both
  `clean` and `all` are meta-targets, so both must be listed.
- `clean` removes build artifacts and must work even when nothing was built.
- `all` is the default, aggregate entry point: it is a meta-target too, never a
  file on disk, and belongs in `.PHONY` alongside `clean`.
- A rule named `app` silently breaks if a file called `app` exists.
- Order of operations: clean must be robust and re-runnable.

## Deliverable
- A `Makefile` with a correct `.PHONY` declaration covering **both** `clean` and
  `all`, and a `clean` rule that reliably removes artifacts.

## Validation (check.sh / test.sh)
The grade is behavioural: `check.sh` never reads the Makefile. It provokes the
footguns the mission is about — the seed (and the grader itself) drops a stale
file named `clean` and a stale file named `all`, each strictly newer than the
artifacts, so the name clash is live no matter what the student did.

- **Test 1 — the `clean` footgun (strict):** a fresh stale file named `clean`
  sits on the bench. `make clean` must remove the propeller **and every object
  file**. With `.PHONY: clean` the recipe runs and clears the floor; without it
  make treats the existing `clean` file as the target, decides the target is
  up-to-date, and runs nothing — the artifacts survive, and the grader fails.
  (This is the real footgun: a rule that shares its name with a real file, and
  has no prerequisites, is skipped the moment a file of that name exists.)
- **Test 2 — `clean` is re-runnable:** `make clean` runs a second time and must
  not error — robust with `rm -f`, and always running because it is `.PHONY`.
- **Test 3 — `all` works as the aggregate entry point:** the floor is cleared
  and a stray file named `all` is on the bench. `make all` must rebuild the whole
  propeller from the sources, from scratch. `all` is declared `.PHONY` so it
  always works as the entry point regardless of any real file named after it.
- `test.sh` asserts both directions (fails without a solution, passes with one).

> Note on `all`: an aggregation target `all: Propeller` has no prerequisites, so
> make always runs it and a stray `all` file cannot stop a rebuild. The `all`
> footgun therefore lives in *forgetting to declare `all` `.PHONY` at all* (a
> stray file of that name then masquerading as the target). Test 3 verifies `all`
> stays a usable entry point; the `.PHONY: clean all` declaration is what the
> mission asks for, tested via the strict `clean` footgun in Test 1.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerates the bench on every (re-)start. Reuses the mission-03
  propeller build as the seeded `Makefile` (so `all: Propeller`, with `Propeller`
  linking the same components) but **without** `.PHONY`, then drops two stale
  files after the baseline `make all` — so they are strictly newer than the
  artifacts and the footgun is guaranteed live: a file named `clean`, and a file
  named `all` that is deliberately a long, self-deprecating text essay (~1000
  words on its own uselessness), so any student who opens it knows immediately it
  belongs in the scrap heap.
- `check.sh`: create same-named files, run `make clean` (and `make all`), assert
  the recipes still run — i.e. the student has declared `.PHONY: clean all`.
- `test.sh`: self-verify.
- `clean.sh`: restore pristine seed.
- `auto.sh`: development aid — auto-completes the mission by writing the
  worked reference `Makefile`, builds, and grades via `gsh check`. Not part
  of the student play path; not shipped in the distribution archives.

## Decided (resolve before coding)
- **Both `clean` and `all` are phony meta-targets.** The student declares
  `.PHONY: clean all`. `clean` is the story hero (clearing the floor); `all` is
  taught the same way — it is never a real file, so it belongs in `.PHONY` too.
  goal.txt documents `all` as a meta-target explicitly.
- **`all` reuses the mission-03 propeller** (`all: Propeller`), not a new part.
  Mission 04 is about workshop organization, so the build graph is carried over and
  the only change the student makes is declaring `.PHONY: clean all`.
- **The trap files are named after the targets.** The seed drops a stale `clean`
  file and a stale `all` file — each matching its target — so the collision
  footgun is live for both. The `all` file is not a build artifact: it is a long,
  self-deprecating text essay (~1000 words on its own uselessness), so a student
  who opens it immediately knows it belongs in the scrap heap. No clever filename;
  the collision with the target name is the whole point.
