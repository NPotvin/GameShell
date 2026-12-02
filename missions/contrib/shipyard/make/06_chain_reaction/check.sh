# Mission 06 -- The Chain Reaction
#
# check.sh -- the grader. Sourced by the fabricator (gsh check) inside the
# mission's DEBUG context. It grades behaviour, not text: it never reads the
# instruction sheet. It provokes the fabricator -- edits the shared header and the
# two component-only headers, and rebuilds from cold -- and inspects what rebuilds.
#
# It returns 0 when the sheet tracks dependencies automatically (-MMD -MP and
# -include *.d), so a header change ripples to every dependent, and non-zero
# otherwise (a header change makes make say "nothing to be done"). The seeded
# sheet fails Test 1 (and every test after it); the worked solution passes all of
# them.

_mission_check() {
  local home="$GSH_HOME"

  # The eight ship parts. The entry program (Propeller.cxx) is not a component:
  # it is the single main() that links them, and it has no object of its own.
  local parts="CombustionChamber FuelTank Burner NoseCone Fins Booster LandingLegs Cockpit"

  # Baseline of per-component object mtimes, for the before/after comparisons.
  local before_log="$home/.before_log"

  # Echo a message, drop the grader's baseline ledger, and abort the grade.
  # Defined on the global scope (no dependency on the locals above) so it works
  # under both sh and bash.
  die() { echo "$1" >&2; rm -f -- "$before_log"; }

  # ---- reset grader artifacts from any prior run (idempotency) ----
  rm -f -- "$home"/*.o "$home"/*.d "$home/SpecSheet" "$before_log"

  # ---- Test 1 (core fix, fails on the seeded sheet): editing the shared header
  # must relink the ship. ----
  # Build a clean baseline, record the ship's mtime, touch the shared header,
  # rebuild. Without dependency tracking make does not know the objects depend on
  # the header, so it rebuilds nothing and the ship is left stale -- the silent
  # under-build this mission exists to kill.
  if ! make -C "$home" all >/dev/null 2>&1
  then
    die "The fabricator failed to build the ship from the sheet."
    return 1
  fi
  local ship0
  ship0="$(stat -c %Y "$home/SpecSheet")"

  sleep 1
  touch "$home/ShipPart.h"
  if ! make -C "$home" all >/dev/null 2>&1
  then
    die "The rebuild after editing the shared header failed."
    return 1
  fi
  if [ "$(stat -c %Y "$home/SpecSheet")" -le "$ship0" ]
  then
    die "Editing the shared header (ShipPart.h) did not rebuild the ship: make does not know the objects depend on the header it includes. Teach make to track dependencies automatically (-MMD -MP and -include *.d), so a header change ripples to every dependent instead of being silently ignored."
    return 1
  fi

  # ---- Test 2 (selective, ignitor): IgnitorConfig.h rebuilds only CombustionChamber ----
  # Record every component object's mtime, touch IgnitorConfig.h (only the
  # combustion chamber includes it), rebuild. Only CombustionChamber.o may rebuild;
  # the other seven components' objects stay untouched.
  make -C "$home" all >/dev/null 2>&1
  : > "$before_log"
  for p in $parts
  do
    stat -c %Y "$home/$p.o" >> "$before_log"
  done

  sleep 1
  touch "$home/IgnitorConfig.h"
  make -C "$home" all >/dev/null 2>&1

  local i now_m before_m
  i=0
  for p in $parts
  do
    i=$((i + 1))
    now_m="$(stat -c %Y "$home/$p.o")"
    before_m="$(sed -n "${i}p" "$before_log")"
    if [ "$p" = "CombustionChamber" ]
    then
      # The only part that includes IgnitorConfig.h: it must rebuild.
      if [ "$now_m" -le "$before_m" ]
      then
        die "Editing IgnitorConfig.h did not rebuild CombustionChamber.o: the object does not track the header it includes."
        return 1
      fi
    elif [ "$now_m" -ne "$before_m" ]
    then
      # None of the other parts include IgnitorConfig.h: none of them may rebuild.
      die "Editing IgnitorConfig.h rebuilt $p.o, which does not include it: the tracked dependency is too broad. The ledgers must record the headers each object actually includes."
      return 1
    fi
  done

  # ---- Test 3 (selective, injector): InjectorConfig.h rebuilds only FuelTank ----
  # Record every component object's mtime, touch InjectorConfig.h (only the fuel
  # tank includes it), rebuild. Only FuelTank.o may rebuild; the other seven stay
  # untouched. This exercises the second component-only header, so the grade does
  # not hinge on a single one.
  make -C "$home" all >/dev/null 2>&1
  : > "$before_log"
  for p in $parts
  do
    stat -c %Y "$home/$p.o" >> "$before_log"
  done

  sleep 1
  touch "$home/InjectorConfig.h"
  make -C "$home" all >/dev/null 2>&1

  i=0
  for p in $parts
  do
    i=$((i + 1))
    now_m="$(stat -c %Y "$home/$p.o")"
    before_m="$(sed -n "${i}p" "$before_log")"
    if [ "$p" = "FuelTank" ]
    then
      # The only part that includes InjectorConfig.h: it must rebuild.
      if [ "$now_m" -le "$before_m" ]
      then
        die "Editing InjectorConfig.h did not rebuild FuelTank.o: the object does not track the header it includes."
        return 1
      fi
    elif [ "$now_m" -ne "$before_m" ]
    then
      # None of the other parts include InjectorConfig.h: none of them may rebuild.
      die "Editing InjectorConfig.h rebuilt $p.o, which does not include it: the tracked dependency is too broad."
      return 1
    fi
  done

  # ---- Test 4 (broad rebuild): the shared header rebuilds every dependent ----
  # Record every component object, touch the shared header, rebuild. Every component
  # depends on ShipPart.h, so all eight objects rebuild and the ship relinks. This
  # proves the shared interface is tracked across all parts, not just one.
  make -C "$home" all >/dev/null 2>&1
  : > "$before_log"
  for p in $parts
  do
    stat -c %Y "$home/$p.o" >> "$before_log"
  done
  local ship4_0
  ship4_0="$(stat -c %Y "$home/SpecSheet")"

  sleep 1
  touch "$home/ShipPart.h"
  make -C "$home" all >/dev/null 2>&1

  local rebuilt
  rebuilt=0
  i=0
  for p in $parts
  do
    i=$((i + 1))
    now_m="$(stat -c %Y "$home/$p.o")"
    before_m="$(sed -n "${i}p" "$before_log")"
    if [ "$now_m" -le "$before_m" ]
    then
      die "Editing the shared header (ShipPart.h) did not rebuild $p.o: the shared interface is not tracked for every part."
      return 1
    fi
    rebuilt=$((rebuilt + 1))
  done
  if [ "$rebuilt" -ne 8 ]
  then
    die "Editing the shared header rebuilt $rebuilt of 8 parts, not all of them."
    return 1
  fi
  if [ "$(stat -c %Y "$home/SpecSheet")" -le "$ship4_0" ]
  then
    die "The shared header changed but the ship was not relinked (the entry program must depend on the rebuilt parts)."
    return 1
  fi

  # ---- Test 5 (the ledgers are real): present, name the shared header, regenerate from cold ----
  # A normal build writes a .d for each part, each listing the shared header.
  for p in $parts
  do
    if [ ! -f "$home/$p.d" ]
    then
      die "The fabricator did not write a dependency ledger for $p ($p.d is missing)."
      return 1
    fi
    if ! grep -q "ShipPart.h" "$home/$p.d"
    then
      die "$p.d does not list the shared header (ShipPart.h): the ledger does not record the dependency that matters."
      return 1
    fi
  done

  # Drop the objects and the ledgers, then rebuild from cold. make must still forge
  # the whole ship AND write a .d for each part, each listing the shared header.
  # This proves the mechanism works from a clean slate, not that a ledger was lying
  # around.
  rm -f -- "$home"/*.o "$home"/*.d "$home/SpecSheet" "$before_log"
  if ! make -C "$home" all >/dev/null 2>&1
  then
    die "A cold rebuild (no objects or ledgers present) failed to build the ship."
    return 1
  fi
  if [ ! -x "$home/SpecSheet" ] || [ -z "$(cd "$home" && ./SpecSheet 2>/dev/null)" ]
  then
    die "The cold build produced no running ship."
    return 1
  fi
  for p in $parts
  do
    if [ ! -f "$home/$p.d" ] || ! grep -q "ShipPart.h" "$home/$p.d"
    then
      die "The cold build did not regenerate a ledger listing the shared header for $p ($p.d is missing or empty)."
      return 1
    fi
  done

  # ---- clean up grader artifacts for the next run ----
  rm -f -- "$home"/*.o "$home"/*.d "$home/SpecSheet" "$before_log"
  return 0
}

_mission_check
