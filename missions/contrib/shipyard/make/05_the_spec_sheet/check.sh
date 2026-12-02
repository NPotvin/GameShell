# Mission 05 -- The Spec Sheet
#
# check.sh -- the grader. Sourced by the fabricator (gsh check) inside the
# mission's DEBUG context. It grades behaviour, not text: it never reads the
# instruction sheet. It provokes the fabricator and inspects the artifacts it
# produces -- building a part the sheet has never seen, forcing a different
# toolchain, and checking incremental rebuilds.
#
# It returns 0 when the sheet is a variables + pattern-rule sheet that builds the
# whole ship with zero edits, and non-zero otherwise.

_mission_check() {
  local home="$GSH_HOME"
  local real_gxx

  # ---- reset grader artifacts from any prior run (idempotency) ----
  # A part the grader drops in, the toolchain wrapper, and the build outputs.
  rm -f -- "$home/Wing.cxx" "$home/Wing.h" "$home/Wing.o" "$home/marker" "$home/gxxwrap"

  # ---- Test 1: the sheet builds the whole ship from the provided sources ----
  rm -f -- "$home"/*.o "$home/Propeller"   # force a clean baseline build
  if ! make -C "$home" all >/dev/null 2>&1
  then
    echo "The fabricator failed to build the ship from the sheet." >&2
    return 1
  fi
  if [ ! -x "$home/Propeller" ]
  then
    echo "The sheet built no ship (no Propeller)." >&2
    return 1
  fi
  if [ -z "$(cd "$home" && ./Propeller 2>/dev/null)" ]
  then
    echo "The ship ran but produced no output." >&2
    return 1
  fi

  # ---- Test 2: a pattern rule + a variable object list auto-builds a new part ----
  # The patron's crate adds a part (Wing) the sheet has never heard of. A pattern
  # rule (%.o: %.cxx) plus a variable-derived object list compiles and links it
  # with no edit; hand-written per-file rules do not.
  cat > "$home/Wing.h" <<'EOF'
#ifndef SHIPYARD_WING_H
#define SHIPYARD_WING_H

#include "ShipPart.h"

class Wing : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_WING_H
EOF
  cat > "$home/Wing.cxx" <<'EOF'
#include "Wing.h"

std::string Wing::str() const
{
    return "    [ ~ WING ~ ]    ";
}
EOF

  rm -f -- "$home/Propeller"              # force a relink so the new object matters
  if ! make -C "$home" all >/dev/null 2>&1
  then
    echo "A part from the crate (Wing) was not built: the sheet only knows the parts already on the bench. Use a pattern rule (%.o: %.cxx) so any part is built." >&2
    return 1
  fi
  if [ ! -x "$home/Propeller" ]
  then
    echo "The new part compiled but was not wired into the ship (is it in the link?). Derive the object list from the sources with a variable, not a hand-written link line." >&2
    return 1
  fi
  # link proof (nm-free): delete the new object; the fabricator must rebuild it
  # AND relink the ship, which proves the entry program depends on it. A pattern
  # rule alone would rebuild the object, but a hand-written link line would leave
  # the ship unrelinked -- so both the rebuild and the relink are required.
  local relink0
  relink0="$(stat -c %Y "$home/Propeller")"
  sleep 1
  rm -f -- "$home/Wing.o"
  if ! make -C "$home" all >/dev/null 2>&1 || [ ! -f "$home/Wing.o" ]
  then
    echo "The sheet has no pattern rule: deleting the crate part's object was not rebuilt (use %.o: %.cxx)." >&2
    return 1
  fi
  if [ "$(stat -c %Y "$home/Propeller")" -le "$relink0" ]
  then
    echo "The crate part was compiled but not linked into the ship: derive the object list from the sources so the entry relinks every part, instead of a hand-written link line." >&2
    return 1
  fi

  # ---- Test 3: the compiler is a variable (reconfigurable) ----
  # Force a clean rebuild with a compiler wrapper. If the recipes use $(CXX), the
  # wrapper runs and stamps a marker; a hard-coded 'g++' never calls it.
  rm -f -- "$home"/*.o "$home/Propeller" "$home/marker"
  real_gxx="$(command -v g++)"
  {
    printf '#!/bin/sh\n'
    printf 'echo RAN >> "%s/marker"\n' "$home"
    printf 'exec "%s" "$@"\n' "$real_gxx"
  } > "$home/gxxwrap"
  chmod +x "$home/gxxwrap"

  if ! make -C "$home" all CXX="$home/gxxwrap" CC="$home/gxxwrap" >/dev/null 2>&1
  then
    echo "Rebuilding with a different toolchain failed." >&2
    rm -f -- "$home/gxxwrap"
    return 1
  fi
  if [ ! -f "$home/marker" ]
  then
    echo "The compiler is hard-coded: overriding the compiler variable changed nothing. Use a variable (CXX) so the toolchain can be reconfigured." >&2
    rm -f -- "$home/gxxwrap" "$home/marker"
    return 1
  fi

  # ---- Test 4: incremental rebuild survives the abstraction ----
  # A freshly built bench: touching one source rebuilds only that part and the
  # ship, leaving the untouched parts' objects' timestamps intact.
  make -C "$home" all >/dev/null 2>&1
  local nose0 fts0 c0 t0 b0 l0 cp0 p0
  nose0="$(stat -c %Y "$home/NoseCone.o")"
  fts0="$(stat -c %Y "$home/Fins.o")"
  c0="$(stat -c %Y "$home/CombustionChamber.o")"
  t0="$(stat -c %Y "$home/FuelTank.o")"
  b0="$(stat -c %Y "$home/Burner.o")"
  l0="$(stat -c %Y "$home/LandingLegs.o")"
  cp0="$(stat -c %Y "$home/Cockpit.o")"
  p0="$(stat -c %Y "$home/Propeller")"

  sleep 1
  touch "$home/NoseCone.cxx"               # simulate an edit to one part
  make -C "$home" all >/dev/null 2>&1

  local nose1 fts1 c1 t1 b1 l1 cp1 p1
  nose1="$(stat -c %Y "$home/NoseCone.o")"
  fts1="$(stat -c %Y "$home/Fins.o")"
  c1="$(stat -c %Y "$home/CombustionChamber.o")"
  t1="$(stat -c %Y "$home/FuelTank.o")"
  b1="$(stat -c %Y "$home/Burner.o")"
  l1="$(stat -c %Y "$home/LandingLegs.o")"
  cp1="$(stat -c %Y "$home/Cockpit.o")"
  p1="$(stat -c %Y "$home/Propeller")"

  if [ "$nose1" -le "$nose0" ]
  then
    echo "The sheet did not rebuild the part you changed (NoseCone.o). The object rules must depend on their sources (%.o: %.cxx)." >&2
    return 1
  fi
  if [ "$fts1" -ne "$fts0" ] || [ "$c1" -ne "$c0" ] || [ "$t1" -ne "$t0" ] \
     || [ "$b1" -ne "$b0" ] || [ "$l1" -ne "$l0" ] || [ "$cp1" -ne "$cp0" ]
  then
    echo "The sheet rebuilt parts you did not touch. The object rule must take only its own source as a prerequisite (%.o: %.cxx)." >&2
    return 1
  fi
  if [ "$p1" -le "$p0" ]
  then
    echo "The ship was not relinked after the edit (the entry program must depend on the objects)." >&2
    return 1
  fi

  # ---- clean up grader artifacts for the next run ----
  rm -f -- "$home/Wing.cxx" "$home/Wing.h" "$home/Wing.o" \
           "$home/gxxwrap" "$home/marker"
  return 0
}

_mission_check
