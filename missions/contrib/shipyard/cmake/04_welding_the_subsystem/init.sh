# Mission 04 -- Welding the Subsystem
#
# init.sh -- seeds the decomposed ship (mission 03's solved bench) with propulsion
# still just *contributing its sources* to the root build -- no library yet. The
# student turns propulsion into a static library and welds it into the ship.
# Sourced on every (re-)start, so the bench is always fresh. All logic lives in a
# subshell so nothing leaks.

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
  # verified, so re-seeding always leaves a clean bench (no stale files). Wipe the
  # whole decomposed tree and the build directory: a prior session (or a dev
  # auto.sh) leaves propulsion/ re-made as a library behind, and that must not
  # survive into the next restart. The paths are explicit and unique to this
  # mission -- never a bare variable.
  rm -f -- "$makelists"
  rm -rf -- "$build_dir"
  rm -rf -- "$base/airframe" "$base/propulsion" "$base/landing" "$base/crew"

  # The four subsystems (propulsion nested three deep). Created up front so the
  # parts can be filed into them.
  mkdir -p "$base/propulsion/combustion" \
           "$base/propulsion/propellant" \
           "$base/propulsion/thrust" \
           "$base/airframe" \
           "$base/landing" \
           "$base/crew"

  # ---- the shared mounting header every ship part implements (stays at root) ----
  _shipyard_sfile shippart/ShipPart.h "$base/ShipPart.h"

  # ---- the entry program: the single main() that assembles the whole ship ----
  # It instantiates every part (all ten) and prints the vessel, by each part's
  # bare header name (located by the build's include path), because the parts are
  # filed into subsystems now. Complete -- the student does not write it.
  _shipyard_sfile shippart/Ship.cxx "$base/Ship.cxx"

  # ---- propulsion/combustion: the chamber, the burner, and the ignitor config ----
  _shipyard_sfile shippart/CombustionChamber.h "$base/propulsion/combustion/CombustionChamber.h"
  _shipyard_sfile shippart/CombustionChamber.cxx "$base/propulsion/combustion/CombustionChamber.cxx"
  _shipyard_sfile shippart/Burner.h "$base/propulsion/combustion/Burner.h"
  _shipyard_sfile shippart/Burner.cxx "$base/propulsion/combustion/Burner.cxx"
  # IgnitorConfig lives with combustion: the chamber's ignitor config.
  _shipyard_sfile shippart/IgnitorConfig.h "$base/propulsion/combustion/IgnitorConfig.h"

  # ---- propulsion/propellant: the fuel tank, with its injector config ----
  _shipyard_sfile shippart/FuelTank.h "$base/propulsion/propellant/FuelTank.h"
  _shipyard_sfile shippart/FuelTank.cxx "$base/propulsion/propellant/FuelTank.cxx"
  # InjectorConfig lives with propellant: the tank's injector config.
  _shipyard_sfile shippart/InjectorConfig.h "$base/propulsion/propellant/InjectorConfig.h"

  # ---- propulsion/thrust: the strap-on booster ----
  _shipyard_sfile shippart/Booster.h "$base/propulsion/thrust/Booster.h"
  _shipyard_sfile shippart/Booster.cxx "$base/propulsion/thrust/Booster.cxx"

  # ---- airframe: the nose cone and the fins ----
  _shipyard_sfile shippart/NoseCone.h "$base/airframe/NoseCone.h"
  _shipyard_sfile shippart/NoseCone.cxx "$base/airframe/NoseCone.cxx"
  _shipyard_sfile shippart/Fins.h "$base/airframe/Fins.h"
  _shipyard_sfile shippart/Fins.cxx "$base/airframe/Fins.cxx"

  # ---- the bought subsystems' parts (already filed in their subsystem) ----
  _shipyard_sfile shippart/LandingLegs.h "$base/landing/LandingLegs.h"
  _shipyard_sfile shippart/LandingLegs.cxx "$base/landing/LandingLegs.cxx"
  _shipyard_sfile shippart/Parachute.h "$base/landing/Parachute.h"
  _shipyard_sfile shippart/Parachute.cxx "$base/landing/Parachute.cxx"

  _shipyard_sfile shippart/Cockpit.h "$base/crew/Cockpit.h"
  _shipyard_sfile shippart/Cockpit.cxx "$base/crew/Cockpit.cxx"
  _shipyard_sfile shippart/Medbay.h "$base/crew/Medbay.h"
  _shipyard_sfile shippart/Medbay.cxx "$base/crew/Medbay.cxx"

  # ---- the bought subsystems' blueprints (already complete: both parts wired) ----
  cat > "$base/landing/CMakeLists.txt" <<'EOF'
