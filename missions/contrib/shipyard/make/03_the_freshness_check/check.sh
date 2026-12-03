# Mission 03 -- The Freshness Check
#
# check.sh -- the grade. Sourced when the player runs "gsh check". Returns 0 when
# the Makefile declares correct prerequisites (make is lazy and tracks changes),
# non-zero otherwise.
#
# The grade is deterministic and does not lean on sub-second timestamps: freshness
# relationships are forced explicitly (a `sleep 1` plus a `touch` make a source
# strictly newer than its object; a `sleep 1` plus a `cp` make a swap strictly
# newer than the object it replaces), and a rebuild is detected by comparing an
# artifact's mtime before and after the build. A recipe marker could be used too,
# but the student authors the Makefile, so the grader cannot rely on one.
#
# No helper functions are defined here -- mission_source diffs the environment in
# debug mode, so nothing must leak out of _mission_check.

_mission_check() {
  local home="$GSH_HOME"
  local cb0 tk0 bn0 pr0 cb1 tk1 bn1 pr1 cb2 tk2 bn2 pr2
  local out_before out_after ran

  # 0. The fabricator must build the propeller from the student's Makefile. A
  #    Makefile that does not compile or link dies here.
  if ! make -C "$home" all >/dev/null 2>&1
  then
    echo "The fabricator failed to build the propeller from your Makefile." >&2
    return 1
  fi

  # [Test 2a] Laziness: with nothing changed, a second build does no work.
  # Nothing is stale, so make must not touch any artifact.
  cb0=$(stat -c %Y "$home/CombustionChamber.o" 2>/dev/null); cb0=${cb0:-0}
  tk0=$(stat -c %Y "$home/FuelTank.o" 2>/dev/null); tk0=${tk0:-0}
  bn0=$(stat -c %Y "$home/Burner.o" 2>/dev/null); bn0=${bn0:-0}
  pr0=$(stat -c %Y "$home/Propeller" 2>/dev/null); pr0=${pr0:-0}
  make -C "$home" all >/dev/null 2>&1
  cb1=$(stat -c %Y "$home/CombustionChamber.o" 2>/dev/null); cb1=${cb1:-0}
  tk1=$(stat -c %Y "$home/FuelTank.o" 2>/dev/null); tk1=${tk1:-0}
  bn1=$(stat -c %Y "$home/Burner.o" 2>/dev/null); bn1=${bn1:-0}
  pr1=$(stat -c %Y "$home/Propeller" 2>/dev/null); pr1=${pr1:-0}
  if [ "$cb1" -gt "$cb0" ] || [ "$tk1" -gt "$tk0" ] \
     || [ "$bn1" -gt "$bn0" ] || [ "$pr1" -gt "$pr0" ]
  then
    echo "The fabricator is not lazy: it rebuilt something even though nothing changed." >&2
    return 1
  fi

  # [Test 1] Prerequisites are what make uses to be lazy. Force the combustion
  # chamber's source to be strictly newer than its object. A correct rule rebuilds
  # the object -- and therefore the propeller that links it; a prerequisite-less
  # rule ignores the change entirely and the propeller is left stale. This is the
  # broken rule the student has to fix.
  sleep 1
  touch "$home/CombustionChamber.cxx"
  pr0=$(stat -c %Y "$home/Propeller" 2>/dev/null); pr0=${pr0:-0}
  cb0=$(stat -c %Y "$home/CombustionChamber.o" 2>/dev/null); cb0=${cb0:-0}
  make -C "$home" all >/dev/null 2>&1
  cb1=$(stat -c %Y "$home/CombustionChamber.o" 2>/dev/null); cb1=${cb1:-0}
  pr1=$(stat -c %Y "$home/Propeller" 2>/dev/null); pr1=${pr1:-0}
  if [ "$cb1" -le "$cb0" ] || [ "$pr1" -le "$pr0" ]
  then
    echo "The combustion chamber rule has no prerequisites, so make cannot tell when its source changes: the chamber object and the propeller were not rebuilt. Add CombustionChamber.cxx and CombustionChamber.h as prerequisites of CombustionChamber.o." >&2
    return 1
  fi

  # [Test 2b] Precise incremental rebuild. Swapping one component must rebuild
  # only that component and what depends on it; the other components keep their
  # timestamps, and the propeller shows the change. The part that arrives new on
  # the bench is the combustion chamber -- that is the whole point of this mission.
  cb2=$(stat -c %Y "$home/CombustionChamber.o" 2>/dev/null); cb2=${cb2:-0}
  tk2=$(stat -c %Y "$home/FuelTank.o" 2>/dev/null); tk2=${tk2:-0}
  bn2=$(stat -c %Y "$home/Burner.o" 2>/dev/null); bn2=${bn2:-0}
  pr2=$(stat -c %Y "$home/Propeller" 2>/dev/null); pr2=${pr2:-0}
  out_before=$(cd "$home" && ./Propeller 2>/dev/null)
  sleep 1
  cp "$home/CombustionChamber_new.cxx" "$home/CombustionChamber.cxx"
  make -C "$home" all >/dev/null 2>&1
  out_after=$(cd "$home" && ./Propeller 2>/dev/null)
  if [ "$(stat -c %Y "$home/CombustionChamber.o" 2>/dev/null)" -le "$cb2" ] \
     || [ "$(stat -c %Y "$home/Propeller" 2>/dev/null)" -le "$pr2" ]
  then
    echo "The combustion chamber did not rebuild after its source changed; add CombustionChamber.cxx and CombustionChamber.h as prerequisites of CombustionChamber.o." >&2
    return 1
  fi
  if [ "$(stat -c %Y "$home/FuelTank.o" 2>/dev/null)" -ne "$tk2" ] \
     || [ "$(stat -c %Y "$home/Burner.o" 2>/dev/null)" -ne "$bn2" ]
  then
    echo "Swapping the combustion chamber rebuilt more than it should: only the chamber object and the propeller should rebuild, while the fuel-tank and burner objects keep their timestamps." >&2
    return 1
  fi
  if [ "$out_before" = "$out_after" ]
  then
    echo "Swapping the updated combustion chamber changed nothing in the propeller; the rebuild had no effect." >&2
    return 1
  fi

  # [Test 3] A missing artifact always rebuilds, regardless of timestamps.
  rm -f "$home/Propeller"
  if ! make -C "$home" all >/dev/null 2>&1
  then
    echo "Rebuilding after deleting the propeller failed." >&2
    return 1
  fi
  if [ ! -x "$home/Propeller" ]
  then
    echo "The propeller was not recreated." >&2
    return 1
  fi
  ran=$(cd "$home" && ./Propeller 2>/dev/null)
  if [ -z "$ran" ]
  then
    echo "The rebuilt propeller ran but produced no output." >&2
    return 1
  fi

  return 0
}

_mission_check
