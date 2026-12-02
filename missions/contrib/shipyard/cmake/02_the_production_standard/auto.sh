# Mission 02 -- The Production Standard
#
# auto.sh -- the worked solution. Fills in the seeded stub CMakeLists.txt with the
# production standard: a pinned C++ standard, warnings on, and the artifact laid
# down in the standard location build/bin/. Then forges it with an out-of-source
# build. Sourced by "gsh auto" as the reference solution; not part of the student
# play path and not shipped in distribution archives.

_mission_auto() {
  local home="$GSH_HOME"

  # Safety: never touch any file unless GSH_HOME is set and non-empty.
  if [ -z "$home" ]
  then
    echo "Auto failed: GSH_HOME is not set." >&2
    return 1
  fi

  # The worked standard: pin the language, turn on warnings, and standardize the
  # output location. The standard is pinned (not left to the compiler default) so
  # every fabricator builds identically; warnings make the build loud; the
  # RUNTIME_OUTPUT_DIRECTORY lays the finished ship down in build/bin/.
  cat > "$home/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

# Pin the language so every fabricator builds identically.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Warn loudly; a production build surfaces every warning.
add_compile_options(-Wall -Wextra)

# Standardize where the line lays down the finished ship.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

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
