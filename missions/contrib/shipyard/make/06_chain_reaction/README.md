# Mission 06 — Chain Reaction (STRETCH)

**Region:** The Workshop  ·  **Skill:** automatic dependency tracking  ·  **Tests:** 5

## Objective
Mission 05 made the build *abstract* — variables and a pattern rule mean new
parts just appear. But a pattern rule compiles each object from its source and
declares **no header prerequisites**. The bench is unchanged from mission 05 — the
same eight components and their headers (eight component headers, two
component-only headers `IgnitorConfig.h`, `InjectorConfig.h`, and one shared
`ShipPart.h`) — and the moment someone edits a header, `make` shrugs and says
"nothing to be done." Objects link stale. This mission closes the gap: make
**generates** the dependency list for you, so a header change ripples to every
dependent — a chain reaction instead of a silent stale build.

## Story beat
The ship is up and running, and now it gets *edited* — a patron asks for a tweak
to the shared mounting bracket that every component references. The fabricator
touches `ShipPart.h`, runs `make`, and the "new" ship still carries the old
bracket inside: `make` rebuilt nothing. "It said there was nothing to do," they
complain. The rules are correct; `make` simply doesn't know an object depends on
a header until you tell it — and with this many headers, doing it by hand is a
losing game. Let `g++` keep the ledger.

## Learning outcomes
- `-MMD -MP` teaches the compiler to emit a `.d` file listing every header an
  object actually includes.
- `-include *.d` pulls those ledgers in, so `make` knows real transitive
  dependencies without you typing them.
- The footgun it fixes: a header change that `make` otherwise ignores — the
  silent under-build. The scarier cousin of mission 03's source-change test.
- Why it scales: the `.d` files replace hand-written header prerequisites that
  you would otherwise miss as the project grows.

## Deliverable
A mission-05-style `Makefile` (variables + pattern rule) that also tracks
dependencies automatically — change a header and only the affected objects
rebuild, and the propeller comes out current.

## Validation (check.sh / test.sh)
- **Test 1 (core fix):** pattern-rule build, shared `ShipPart.h` included by
  every component, **no** dependency tracking. The grader builds, touches
  `ShipPart.h`, and asserts the propeller relinks — on the seeded sheet `make`
  reports "nothing to be done" (silent under-build), so the grade fails.
- **Test 2 (selective, ignitor):** touch `IgnitorConfig.h` (only
  `CombustionChamber` includes it) → only `CombustionChamber.o` rebuilds; the
  other seven components' objects are untouched.
- **Test 3 (selective, injector):** touch `InjectorConfig.h` (only `FuelTank`
  includes it) → only `FuelTank.o` rebuilds; the other seven untouched. This
  exercises the second component-only header, so the grade does not hinge on a
  single one.
- **Test 4 (broad):** touch the shared `ShipPart.h` → all eight objects rebuild
  and the propeller relinks. Proves the shared header is tracked across every
  part, not just one.
- **Test 5 (ledgers):** each part's `.d` ledger exists and lists `ShipPart.h`;
  drop the objects and ledgers, rebuild from cold, and the ship forges again with
  fresh ledgers. Proves the mechanism works from a clean slate.
- `test.sh` asserts both directions (the seeded sheet fails Test 1; the worked
  solution passes all five).

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — the same eight components as mission 05, all
  including the shared `ShipPart.h`, two of them also including their own
  component-only header (`IgnitorConfig.h`, `InjectorConfig.h`), plus a `Makefile`
  carrying
  mission 05's variables and pattern rule **without** any header prerequisites
  (the bug the student fixes). `rm -f` before writing.
- `check.sh`: five behavioural checks — touch the shared `ShipPart.h` relinks the
  ship; touching either component-only header (`IgnitorConfig.h`,
  `InjectorConfig.h`) rebuilds only its own part; the shared header rebuilds
  every dependent; and the `.d` ledgers are generated from cold (the grader never
  reads the sheet). `test.sh`: self-verify.
- `clean.sh`: remove artifacts.
- `auto.sh`: development aid — auto-completes by adding `-MMD -MP` +
  `-include *.d`, builds, and grades via `gsh check`. Not part of the student
  play path; not shipped in the distribution archives.

## Decisions (resolved)
- **Shared header = the base class, header-only.** `ShipPart.h` stays as the
  `ShipPart` base interface from mission 05 (the "shared mounting interface").
  It is **header-only** — no `ShipPart.cxx`; the class is all-virtual, so there
  is nothing to compile or link. Keep it that way: the example is enough, and a
  source file would just add to the "doubled the file count" burden the student
  already carries. Because every component inherits `ShipPart` — including any
  new part a grader drops in — editing this single header ripples to all of
  them, which is exactly the chain reaction this mission makes `make` aware of.
  (Not a plain `ShipConfig.h`.)
- **Seed.** The same eight components as mission 05 inherit `ShipPart.h`; two of
  them also pull in a component-only header (e.g. `CombustionChamber.h` includes
  `IgnitorConfig.h`, `FuelTank.h` includes `InjectorConfig.h`, and only those two
  do). Two levers
  for the rebuild tests: the shared base (touch it → every dependent rebuilds)
  and the component-only headers (touch one → just its component rebuilds).
- **Tests: 5, small.** Each case tests one property (see Validation above).
