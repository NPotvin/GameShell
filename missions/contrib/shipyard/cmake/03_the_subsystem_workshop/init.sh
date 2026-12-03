# Mission 03 -- The Subsystem Workshop
#
# init.sh -- seeds the ship's real sources: the parts mission 01 and 02 forged,
# plus the new parachute and medbay, and the entry program. Everything is laid
# out the way mission 02 left it -- every part loose on one flat bench, wired by
# hand in a single CMakeLists.txt. The student's job is to decompose the ship
# into sub-projects so each one contributes its own parts. Sourced on every
# (re-)start, so the bench is always fresh. All logic lives in a subshell so
# nothing leaks.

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
  # The fabrication bay needs a C++ compiler (g++) and the build generator
  # (cmake). If either is missing, cancel the mission with a helpful message: a
  # non-zero return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication bay needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  if ! command -v cmake >/dev/null 2>&1
  then
    echo "The fabrication bay needs the build generator (cmake), which is not on your PATH." >&2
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

  local base="$GSH_HOME"
  local makelists="$base/CMakeLists.txt"
  local build_dir="$base/build"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files). The
  # build directory is wiped too so a stale configure can't hide a missing target.
  rm -f -- "$makelists"
  rm -rf -- "$build_dir"
  # The student creates airframe/ and propulsion/; a prior session (or a dev
  # auto.sh) leaves them behind. Remove them so every restart is a clean flat
  # bench. Paths are explicit and unique to this mission -- never a bare variable.
  rm -rf -- "$base/airframe" "$base/propulsion"

  # The two bought subsystems ship with their own directory and their own
  # parts, so create them up front.
  mkdir -p "$base/landing" "$base/crew"

  # ---- the shared mounting header every ship part implements ----
  _shipyard_sfile shippart/ShipPart.h "$base/ShipPart.h"

  # ---- per-component configuration headers (header-only) ----
  _shipyard_sfile shippart/IgnitorConfig.h "$base/IgnitorConfig.h"

  _shipyard_sfile shippart/InjectorConfig.h "$base/InjectorConfig.h"

  # ---- combustion: the chamber and the burner ----
  # These sit loose on the bench for now; the student files them into
  # propulsion/combustion/.
  _shipyard_sfile shippart/CombustionChamber.h "$base/CombustionChamber.h"
  _shipyard_sfile shippart/CombustionChamber.cxx "$base/CombustionChamber.cxx"

  _shipyard_sfile shippart/Burner.h "$base/Burner.h"
  _shipyard_sfile shippart/Burner.cxx "$base/Burner.cxx"

  # ---- propellant: the fuel tank ----
  # Loose on the bench; the student files it into propulsion/propellant/.
  _shipyard_sfile shippart/FuelTank.h "$base/FuelTank.h"
  _shipyard_sfile shippart/FuelTank.cxx "$base/FuelTank.cxx"

  # ---- thrust: the strap-on booster ----
  # Loose on the bench; the student files it into propulsion/thrust/.
  _shipyard_sfile shippart/Booster.h "$base/Booster.h"
  _shipyard_sfile shippart/Booster.cxx "$base/Booster.cxx"

  # ---- airframe: the nose cone and the fins ----
  # Loose on the bench; the student files them into airframe/.
  _shipyard_sfile shippart/NoseCone.h "$base/NoseCone.h"
  _shipyard_sfile shippart/NoseCone.cxx "$base/NoseCone.cxx"

  _shipyard_sfile shippart/Fins.h "$base/Fins.h"
  _shipyard_sfile shippart/Fins.cxx "$base/Fins.cxx"

  # ---- the bought subsystems' parts ----
  # landing legs + parachute ship inside the landing/ subsystem; the cockpit +
  # medbay inside crew/. The vendor wired the first part of each and left the
  # second out -- see the vendor skeleton CMakeLists.txt below.
  _shipyard_sfile shippart/LandingLegs.h "$base/landing/LandingLegs.h"
  _shipyard_sfile shippart/LandingLegs.cxx "$base/landing/LandingLegs.cxx"

  _shipyard_sfile shippart/Parachute.h "$base/landing/Parachute.h"
  _shipyard_sfile shippart/Parachute.cxx "$base/landing/Parachute.cxx"

  _shipyard_sfile shippart/Cockpit.h "$base/crew/Cockpit.h"
  _shipyard_sfile shippart/Cockpit.cxx "$base/crew/Cockpit.cxx"

  _shipyard_sfile shippart/Medbay.h "$base/crew/Medbay.h"
  _shipyard_sfile shippart/Medbay.cxx "$base/crew/Medbay.cxx"

  # ---- the entry program: the single main() that assembles the whole ship ----
  # It instantiates every part on the bench (all ten) and prints the vessel.
  # Each part is its own class with a str() returning its ASCII-art signature.
  # This program is the assembly: it links the compiled parts together and forges
  # the ship. It is complete -- the student does not write it.
  _shipyard_sfile shippart/Ship.cxx "$base/Ship.cxx"

  # ---- the bought subsystems' vendor skeletons ----
  # A bought subsystem ships with its own CMakeLists.txt that contributes its
  # parts to SHIP_SOURCES. The vendor wired the first part and left the second
  # out of the contribution -- the student finishes each subsystem.
  cat > "$base/landing/CMakeLists.txt" <<'EOF'
