# Mission 04 -- Welding the Subsystem
#
# auto.sh -- the worked solution. On top of the seeded bench it turns propulsion
# into a STATIC library (with a namespaced alias) and welds it into the ship with
# target_link_libraries(). It then runs the grade to prove the reference passes.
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

  # --- 1. Turn propulsion into a static library with a namespaced alias ---
  # A real target cannot carry a :: in its name, so the library is named
  # propulsion and the qualified name is layered on as an ALIAS for linking.
  cat > "$home/propulsion/CMakeLists.txt" <<'EOF'
# propulsion subsystem -- now a proper static library, welded into the ship.
#
# The four propulsion sources become a static library. A real target cannot carry
# a :: in its name, so the library is named propulsion and a namespaced alias,
# propulsion::propulsion, is layered on top for linking.
add_library(propulsion STATIC
  combustion/CombustionChamber.cxx
  combustion/Burner.cxx
  propellant/FuelTank.cxx
  thrust/Booster.cxx
)
add_library(propulsion::propulsion ALIAS propulsion)
EOF

  # --- 2. Weld the library into the ship by its namespaced target ---
  cat >> "$home/CMakeLists.txt" <<'EOF'

# Weld the propulsion library into the ship by its namespaced target.
target_link_libraries(SpecSheet propulsion::propulsion)
EOF

  # --- Grade the worked solution (the same grade the student runs) ---
  echo
  echo "Reference weld written; running the grade..."
  echo
  source "$(dirname "${BASH_SOURCE[0]}")/check.sh"
  local grade_rc=$?

  if [ "$grade_rc" -eq 0 ]
  then
    echo
    echo "Reference solution passes the grade: propulsion is a static library"
    echo "welded into SpecSheet by target_link_libraries(SpecSheet"
    echo "propulsion::propulsion)."
  else
    echo
    echo "ERROR: the reference solution FAILED the grade (exit $grade_rc)."
  fi
  return "$grade_rc"
}

_mission_auto
