# Mission 00 -- The Fabrication Rig
#
# init.sh: seeds the dynamic content. Sourced on every (re-)start, so the bench
# is always freshly set up and the student's edits are reset. All logic lives in
# a subshell function so nothing leaks.
#
# Everything on the bench -- the shared mounting header (ShipPart.h), the eight
# ship components (each its own header + source), the entry program that assembles
# them (Propeller.cxx) -- is *provided* (reused verbatim from the Workshop). The
# student's only deliverable is a CMakeLists.txt, which they write from scratch.
#
# The old, bloated hand-written Makefile below is the endpoint of the Workshop:
# it forges the ship, but every part has its own hand-written rule, so it does not
# scale (add a part and you hand-edit it). No CMakeLists.txt is seeded -- the
# student writes one, then builds an out-of-source project (cmake -S . -B build).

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
  # The fabrication line needs a C++ compiler (g++) and the build generator
  # (cmake). If either is missing, cancel the mission with a helpful message: a
  # non-zero return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication line needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  if ! command -v cmake >/dev/null 2>&1
  then
    echo "The fabrication line needs the build generator (cmake), which is not on your PATH." >&2
    echo "Install cmake (e.g. apt install cmake) and restart the mission." >&2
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
  local makelists="$GSH_HOME/CMakeLists.txt"
  local build_dir="$GSH_HOME/build"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files). The
  # CMakeLists.txt is the student's deliverable, so any leftover from a previous
  # attempt is removed too; so is the build directory -- a stale one would let a
  # previous configure hide the missing CMakeLists.txt the student must write.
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
           "$propeller" "$makefile" "$makelists"
  rm -rf -- "$build_dir"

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

  # ---- the old, bloated hand-written Makefile (the student replaces it) ----
  # This is the endpoint of the Workshop: it forges the ship with `make`, but
  # every part has its own hand-written rule -- its own compile rule and its own
  # link entry. It works, but it does not scale: add a part and you hand-edit this
  # file here, here, and here. That is the problem CMake solves in one line.
  cat > "$makefile" <<'EOF'
# H.M.S. SpecSheet -- the hand-written build (the bloated way).
#
# Every ship part has its own compile rule and its own link entry. `make` forges
# the whole ship. It works -- but it does not scale: add a part and you must
# hand-edit this file here, here, and here. That is the problem the yard is about
# to solve with a build generator.

CXX      := g++
CXXFLAGS := -std=c++17 -Wall -Wextra

all: SpecSheet

SpecSheet: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o NoseCone.o Fins.o Booster.o LandingLegs.o Cockpit.o
	$(CXX) $(CXXFLAGS) -o SpecSheet Propeller.cxx CombustionChamber.o FuelTank.o Burner.o NoseCone.o Fins.o Booster.o LandingLegs.o Cockpit.o

CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h ShipPart.h IgnitorConfig.h
	$(CXX) $(CXXFLAGS) -c CombustionChamber.cxx -o CombustionChamber.o

FuelTank.o: FuelTank.cxx FuelTank.h ShipPart.h InjectorConfig.h
	$(CXX) $(CXXFLAGS) -c FuelTank.cxx -o FuelTank.o

Burner.o: Burner.cxx Burner.h ShipPart.h
	$(CXX) $(CXXFLAGS) -c Burner.cxx -o Burner.o

NoseCone.o: NoseCone.cxx NoseCone.h ShipPart.h
	$(CXX) $(CXXFLAGS) -c NoseCone.cxx -o NoseCone.o

Fins.o: Fins.cxx Fins.h ShipPart.h
	$(CXX) $(CXXFLAGS) -c Fins.cxx -o Fins.o

Booster.o: Booster.cxx Booster.h ShipPart.h
	$(CXX) $(CXXFLAGS) -c Booster.cxx -o Booster.o

LandingLegs.o: LandingLegs.cxx LandingLegs.h ShipPart.h
	$(CXX) $(CXXFLAGS) -c LandingLegs.cxx -o LandingLegs.o

Cockpit.o: Cockpit.cxx Cockpit.h ShipPart.h
	$(CXX) $(CXXFLAGS) -c Cockpit.cxx -o Cockpit.o

clean:
	rm -f *.o SpecSheet
EOF

  return 0
}

_mission_init
