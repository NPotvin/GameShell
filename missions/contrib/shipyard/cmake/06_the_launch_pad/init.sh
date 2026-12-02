# Mission 06 -- The Launch Pad
#
# init.sh -- seeds the fully-welded ship at the end of mission 05: every subsystem
# (propulsion, airframe, landing, crew) is a namespaced static library with a
# PUBLIC interface, all linked into SpecSheet by their qualified names. It builds
# and runs, but it carries NO install() rules -- `cmake --install` places nothing.
# The student adds install() so the finished ship and its static libraries land
# under an install prefix. The sources are the same ship the previous missions
# forged; this mission changes only the build description.
#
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
  # auto.sh) leaves a later stage behind, and that must not survive into the next
  # restart. The paths are explicit and unique to this mission -- never a bare
  # variable.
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
  # It instantiates every part (all ten) and prints the vessel, by part name. Each
  # part is its own class with a str() method returning its ASCII-art signature.
  #
  # Every part is included by its bare header name -- not by file path -- so a
  # part is only visible to the ship when the library it lives in propagates its
  # directory (and the shared ShipPart.h at the root) through the link. This is
  # what the student has to wire up. Complete -- the student does not write it.
  _shipyard_sfile shippart/Propeller.cxx "$base/Propeller.cxx"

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

  # ---- the remaining subsystems' blueprints: they still only contribute sources
  # to the root build (mission 03/04's pattern). Mission 05 turns each into a
  # namespaced static library with a PUBLIC interface.
  cat > "$base/airframe/CMakeLists.txt" <<'EOF'
# airframe subsystem -- a namespaced static library, welded into the ship.
#
# The nose cone and the fins, compiled into a static library. The library is named
# airframe and a namespaced alias (airframe::airframe) is layered on for linking;
# its PUBLIC interface flows the parts' headers -- and the shared ShipPart.h at the
# root -- through the link to the ship.
add_library(airframe STATIC
  NoseCone.cxx
  Fins.cxx
)
add_library(airframe::airframe ALIAS airframe)
target_include_directories(airframe PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${CMAKE_CURRENT_SOURCE_DIR}/..
)
EOF

  cat > "$base/landing/CMakeLists.txt" <<'EOF'
# landing subsystem (bought) -- a namespaced static library, welded into the ship.
#
# The landing legs and the parachute, compiled into a static library, with the same
# namespaced alias and PUBLIC interface pattern as airframe.
add_library(landing STATIC
  LandingLegs.cxx
  Parachute.cxx
)
add_library(landing::landing ALIAS landing)
target_include_directories(landing PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${CMAKE_CURRENT_SOURCE_DIR}/..
)
EOF

  cat > "$base/crew/CMakeLists.txt" <<'EOF'
# crew subsystem (bought) -- a namespaced static library, welded into the ship.
#
# The cockpit and the medbay, compiled into a static library, with the same
# namespaced alias and PUBLIC interface pattern as the other subsystems.
add_library(crew STATIC
  Cockpit.cxx
  Medbay.cxx
)
add_library(crew::crew ALIAS crew)
target_include_directories(crew PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${CMAKE_CURRENT_SOURCE_DIR}/..
)
EOF

  # ---- propulsion's blueprint: propulsion is ALREADY a namespaced static library
  # (mission 04's weld), now with a PUBLIC interface so the shared mounting header
  # (ShipPart.h, at the root) and the parts it nests flow through the link. This is
  # the pattern the student copies for airframe, landing and crew.
  cat > "$base/propulsion/CMakeLists.txt" <<'EOF'
# propulsion subsystem -- the subsystem that makes the ship go.
#
# The four propulsion sources (nesting the combustion, propellant and thrust
# sub-subsystems) are compiled into a static library. A real target cannot carry
# a :: in its name, so the library is named propulsion and a namespaced alias,
# propulsion::propulsion, is layered on top for linking.
#
# Its public interface is declared PUBLIC: the shared mounting header (ShipPart.h,
# at the source root) and the parts it nests (in combustion/, propellant/, thrust/)
# are all visible to whatever links the library -- the ship consumes them without
# re-declaring any include path.
add_library(propulsion STATIC
  combustion/CombustionChamber.cxx
  combustion/Burner.cxx
  propellant/FuelTank.cxx
  thrust/Booster.cxx
)
add_library(propulsion::propulsion ALIAS propulsion)
target_include_directories(propulsion PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}/..
  ${CMAKE_CURRENT_SOURCE_DIR}/combustion
  ${CMAKE_CURRENT_SOURCE_DIR}/propellant
  ${CMAKE_CURRENT_SOURCE_DIR}/thrust
)
EOF

  # ---- the root blueprint: the ship is decomposed, propulsion is already a
  # namespaced library welded in, and airframe / landing / crew still only
  # contribute their sources (compiled inline here, not yet libraries). The root
  # propagates no interface -- that is what the student must add, per subsystem.
  #
  # The build/bin/ output standard (from mission 02) is carried in as boilerplate.
  cat > "$makelists" <<'EOF'
# CMakeLists.txt -- the ship's blueprint.
#
# The whole ship is welded: every subsystem (propulsion, airframe, landing, crew)
# is a namespaced static library, linked into SpecSheet by their qualified names,
# every interface PUBLIC. It builds and runs -- but it is not launch-ready.
#
# There are no install() rules, so `cmake --install` places nothing. Add them so the
# finished ship (SpecSheet) and its static libraries land under the install prefix,
# using relative DESTINATIONs so the install follows CMAKE_INSTALL_PREFIX.
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

# Output standard (from mission 02): lay the finished ship down in build/bin/.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# Decompose the ship: each subsystem is its own namespaced static library.
add_subdirectory(propulsion)
add_subdirectory(airframe)
add_subdirectory(landing)
add_subdirectory(crew)

# Forge the ship from the entry program. Every part now lives inside a subsystem
# library, linked below by qualified name.
add_executable(SpecSheet Propeller.cxx)
target_link_libraries(SpecSheet
  propulsion::propulsion
  airframe::airframe
  landing::landing
  crew::crew
)
EOF

  return 0
}

_mission_init
