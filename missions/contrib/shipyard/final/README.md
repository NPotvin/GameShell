# The Launch & Final Assembly — region plan

**Theme:** where everything comes together. This is the end of the line:
assemble the full starship built across the Workshop, the Rig, and the Fabrication
Bay, and launch it.

Currently **not indexed** in the top-level index and **not implemented**. Both
missions here are design notes; build them last, as a capstone sequence.

## Missions

- `final/00_launch_the_starship` — the capstone: assemble the ship (the
  multi-directory CMake project, the namespaced-library weld (missions 04–05),
  the build standard, the packaging, and the tests) and "launch" it.

`cmake/07_the_shake_test` is a **Fabrication Bay** teaching step (CTest), not a
final-region mission — it belongs at the end of the Fabrication Bay arc, where it
was always meant to sit.

Wiring `final/` back into the top-level index is part of finishing this region.