# landing subsystem (bought).
#
# The landing legs and the parachute, both contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/LandingLegs.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Parachute.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$base/crew/CMakeLists.txt" <<'EOF'
# crew subsystem (bought).
#
# The cockpit and the medbay, both contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Cockpit.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Medbay.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- the leaf sub-subsystems: each contributes its own parts ----
  cat > "$base/propulsion/combustion/CMakeLists.txt" <<'EOF'
# combustion sub-subsystem.
#
# The chamber that burns and the burner that lights it. Both are contributed to
# SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/CombustionChamber.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Burner.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$base/propulsion/propellant/CMakeLists.txt" <<'EOF'
# propellant sub-subsystem.
#
# The tank that holds the fuel. Contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/FuelTank.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$base/propulsion/thrust/CMakeLists.txt" <<'EOF'
# thrust sub-subsystem.
#
# The strap-on boosters that get the ship moving. Contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Booster.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- airframe's blueprint: it contributes both parts ----
  cat > "$base/airframe/CMakeLists.txt" <<'EOF'
# airframe subsystem.
#
# The nose cone and the fins, both contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/NoseCone.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Fins.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- propulsion's blueprint: it nests three sub-subsystems and re-propagates
  # the gathered list to the root. This is mission 03's solved form: propulsion
  # contributes its sources. Mission 04 turns this into a library.
  cat > "$base/propulsion/CMakeLists.txt" <<'EOF'
# propulsion subsystem -- the subsystem that makes the ship go.
#
# It nests three sub-subsystems, each contributing its own parts to SHIP_SOURCES.
# The accumulated list is re-propagated to the root with PARENT_SCOPE so the line
# forges every part. (Mission 04: the student turns this subsystem into a library
# and welds it into the ship.)
add_subdirectory(combustion)
add_subdirectory(propellant)
add_subdirectory(thrust)
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- the root blueprint: the ship is decomposed, and the line forges SpecSheet
  # from Ship.cxx plus the SHIP_SOURCES the subsystems gathered.
  #
  # propulsion still contributes its sources here -- it is NOT yet a library, and
  # the main project does NOT link it. That is mission 04's task: turn propulsion
  # into a static library and weld it in with target_link_libraries().
  cat > "$makelists" <<'EOF'
# CMakeLists.txt -- the ship's blueprint.
#
# The ship is decomposed into four sub-projects (propulsion nests three more).
# Each contributes its parts to a shared list (SHIP_SOURCES) via set(... PARENT
# SCOPE); add_subdirectory() walks the tree so every part is collected once, and
# the root forges SpecSheet from Ship.cxx plus that shared list.
#
# propulsion still contributes its sources to the root build. Mission 04's task:
# turn propulsion into a static library and weld it into the ship:
#   1. In propulsion/CMakeLists.txt, replace the SHIP_SOURCES propagation with:
#        add_library(propulsion STATIC
#          combustion/CombustionChamber.cxx
#          combustion/Burner.cxx
#          propellant/FuelTank.cxx
#          thrust/Booster.cxx
#        )
#        add_library(propulsion::propulsion ALIAS propulsion)
#   2. Here, weld it into the ship:
#        target_link_libraries(SpecSheet propulsion::propulsion)
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

# Output standard (from mission 02): lay the finished ship down in build/bin/.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# The entry program (Ship.cxx) finds every part by its bare header name, so the
# build must locate each part wherever it has been filed. The source root is on
# the include path (for the shared ShipPart.h), and every subsystem directory is
# too -- including propulsion's three sub-subsystems, whose parts live in
# propulsion/combustion, propulsion/propellant and propulsion/thrust (not
# propulsion itself):
include_directories(
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${CMAKE_CURRENT_SOURCE_DIR}/propulsion/combustion
  ${CMAKE_CURRENT_SOURCE_DIR}/propulsion/propellant
  ${CMAKE_CURRENT_SOURCE_DIR}/propulsion/thrust
  ${CMAKE_CURRENT_SOURCE_DIR}/airframe
  ${CMAKE_CURRENT_SOURCE_DIR}/landing
  ${CMAKE_CURRENT_SOURCE_DIR}/crew
)

# Decompose the ship: each subsystem collects its parts into SHIP_SOURCES.
add_subdirectory(propulsion)
add_subdirectory(airframe)
add_subdirectory(landing)
add_subdirectory(crew)

# Forge the ship from the entry program plus every part the subsystems gathered.
add_executable(SpecSheet Ship.cxx ${SHIP_SOURCES})
EOF

  return 0
}

_mission_init
