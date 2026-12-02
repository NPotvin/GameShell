# Mission 02 -- The Production Standard
#
# test.sh -- self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails without a solution and passes
# with one -- and that each near-miss (a missing standard) also fails. A mission
# whose test.sh cannot show all directions is not done.
#
# It drives the grade by sourcing check.sh into a freshly seeded bench (no
# interactive gsh: gsh is interactive and cannot be driven in a headless harness).
# Each assertion runs against its own clean bench and cleans up after itself.

_mission_test() {
  export GSH_HOME="$(dirname "${BASH_SOURCE[0]}")"
  local home="$GSH_HOME"
  local rc=0
  local s

  # Run the grade and capture its exit status (0 = pass, non-zero = fail).
  grade() { source "$home/check.sh" >/dev/null 2>&1; echo $?; }

  # The worked reference: all three standards, then forge it.
  reference() {
    cat > "$home/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_compile_options(-Wall -Wextra)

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
  }

  # --- 1. Seed-fail: the seeded stub builds, but lacks every standard -> the
  # grade must fail (the standard pin is missing).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: seeded stub should fail the grade (got a pass)"; rc=1
  else echo "PASS: seeded stub (no standard) fails the grade"; fi

  # --- 2. Solution-pass: the worked reference must pass the grade.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  reference
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "PASS: worked reference passes the grade"
  else echo "FAIL: worked reference should pass the grade (got $s)"; rc=1; fi

  # --- 3. Near-miss-fail: the standard and the output location are set, but the
  # warnings are missing -> the grade must fail at the warnings check.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  cat > "$home/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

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
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: no-warnings near-miss should fail the grade (got a pass)"; rc=1
  else echo "PASS: missing warnings near-miss fails the grade"; fi

  # --- 4. Near-miss-fail: the standard and the warnings are set, but the output
  # location is not standardized -> the grade must fail at the output check.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  cat > "$home/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_compile_options(-Wall -Wextra)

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
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: no-output near-miss should fail the grade (got a pass)"; rc=1
  else echo "PASS: missing output-standard near-miss fails the grade"; fi

  # Leave the bench clean: stub restored, no build directory.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1

  if [ "$rc" = 0 ]; then echo "Mission 02 validation passed."; fi
  return "$rc"
}

_mission_test
