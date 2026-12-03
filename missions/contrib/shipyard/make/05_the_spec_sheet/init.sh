# Mission 05 -- The Spec Sheet
#
# init.sh: seeds the dynamic content. Sourced on every (re-)start, so the bench
# is always freshly set up and the student's edits are reset. All logic lives in
# a subshell function so nothing leaks.
#
# Everything on the bench -- the shared mounting header (ShipPart.h), the eight
# ship components (each its own header + source), the entry program that assembles
# them (Propeller.cxx), and the instruction sheet (the Makefile) -- is *provided*.
# The student's only deliverable is the Makefile. The seeded sheet is the "old
# way": an explicit, hand-written rule for every component, with the compiler and
# the object list written out by hand. The student replaces it with variables and
# a pattern rule, so a part added later needs no edit.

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

  local header="$GSH_HOME/ShipPart.h"
  local chamber_h="$GSH_HOME/CombustionChamber.h"
  local chamber_cxx="$GSH_HOME/CombustionChamber.cxx"
  local tank_h="$GSH_HOME/FuelTank.h"
  local tank_cxx="$GSH_HOME/FuelTank.cxx"
  local ignitor_h="$GSH_HOME/IgnitorConfig.h"
  local injector_h="$GSH_HOME/InjectorConfig.h"
  local burner_h="$GSH_HOME/Burner.h"
  local burner_cxx="$GSH_HOME/Burner.cxx"
  local nose_h="$GSH_HOME/NoseCone.h"
  local nose_cxx="$GSH_HOME/NoseCone.cxx"
  local fins_h="$GSH_HOME/Fins.h"
  local fins_cxx="$GSH_HOME/Fins.cxx"
  local booster_h="$GSH_HOME/Booster.h"
  local booster_cxx="$GSH_HOME/Booster.cxx"
  local legs_h="$GSH_HOME/LandingLegs.h"
  local legs_cxx="$GSH_HOME/LandingLegs.cxx"
  local cockpit_h="$GSH_HOME/Cockpit.h"
  local cockpit_cxx="$GSH_HOME/Cockpit.cxx"
  local propeller="$GSH_HOME/Propeller.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$header" \
           "$chamber_h" "$chamber_cxx" \
           "$tank_h" "$tank_cxx" \
           "$burner_h" "$burner_cxx" \
           "$nose_h" "$nose_cxx" \
           "$fins_h" "$fins_cxx" \
           "$booster_h" "$booster_cxx" \
           "$legs_h" "$legs_cxx" \
           "$cockpit_h" "$cockpit_cxx" \
           "$ignitor_h" "$injector_h" \
           "$propeller" "$makefile"

  # ---- the shared mounting header every ship part implements ----
  # A new part just implements str() here and links in -- no other file needs to
  # change. That is the idea the pattern rule makes automatic in the Makefile.
  _shipyard_sfile shippart/ShipPart.h "$header"

  # ---- per-component configuration headers (header-only) ----
  # These are NOT the shared mounting interface (ShipPart.h): each component
  # owns its own config. Touching IgnitorConfig.h rebuilds only CombustionChamber
  # and touching InjectorConfig.h rebuilds only FuelTank -- that is the lever
  # mission 06's dependency tracking exploits.
  _shipyard_sfile shippart/IgnitorConfig.h "$ignitor_h"

  _shipyard_sfile shippart/InjectorConfig.h "$injector_h"

  # ---- helper: write a part's header and source ----
  # (done inline below, one block per part, to keep the provided sources clear)

  # ---- the combustion chamber (the base of the rocket) ----
  _shipyard_sfile shippart/CombustionChamber.h "$chamber_h"
  _shipyard_sfile shippart/CombustionChamber.cxx "$chamber_cxx"

  # ---- the fuel tank ----
  _shipyard_sfile shippart/FuelTank.h "$tank_h"
  _shipyard_sfile shippart/FuelTank.cxx "$tank_cxx"

  # ---- the burner ----
  _shipyard_sfile shippart/Burner.h "$burner_h"
  _shipyard_sfile shippart/Burner.cxx "$burner_cxx"

  # ---- the nose cone ----
  _shipyard_sfile shippart/NoseCone.h "$nose_h"
  _shipyard_sfile shippart/NoseCone.cxx "$nose_cxx"

  # ---- the fins ----
  _shipyard_sfile shippart/Fins.h "$fins_h"
  _shipyard_sfile shippart/Fins.cxx "$fins_cxx"

  # ---- the boosters ----
  _shipyard_sfile shippart/Booster.h "$booster_h"
  _shipyard_sfile shippart/Booster.cxx "$booster_cxx"

  # ---- the landing legs ----
  _shipyard_sfile shippart/LandingLegs.h "$legs_h"
  _shipyard_sfile shippart/LandingLegs.cxx "$legs_cxx"

  # ---- the cockpit ----
  _shipyard_sfile shippart/Cockpit.h "$cockpit_h"
  _shipyard_sfile shippart/Cockpit.cxx "$cockpit_cxx"

  # ---- the entry program: the single main() that assembles the ship ----
  # Complete -- provided scaffolding. The student does not write it.
  _shipyard_sfile shippart/Propeller.cxx "$propeller"

  # ---- the fabricator's instruction sheet (the student replaces it) ----
  # This is the "old way": an explicit, hand-written rule for every component,
  # with the compiler (g++) and the full object list written out by hand. It
  # builds the ship, but adding a new part means editing every rule and the
  # propeller's link line. The student replaces it with variables and a pattern
  # rule so a new part is built with no edit. Recipe lines use a real TAB.
  {
    printf '# The Spec Sheet -- Mission 05 (seeded: the OLD way).\n'
    printf '#\n'
    printf '# Eight parts on the bench, each with a hand-written compile rule, and\n'
    printf '# the propeller linked from an explicit list of every object. It works,\n'
    printf '# but adding a new part means editing every rule and the link line.\n'
    printf '#\n'
    printf '# Your job: replace this sheet with variables and a pattern rule (%.o: %%.cxx)\n'
    printf '# so the fabricator builds any part and links it without editing the sheet.\n'
    printf '#\n'
    printf '# A rule is:  target: prerequisites\n'
    printf '# followed by a recipe line indented with a real TAB.\n'
    printf '\n'
    printf '# ---- HINTS: rewrite the OLD way so the sheet works by principle ----\n'
    printf '#\n'
    printf '# Give the things that vary a name, and let every recipe use the name:\n'
    printf '#\n'
    printf '#   CXX      := g++\n'
    printf '#   CXXFLAGS := -std=c++17\n'
    printf '#   ENTRY    := Propeller.cxx\n'
    printf '#   TARGET   := SpecSheet\n'
    printf '#\n'
    printf '# One pattern rule builds every part; make fills in the part name:\n'
    printf '#\n'
    printf '#   %%.o: %%.cxx\n'
    printf '#       $(CXX) $(CXXFLAGS) -c $< -o $@\n'
    printf '#\n'
    printf '# Derive the object list from the sources -- never type it by hand:\n'
    printf '#\n'
    printf '#   SRCS := $(filter-out $(ENTRY),$(wildcard *.cxx))\n'
    printf '#   OBJS := $(patsubst %%.cxx,%%.o,$(SRCS))\n'
    printf '#\n'
    printf '# Link the ship from the derived list, so a new part is linked too:\n'
    printf '#\n'
    printf '#   $(TARGET): $(ENTRY) $(OBJS)\n'
    printf '#       $(CXX) $(CXXFLAGS) -o $@ $^\n'
    printf '\n'
    printf 'all: SpecSheet\n'
    printf '\n'
    printf 'SpecSheet: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o NoseCone.o \\\n'
    printf '           Fins.o Booster.o LandingLegs.o Cockpit.o\n'
    printf '\tg++ -std=c++17 -o SpecSheet Propeller.cxx CombustionChamber.o FuelTank.o \\\n'
    printf '          Burner.o NoseCone.o Fins.o Booster.o LandingLegs.o Cockpit.o\n'
    printf '\n'
    printf '# ---- the combustion chamber ----\n'
    printf 'CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\n'
    printf '# ---- the fuel tank ----\n'
    printf 'FuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\n'
    printf '# ---- the burner ----\n'
    printf 'Burner.o: Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -c Burner.cxx\n'
    printf '\n'
    printf '# ---- the nose cone ----\n'
    printf 'NoseCone.o: NoseCone.cxx NoseCone.h\n'
    printf '\tg++ -std=c++17 -c NoseCone.cxx\n'
    printf '\n'
    printf '# ---- the fins ----\n'
    printf 'Fins.o: Fins.cxx Fins.h\n'
    printf '\tg++ -std=c++17 -c Fins.cxx\n'
    printf '\n'
    printf '# ---- the boosters ----\n'
    printf 'Booster.o: Booster.cxx Booster.h\n'
    printf '\tg++ -std=c++17 -c Booster.cxx\n'
    printf '\n'
    printf '# ---- the landing legs ----\n'
    printf 'LandingLegs.o: LandingLegs.cxx LandingLegs.h\n'
    printf '\tg++ -std=c++17 -c LandingLegs.cxx\n'
    printf '\n'
    printf '# ---- the cockpit ----\n'
    printf 'Cockpit.o: Cockpit.cxx Cockpit.h\n'
    printf '\tg++ -std=c++17 -c Cockpit.cxx\n'
  } > "$makefile"

  # ---- forge the baseline so the bench starts with a working ship ----
  # A fresh build compiles every part and links the propeller regardless of the
  # sheet's style; this is the artifact the student starts from. If it fails, the
  # toolchain or the seeded sources are broken, so cancel with a helpful message.
  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The baseline build failed (g++ could not compile the seeded parts)." >&2
    echo "Check the C++ toolchain and restart the mission." >&2
    return 1
  fi

  return 0
}

_mission_init