# landing subsystem (bought).
#
# The vendor shipped the landing legs wired and ready, but left the parachute
# out of the contribution. Finish the subsystem: pull the parachute into the
# build the same way the legs are pulled in -- contribute it to SHIP_SOURCES.
#
# TODO: add the parachute to the contribution, next to the landing legs.
# (Accumulate locally, then propagate the whole list once.)
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/LandingLegs.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$base/crew/CMakeLists.txt" <<'EOF'
# crew subsystem (bought).
#
# The vendor shipped the cockpit wired and ready, but left the medbay out of the
# contribution. Finish the subsystem: pull the medbay into the build the same way
# the cockpit is pulled in -- contribute it to SHIP_SOURCES.
#
# TODO: add the medbay to the contribution, next to the cockpit.
# (Accumulate locally, then propagate the whole list once.)
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Cockpit.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- the stub blueprint: it builds, but every part is loose on one flat bench ----
  # project() and add_executable() are present (so the line forges build/bin/SpecSheet),
  # but the root lists them all by hand and nothing is decomposed. The TODO points
  # at the decomposition the student must perform.
  cat > "$makelists" <<'EOF'
# CMakeLists.txt -- the ship's blueprint.
#
# The ship already builds -- project() and add_executable() are here, so the line
# forges build/bin/SpecSheet. But every part sits loose on the bench and the root
# lists them all by hand. The whole ship is one flat list.
#
# TODO: decompose the ship into subsystems.
#   1. Each system lives in its own directory (airframe/, propulsion/, landing/,
#      crew/) with its own CMakeLists.txt that contributes its parts to a shared
#      list called SHIP_SOURCES. Copy the pattern from landing/ and crew/: list
#      each part locally, then propagate the whole list once with PARENT_SCOPE.
#   2. Pull every subsystem in with add_subdirectory(...). Propulsion nests three
#      sub-subsystems (combustion/, propellant/, thrust/) and re-propagates too.
#   3. Forge SpecSheet from Ship.cxx plus ${SHIP_SOURCES}:
#        add_executable(SpecSheet Ship.cxx ${SHIP_SOURCES})
#   4. The entry program (Ship.cxx) finds every part by its bare header name, so the
#      build must locate each part wherever it has been filed. The source root is
#      already on the include path (for the shared ShipPart.h); add every subsystem
#      directory so the entry program can reach the parts -- including propulsion's
#      three sub-subsystems, whose parts live in propulsion/combustion,
#      propulsion/propellant and propulsion/thrust (not propulsion itself):
#        include_directories(
#          ${CMAKE_CURRENT_SOURCE_DIR}
#          ${CMAKE_CURRENT_SOURCE_DIR}/airframe
#          ${CMAKE_CURRENT_SOURCE_DIR}/landing
#          ${CMAKE_CURRENT_SOURCE_DIR}/crew
#          ${CMAKE_CURRENT_SOURCE_DIR}/propulsion/combustion
#          ${CMAKE_CURRENT_SOURCE_DIR}/propulsion/propellant
#          ${CMAKE_CURRENT_SOURCE_DIR}/propulsion/thrust
#        )
#
# The parts still loose on the bench (CombustionChamber, Burner, FuelTank,
# Booster, NoseCone, Fins) are yours to file into the subsystems you create. The
# two bought subsystems, landing/ and crew/, are already here -- finish them too.
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

# Output standard (from mission 02): lay the finished ship down in build/bin/.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# The shared mounting interface (ShipPart.h) lives at the source root. The entry
# program below finds every part by its bare header name, so the subsystem
# directories must also be on the include path -- add them, per the TODO above.
include_directories(${CMAKE_CURRENT_SOURCE_DIR})

add_executable(SpecSheet Ship.cxx)
EOF

  return 0
}

_mission_init
