# Mission 01 -- The Work Order
#
# init.sh: seeds the dynamic C++ component sources and the Makefile scaffold.
# This file is sourced on every (re-)start of the mission, so the student always
# starts from a clean, freshly-seeded set of parts. All logic lives in a
# subshell function so nothing leaks into the surrounding shell.

_mission_init() {
  # --- shared, deduplicated C++ sources ---
  # Components are copied from the common bench instead of generated here, so every
  # mission that ships a part uses byte-identical source. _shipyard_sfile copies a
  # file from the bench (one level up, in sources/) to its original path.
  _shipyard_src="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../sources" && pwd)"
  _shipyard_sfile() {  # _shipyard_sfile <common-relative-path> "<original-dst-path>"
      local _sy_rel="$2"
      mkdir -p "$(dirname "$_sy_rel")"
      cp -f "$_shipyard_src/$1" "$_sy_rel"
  }
  # The fabrication line needs a C++ compiler. If it is missing, cancel the
  # mission with a helpful message: a non-zero return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication line needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  # Safety: never touch any file unless GSH_HOME is set and non-empty. Never
  # rm a bare or unexpanded variable -- this is the lesson from the earlier
  # catastrophe. The paths below are explicit and unique to this mission.
  if [ -z "$GSH_HOME" ]
  then
    echo "Mission bootstrap failed: GSH_HOME is not set." >&2
    return 1
  fi

  local header="$GSH_HOME/CombustionChamber.h"
  local source="$GSH_HOME/CombustionChamber.cxx"
  local program="$GSH_HOME/main.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$header" "$source" "$program" "$makefile"

  # ---- the combustion chamber component: header ----
  _shipyard_sfile standalone/CombustionChamber.h "$header"

  # ---- the combustion chamber component: implementation ----
  _shipyard_sfile standalone/CombustionChamber.cxx "$source"

  # ---- the entry point that prints the component ----
  _shipyard_sfile standalone/main.cxx "$program"

  # ---- the fabricator's instruction sheet (the student writes the rule) ----
  # The student writes the single rule. We hand them only the one command they
  # cannot remember by heart -- the build syntax -- and leave the rule structure
  # (and the prerequisites) to them; goal.txt explains the rest.
  {
    printf '# The fabricator (make) reads this sheet as rules; goal.txt says what a rule is.\n'
    printf '#\n'
    printf '# The one command you need -- the command that turns the bench parts into\n'
    printf '# the CombustionChamber artifact. Type it by hand to see it work:\n'
    printf '#\n'
    printf '#     g++ -std=c++17 -o CombustionChamber main.cxx CombustionChamber.cxx\n'
    printf '#\n'
    printf '# Make it a rule: a line naming CombustionChamber as the target, then that\n'
    printf '# command as the recipe (indented with a real TAB). "make" builds the first rule.\n'
  } > "$makefile"

  return 0
}

_mission_init
