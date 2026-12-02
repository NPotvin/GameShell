# Mission 01 -- The First Blueprint
#
# auto.sh -- the worked solution. Fills in the seeded stub CMakeLists.txt: a
# project() and a single add_executable() listing every ship part, then forges it
# with an out-of-source build. Sourced by "gsh auto" as the reference solution;
# not part of the student play path and not shipped in distribution archives.

_mission_auto() {
  local home="$GSH_HOME"

  # Safety: never touch any file unless GSH_HOME is set and non-empty.
  if [ -z "$home" ]
  then
    echo "Auto failed: GSH_HOME is not set." >&2
    return 1
  fi

  # The worked blueprint: declare the project, then one add_executable that lists
  # every ship part -- the entry program plus all eight components. One target,
  # one line. The C++ standard stays unset on purpose; making it explicit is
  # next mission's job.
  cat > "$home/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

add_executable(SpecSheet
  Propeller.cxx
  CombustionChamber.cxx
  FuelTank.cxx
  Burner.cxx
  NoseCone.cxx
  Fins.cxx
  Booster.cxx
  LandingLegs.cxx
  Cockpit.cxx
)
EOF

  # Forge it with an out-of-source build, like the Workshop taught.
  cmake -S "$home" -B "$home/build" && cmake --build "$home/build"
}

_mission_auto
