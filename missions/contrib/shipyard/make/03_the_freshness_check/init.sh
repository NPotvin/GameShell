# Mission 03 -- The Freshness Check
#
# init.sh: seeds the dynamic content and rebuilds the baseline. Sourced on every
# (re-)start, so the bench is always freshly set up and the student's edits are
# reset to the broken seed. All logic lives in a subshell function so nothing
# leaks into the surrounding shell.
#
# The student's only deliverable is the Makefile. The combustion chamber, the
# fuel tank and the burner components (headers + sources), the propeller's
# assembly code, and the two *updated* bench parts (Burner_new.cxx,
# CombustionChamber_new.cxx) are all provided. The seeded Makefile is the
# Mission-02 propeller build with one break: the CombustionChamber.o rule lists
# no prerequisites, so make does not track its source.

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
  # The fabrication line needs a C++ compiler and the fabricator (make). If
  # either is missing, cancel the mission with a helpful message: a non-zero
  # return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication line needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  if ! command -v make >/dev/null 2>&1
  then
    echo "The fabrication line needs the fabricator (make), which is not on your PATH." >&2
    echo "Install make (e.g. build-essential) and restart the mission." >&2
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
  local chamber_new="$GSH_HOME/CombustionChamber_new.cxx"
  local tank_h="$GSH_HOME/FuelTank.h"
  local tank_cxx="$GSH_HOME/FuelTank.cxx"
  local burner_h="$GSH_HOME/Burner.h"
  local burner_cxx="$GSH_HOME/Burner.cxx"
  local burner_new="$GSH_HOME/Burner_new.cxx"
  local propeller="$GSH_HOME/Propeller.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$chamber_h" "$chamber_cxx" "$chamber_new" \
           "$tank_h" "$tank_cxx" \
           "$burner_h" "$burner_cxx" "$burner_new" \
           "$propeller" "$makefile"

  # ---- combustion chamber (header) ----
  _shipyard_sfile standalone/CombustionChamber.h "$chamber_h"

  # ---- combustion chamber (implementation, the version installed on the bench) ----
  _shipyard_sfile standalone/CombustionChamber.cxx "$chamber_cxx"

  # ---- the updated combustion chamber waiting on the bench (bigger flame) ----
  _shipyard_sfile standalone/CombustionChamber_new.cxx "$chamber_new"

  # ---- fuel tank (already on the bench) ----
  _shipyard_sfile standalone/FuelTank.h "$tank_h"

  _shipyard_sfile standalone/FuelTank.cxx "$tank_cxx"

  # ---- burner (already on the bench) ----
  _shipyard_sfile standalone/Burner.h "$burner_h"

  _shipyard_sfile standalone/Burner.cxx "$burner_cxx"

  # ---- the updated burner waiting on the bench (bigger flame) ----
  _shipyard_sfile standalone/Burner_new.cxx "$burner_new"

  # ---- the propeller: assembly code, already on the bench ----
  # The base rocket is the single program of this mission. It links the three
  # components together and forges the base rocket by printing their art. It is
  # complete -- your job is to wire it into the fabricator, not to write it.
  _shipyard_sfile standalone/Propeller.cxx "$propeller"

  # ---- the fabricator's instruction sheet (the student fixes it) ----
  # This is the Mission-02 propeller build with ONE break: the CombustionChamber.o
  # compile rule declares no prerequisites, so make does not track CombustionChamber.h
  # or CombustionChamber.cxx and cannot rebuild the chamber when they change. The
  # other component rules declare their real inputs. The recipe lines use a real
  # TAB (emitted by printf '\t').
  {
    printf '# Base rocket work order -- Mission 03.\n'
    printf '#\n'
    printf '# The combustion chamber, the fuel tank and the burner are compiled to\n'
    printf '# object files and linked into the propeller (Propeller.cxx, provided).\n'
    printf '#\n'
    printf '# One rule is broken: the CombustionChamber.o rule has NO prerequisites,\n'
    printf '# so make does not know when the combustion chamber changes. Fix it.\n'
    printf '#\n'
    printf '# A rule is:  target: prerequisites\n'
    printf '# followed by a recipe line indented with a real TAB.\n'
    printf '\n'
    printf 'all: Propeller\n'
    printf '\n'
    printf 'Propeller: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\tg++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\n'
    printf '# ---- [BROKEN] the combustion chamber -- missing its prerequisites ----\n'
    printf 'CombustionChamber.o:\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\n'
    printf '# ---- the fuel tank ----\n'
    printf 'FuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\n'
    printf '# ---- the burner ----\n'
    printf 'Burner.o: Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -c Burner.cxx\n'
  } > "$makefile"

  # ---- forge the baseline so the bench starts with a working propeller ----
  # A fresh build compiles every object and links the propeller regardless of the
  # broken freshness rule; this is the artifact the student starts from and
  # experiments on. If it fails, the toolchain or the seeded sources are broken,
  # so cancel the mission with a helpful message.
  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The baseline build failed (g++ could not compile the seeded parts)." >&2
    echo "Check the C++ toolchain and restart the mission." >&2
    return 1
  fi

  return 0
}

_mission_init
