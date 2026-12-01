# Mission 02 -- The Many Work Orders
#
# check.sh -- the grade. Sourced when the player runs "gsh check". Returns 0
# when the dependency graph is wired so `make all` forges the combustion chamber,
# the fuel tank, and the burner and the propeller assembles them, non-zero
# otherwise.

_mission_check() {
  # The three parts the assembly target must build. The propeller is the
  # assembly of all three, so it is graded in the step below.
  local part out

  # 1. The fabricator must build the whole base rocket via `all`. With no
  #    `all:` rule seeded, this is where an unlinked Makefile dies.
  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The fabricator stopped without building the base rocket (make all failed)." >&2
    return 1
  fi

  # 2. Every part must be a real, runnable artifact. This is what proves the
  #    `all:` target really depends on each part -- a stale or hand-touched file
  #    (or a part the student forgot to wire up) fails here.
  for part in CombustionChamber FuelTank Burner
  do
    if [ ! -x "$GSH_HOME/$part" ]
    then
      echo "The dependency graph is incomplete: 'make all' built no '$part'." >&2
      return 1
    fi

    out="$("$GSH_HOME/$part" 2>/dev/null)"
    if [ -z "$out" ]
    then
      echo "'$part' exists but printed nothing when run." >&2
      return 1
    fi
  done

  # 3. The propeller must exist and really assemble the three parts. It is run
  #    from the bench (cd into $GSH_HOME) because it forges the base rocket by
  #    running the three parts in place. A hand-touched or empty propeller fails.
  if [ ! -x "$GSH_HOME/Propeller" ]
  then
    echo "The fabricator built no propeller (is it wired into \`all\`?)." >&2
    return 1
  fi

  out="$( cd "$GSH_HOME" && ./Propeller 2>/dev/null )"
  if [ -z "$out" ]
  then
    echo "The propeller ran but produced no base rocket." >&2
    return 1
  fi

  return 0
}

_mission_check
