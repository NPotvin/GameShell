# Mission 03 -- The Subsystem Workshop
#
# auto.sh -- the worked solution. On top of the seeded bench it decomposes the ship
# into four sub-projects: it files the loose parts into airframe/ and a genuinely
# nested propulsion/ (combustion/, propellant/, thrust/), finishes the two bought
# subsystems, and wires the shared SHIP_SOURCES list through add_subdirectory(). It
# then runs the grade (the same check the student runs) to prove the reference
# passes. Sourced by "gsh auto" as the reference solution; not part of the student
# play path and not shipped in distribution archives.

_mission_auto() {
  local home="$GSH_HOME"

  # Safety: never touch any file unless GSH_HOME is set and non-empty.
  if [ -z "$home" ]
  then
    echo "Auto failed: GSH_HOME is not set." >&2
    return 1
  fi

  # --- Generate the worked solution on top of the seeded bench ---

  # 1. Create the subsystem directories. airframe/ and the nested propulsion/ are
  #    the two the student must build from scratch.
  mkdir -p "$home/propulsion/combustion" "$home/propulsion/propellant" "$home/propulsion/thrust" "$home/airframe"

  # 2. File the loose parts into their subsystems. Every part lives in the
  #    directory that contributes it, so the ship is really decomposed -- nothing
  #    stays on the root bench.
  mv -f -- "$home/CombustionChamber.h" "$home/CombustionChamber.cxx" "$home/IgnitorConfig.h" "$home/propulsion/combustion/"
  mv -f -- "$home/Burner.h" "$home/Burner.cxx" "$home/propulsion/combustion/"
  mv -f -- "$home/FuelTank.h" "$home/FuelTank.cxx" "$home/InjectorConfig.h" "$home/propulsion/propellant/"
  mv -f -- "$home/Booster.h" "$home/Booster.cxx" "$home/propulsion/thrust/"
  mv -f -- "$home/NoseCone.h" "$home/NoseCone.cxx" "$home/airframe/"
  mv -f -- "$home/Fins.h" "$home/Fins.cxx" "$home/airframe/"

  # 3. Finish the bought subsystems: pull the second part into each, the same way
  #    the vendor pulled in the first.
  cat >> "$home/landing/CMakeLists.txt" <<'EOF'

# Finish the subsystem: pull the parachute in next to the landing legs.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Parachute.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat >> "$home/crew/CMakeLists.txt" <<'EOF'

# Finish the subsystem: pull the medbay in next to the cockpit.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Medbay.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # 4. Write the leaf sub-subsystems' blueprints. Each contributes its own parts
  #    to SHIP_SOURCES; propulsion/CMakeLists.txt nests them under itself.
  cat > "$home/propulsion/combustion/CMakeLists.txt" <<'EOF'
# combustion sub-subsystem.
#
# The base of the rocket: the chamber that burns and the burner that lights it.
# Both are contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/CombustionChamber.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Burner.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$home/propulsion/propellant/CMakeLists.txt" <<'EOF'
# propellant sub-subsystem.
#
# The tank that holds the fuel. Contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/FuelTank.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$home/propulsion/thrust/CMakeLists.txt" <<'EOF'
# thrust sub-subsystem.
#
# The strap-on boosters that get the ship moving. Contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Booster.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # 5. Write the airframe subsystem's blueprint: it contributes both parts.
  cat > "$home/airframe/CMakeLists.txt" <<'EOF'
# airframe subsystem.
#
# The airframe cuts the air: the nose cone and the fins. Both are contributed to
# SHIP_SOURCES, so the line forges them into SpecSheet.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/NoseCone.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Fins.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # 6. Write the propulsion subsystem's blueprint. It nests three sub-subsystems
  #    and re-propagates the accumulated list to the root with PARENT_SCOPE.
  cat > "$home/propulsion/CMakeLists.txt" <<'EOF'
# propulsion subsystem -- the subsystem that makes the ship go.
#
# It nests three sub-subsystems, each contributing its own parts to SHIP_SOURCES.
# The accumulated list is re-propagated to the root with PARENT_SCOPE so the line
# forges every part.
add_subdirectory(combustion)
add_subdirectory(propellant)
add_subdirectory(thrust)
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # 7. Rewrite the root blueprint: pull every subsystem in and forge SpecSheet from
  #    Ship.cxx plus the shared list the subsystems gathered.
  cat > "$home/CMakeLists.txt" <<'EOF'
# CMakeLists.txt -- the ship's blueprint.
#
# The ship is decomposed into four sub-projects. Each one contributes its parts to
# a shared list (SHIP_SOURCES) via set(... PARENT_SCOPE); add_subdirectory() walks
# the tree so every part is collected once, and the root forges SpecSheet from
# Ship.cxx plus that shared list.
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

# Output standard (from mission 02): lay the finished ship down in build/bin/.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# The entry program finds every part by its bare header name, so the build must
# locate each part wherever it is filed: the source root (for the shared ShipPart.h)
# plus every subsystem directory -- including propulsion's three sub-subsystems.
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

  # --- Grade the worked solution (the same grade the student runs) ---
  # Sourcing check.sh runs its grade in place; the exit code is the grade result.
  # check.sh lives in the mission directory (not on the student's bench), so load
  # it from the script's own location.
  echo
  echo "Reference decomposition written; running the grade..."
  echo
  source "$(dirname "${BASH_SOURCE[0]}")/check.sh"
  local grade_rc=$?

  if [ "$grade_rc" -eq 0 ]
  then
    echo
    echo "Reference solution passes the grade: build/bin/SpecSheet forges with all"
    echo "ten parts across the four sub-projects."
  else
    echo
    echo "ERROR: the reference solution FAILED the grade (exit $grade_rc)."
  fi
  return "$grade_rc"
}

_mission_auto
