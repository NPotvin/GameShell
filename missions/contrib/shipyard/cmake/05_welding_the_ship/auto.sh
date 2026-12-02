# Mission 05 -- Welding the Ship
#
# auto.sh -- the worked solution. On top of the seeded bench it turns the three
# remaining subsystems (airframe, landing, crew) into namespaced static libraries
# with a PUBLIC interface, following propulsion's example, and welds all of them
# into the ship by their qualified names. It then runs the grade to prove the
# reference passes.
#
# Sourced by "gsh auto" as the reference solution; not part of the student play
# path and not shipped in distribution archives.

_mission_auto() {
  local home="$GSH_HOME"

  # Safety: never touch any file unless GSH_HOME is set and non-empty.
  if [ -z "$home" ]
  then
    echo "Auto failed: GSH_HOME is not set." >&2
    return 1
  fi

  # --- 1. Turn each remaining subsystem into a namespaced static library with a
  # PUBLIC interface. A real target cannot carry a :: in its name, so the library
  # is named <subsystem> and the qualified name is layered on as an ALIAS for
  # linking. The PUBLIC include makes the subsystem's own parts -- and the shared
  # ShipPart.h at the root -- flow through the link to the ship.

  cat > "$home/airframe/CMakeLists.txt" <<'EOF'
# airframe subsystem -- now a namespaced static library, welded into the ship.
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

  cat > "$home/landing/CMakeLists.txt" <<'EOF'
# landing subsystem -- now a namespaced static library, welded into the ship.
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

  cat > "$home/crew/CMakeLists.txt" <<'EOF'
# crew subsystem -- now a namespaced static library, welded into the ship.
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

  # --- 2. Weld the three libraries into the ship by their qualified names
  # (propulsion::propulsion is already linked by the seeded blueprint).
  cat >> "$home/CMakeLists.txt" <<'EOF'

# Weld the remaining subsystems into the ship by their namespaced targets.
target_link_libraries(SpecSheet
  airframe::airframe
  landing::landing
  crew::crew
)
EOF

  # --- Grade the worked solution (the same grade the student runs).
  echo
  echo "Reference welds written; running the grade..."
  echo
  source "$(dirname "${BASH_SOURCE[0]}")/check.sh"
  local grade_rc=$?

  if [ "$grade_rc" -eq 0 ]
  then
    echo
    echo "Reference solution passes the grade: airframe, landing and crew are
namespaced static libraries with PUBLIC interfaces, welded into SpecSheet by
target_link_libraries(SpecSheet propulsion::propulsion airframe::airframe
landing::landing crew::crew)."
  else
    echo
    echo "ERROR: the reference solution FAILED the grade (exit $grade_rc)."
  fi
  return "$grade_rc"
}

_mission_auto
