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
- **Test 1 (fail):** pattern-rule build, shared `ShipPart.h` included by
  several components, **no** dependency tracking. Grader touches `ShipPart.h`;
  `make` reports the propeller "up to date" — silent under-build, stale objects.
  Grader fails.
- **Test 2 (pass, core fix):** add `-MMD -MP` to `CXXFLAGS` and `-include *.d`.
  Touching `ShipPart.h` relinks the propeller. Grader passes.
- **Test 3 (pass, selective):** touch a component-only header → only that
  component's object rebuilds; the other objects are untouched (mtime unchanged).
- **Test 4 (pass, broad):** touch the shared `ShipPart.h` → every dependent
  object rebuilds (count them). Proves the shared header is tracked across all
  parts, not just one.
- **Test 5 (pass, ledgers):** the `.d` files are actually generated and list
  `ShipPart.h`, and a first build with no `.d` present still builds the whole
  ship and then writes them. Proves the mechanism works from cold.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — the same eight components as mission 05, all
  including the shared `ShipPart.h`, two of them also including their own
  component-only header (`IgnitorConfig.h`, `InjectorConfig.h`), plus a `Makefile`
  carrying
  mission 05's variables and pattern rule **without** any header prerequisites
  (the bug the student fixes). `rm -f` before writing.
- `check.sh`: seed a build, touch the shared header, and assert dependents
  rebuild; then — after the student's fix — assert a component-only header
  rebuilds only its component. `test.sh`: self-verify.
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
