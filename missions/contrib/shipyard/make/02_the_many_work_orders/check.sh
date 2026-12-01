# Mission 02 -- The Many Work Orders
#
# check.sh -- the grade. Sourced when the player runs "gsh check". Returns 0
# when the dependency graph is wired so `make all` compiles the combustion
# chamber, the fuel tank, and the burner and links the propeller from them,
# non-zero otherwise.

_mission_check() {
  local out

  # 1. The fabricator must build the whole base rocket via `all`. With no
  #    `all:` rule seeded, this is where an unlinked Makefile dies.
  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The fabricator stopped without building the base rocket (make all failed)." >&2
    return 1
  fi

  # 2. The propeller must be a real, runnable artifact -- the single program
  #    this mission produces. A missing `all:` target (or a propeller that does
  #    not depend on the three components, so it will not link) fails here.
  if [ ! -x "$GSH_HOME/Propeller" ]
  then
    echo "The fabricator built no propeller (is it wired into \`all\`?)." >&2
    return 1
  fi

  # 3. The propeller must really assemble the three components into a base
  #    rocket. It is run from the bench (cd into $GSH_HOME). A hand-touched or
  #    empty propeller fails.
  out="$( cd "$GSH_HOME" && ./Propeller 2>/dev/null )"
  if [ -z "$out" ]
  then
    echo "The propeller ran but produced no base rocket." >&2
    return 1
  fi

  return 0
}

_mission_check
