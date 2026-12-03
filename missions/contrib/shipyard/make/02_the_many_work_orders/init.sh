# Mission 02 -- The Many Work Orders
#
# init.sh: seeds the dynamic content. Everything on the bench this time -- the
# combustion chamber from Mission 01, the new fuel tank and burner components
# (their headers and sources), and the propeller's assembly code -- is
# *provided*. The student's only deliverable is the Makefile: the instruction
# sheet that tells make how to compile each component and link them together.
# This file is sourced on every (re-)start, so the bench is always freshly set
# up. All logic lives in a subshell function so nothing leaks.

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

  # Safety: never touch any file unless GSH_HOME is set and non-empty. Never rm
  # a bare or unexpanded variable -- this is the lesson from the earlier
  # catastrophe. The paths below are explicit and unique to this mission.
  if [ -z "$GSH_HOME" ]
  then
    echo "Mission bootstrap failed: GSH_HOME is not set." >&2
    return 1
  fi

  local chamber_h="$GSH_HOME/CombustionChamber.h"
  local chamber_cxx="$GSH_HOME/CombustionChamber.cxx"
  local tank_h="$GSH_HOME/FuelTank.h"
  local tank_cxx="$GSH_HOME/FuelTank.cxx"
  local burner_h="$GSH_HOME/Burner.h"
  local burner_cxx="$GSH_HOME/Burner.cxx"
  local propeller="$GSH_HOME/Propeller.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$chamber_h" "$chamber_cxx" "$tank_h" "$tank_cxx" \
           "$burner_h" "$burner_cxx" "$propeller" "$makefile"

  # ---- combustion chamber (the result of the previous mission) ----
  # Art-only: its main() lives in the propeller. Compiled to an object file.
  _shipyard_sfile standalone/CombustionChamber.h "$chamber_h"

  _shipyard_sfile standalone/CombustionChamber.cxx "$chamber_cxx"

  # ---- fuel tank (already on the bench) ----
  _shipyard_sfile standalone/FuelTank.h "$tank_h"

  _shipyard_sfile standalone/FuelTank.cxx "$tank_cxx"

  # ---- burner (already on the bench) ----
  _shipyard_sfile standalone/Burner.h "$burner_h"

  _shipyard_sfile standalone/Burner.cxx "$burner_cxx"

  # ---- the propeller: assembly code, already on the bench ----
  # The base rocket is the single program of this mission. It links the three
  # components together and forges the base rocket by printing their art. It is
  # complete -- your job is to wire it into the fabricator, not to write it.
  _shipyard_sfile standalone/Propeller.cxx "$propeller"

  # ---- the fabricator's instruction sheet ----
  # The components are all on the bench; the student's only job is the Makefile.
  # We do NOT hand them finished rules to uncomment -- that would reduce this
  # order to a find-`#`-and-delete exercise. Instead the chamber is left as a
  # worked example, and the rest are given as the raw commands a human would type
  # by hand: the student has to turn them into rules and chain them with make.
  {
    printf '# Base rocket work order -- Mission 02.\n'
    printf '#\n'
    printf '# The bench now has four parts: the combustion chamber (your Mission 01\n'
    printf '# work), a fuel tank, a burner, and the propeller -- the base rocket, whose\n'
    printf '# main() (Propeller.cxx) is already written.\n'
    printf '#\n'
    printf '# Goal.txt says what to build and how make chains rules together. Below are\n'
    printf '# the commands a human would type by hand for the parts you still have to\n'
    printf '# wire up:\n'
    printf '#\n'
    printf '#     g++ -std=c++17 -c FuelTank.cxx\n'
    printf '#     g++ -std=c++17 -c Burner.cxx\n'
    printf '#     g++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '#\n'
    printf '# Turn each into a rule and let make build the objects a rule needs first, so\n'
    printf '# a single `make all` forges the whole base rocket.\n'
    printf '#\n'
    printf '# ---- worked example: your Mission 01 rule, now decoupled from the entry ----\n'
    printf '# In Mission 01 the chamber and the entry (main.cxx) were built in one command:\n'
    printf '#     g++ -std=c++17 -o CombustionChamber main.cxx CombustionChamber.cxx\n'
    printf '# Here the part compiles on its own, into an object, with nothing attached:\n'
    printf 'CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '#\n'
    printf '# Your turn: a rule for the fuel tank and one for the burner (each builds a\n'
    printf '# .o from its .cxx and .h), a rule for the propeller whose prerequisites are\n'
    printf '# the three .o files, and an `all:` target that builds the propeller.\n'
  } > "$makefile"

  return 0
}

_mission_init
