# Mission 00 -- The Fabrication Rig
#
# auto.sh -- the worked solution. Seeds a CMakeLists.txt that declares the project
# and a single executable target listing every ship part, then forges it with an
# out-of-source build (the Workshop workflow). Sourced by the grade as the
# reference solution; it leaves no build artifacts behind beyond build/.

_mission_auto() {
  local home="$GSH_HOME"

  # Safety: never touch any file unless GSH_HOME is set and non-empty.
  if [ -z "$GSH_HOME" ]
  then
    echo "Auto failed: GSH_HOME is not set." >&2
    return 1
  fi

  local makelists="$home/CMakeLists.txt"

  # Write the CMakeLists.txt: a project(), a C++17 standard, and one
  # add_executable that lists every ship part -- the entry program plus all eight
  # components. One target, one line. This is the "forty rules" collapsed to one.
  cat > "$makelists" <<'EOF'
cmake_minimum_required(VERSION 3.16)
project(Propeller LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# The entry program and every ship part it assembles -- one target, one line.
add_executable(Propeller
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
