# Mission 00 -- The Fabrication Rig
#
# test.sh -- harness validation. It sources the scripts (no interactive gsh; gsh
# is interactive and cannot be driven in a headless harness). Each assertion runs
# against a freshly seeded bench and cleans up after itself. It enforces the three
# directions the grade must hold:
#
#   1. The seeded bench (no CMakeLists.txt) FAILS the grade.
#   2. The worked solution (auto.sh) PASSES the grade.
#   3. A near-miss -- add_executable() that omits one component -- FAILS the grade
#      (a partial project cannot link the whole ship).

_mission_test() {
  export GSH_HOME="$(dirname "${BASH_SOURCE[0]}")"
  local home="$GSH_HOME"
  local rc=0
  local s

  # Run the grade and capture its exit status (0 = pass, non-zero = fail).
  grade() { source "$home/check.sh" >/dev/null 2>&1; echo $?; }

  # --- 1. Seed-fail: no CMakeLists.txt -> the grade must fail.
  rm -rf -- "$home/build"; rm -f -- "$home"/*.o "$home"/SpecSheet "$home"/CMakeLists.txt
  source "$home/init.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: seeded bench should fail the grade (got a pass)"; rc=1
  else echo "PASS: seeded bench (no CMakeLists.txt) fails the grade"; fi

  # --- 2. Solution-pass: the worked solution must pass the grade.
  source "$home/auto.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "PASS: worked solution passes the grade"
  else echo "FAIL: worked solution should pass the grade (got $s)"; rc=1; fi

  # --- 3. Near-miss-fail: add_executable() missing one component must fail.
  rm -rf -- "$home/build"; rm -f -- "$home"/*.o "$home"/SpecSheet "$home"/CMakeLists.txt
  source "$home/init.sh" >/dev/null 2>&1
  cat > "$home/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
# Deliberately drops Cockpit.cxx -> link fails (undefined reference to Cockpit::str()).
add_executable(SpecSheet
  Propeller.cxx
  CombustionChamber.cxx
  FuelTank.cxx
  Burner.cxx
  NoseCone.cxx
  Fins.cxx
  Booster.cxx
  LandingLegs.cxx
)
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: near-miss CMakeLists.txt should fail the grade (got a pass)"; rc=1
  else echo "PASS: near-miss CMakeLists.txt (missing a part) fails the grade"; fi

  # Leave the bench clean: no CMakeLists.txt, no build directory.
  rm -rf -- "$home/build"; rm -f -- "$home"/*.o "$home"/SpecSheet "$home"/CMakeLists.txt

  if [ "$rc" = 0 ]; then echo "Mission 00 validation passed."; fi
  return "$rc"
}

_mission_test
