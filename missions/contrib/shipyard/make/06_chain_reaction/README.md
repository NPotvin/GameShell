# Mission 06 — Chain Reaction (STRETCH)

**Region:** The Workshop  ·  **Skill:** automatic dependency tracking  ·  **Tests:** 3

## Objective
Mission 05 made the build *abstract* — variables and a pattern rule mean new
parts just appear. But a pattern rule compiles each object from its source and
declares **no header prerequisites**. Ten components, ten headers, one shared
`ShipPart.h`, and the moment someone edits that header, `make` shrugs and says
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
- **Test 2 (pass):** add `-MMD -MP` to `CXXFLAGS` and `-include *.d`. Touching
  `ShipPart.h` now rebuilds every dependent and the propeller comes out current.
  Grader passes.
- **Test 3 (pass):** selective correctness. Touching a component-only header
  rebuilds only that component; touching the shared header rebuilds all
  dependents. Proves the generated `.d` files are precise, not a blanket rebuild.
- `test.sh` asserts both directions.

## Implementation plan
- `static.sh`: creates the world directory only.
- `init.sh`: regenerate the bench — seed several components, all including a
  shared `ShipPart.h`, plus a `Makefile` carrying mission 05's variables and
  pattern rule **without** any header prerequisites (the bug the student fixes).
  `rm -f` before writing.
- `check.sh`: seed a build, touch the shared header, and assert dependents
  rebuild; then — after the student's fix — assert a component-only header
  rebuilds only its component. `test.sh`: self-verify.
- `clean.sh`: remove artifacts.
- `auto.sh`: development aid — auto-completes by adding `-MMD -MP` +
  `-include *.d`, builds, and grades via `gsh check`. Not part of the student
  play path; not shipped in the distribution archives.

## Open questions for Nick
- Seed size: how many components share `ShipPart.h`, and how many have
  component-only headers (for Test 3's selective-rebuild check)?
- Is the shared header a base `Part` class (OOP) or a plain config header
  (`ShipConfig.h`)? A base class reads better with the "chain reaction" framing.
- Tests stay at 3, or does Test 3 deserve its own fourth?
