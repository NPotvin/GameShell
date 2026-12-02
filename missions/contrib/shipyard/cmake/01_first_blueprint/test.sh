# Mission 01 -- The First Blueprint
#
# test.sh -- self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails without a solution and passes
# with one -- and that a near-miss also fails. A mission whose test.sh cannot show
# all three directions is not done.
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

  # --- 1. Seed-fail: the seeded stub CMakeLists.txt has no target, so the build
  # produces no executable -> the grade must fail.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: seeded stub should fail the grade (got a pass)"; rc=1
  else echo "PASS: seeded stub (no target) fails the grade"; fi

  # --- 2. Solution-pass: the worked reference CMakeLists.txt must pass the grade.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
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
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "PASS: worked reference CMakeLists.txt passes the grade"
  else echo "FAIL: worked reference CMakeLists.txt should pass the grade (got $s)"; rc=1; fi

  # --- 3. Near-miss-fail: add_executable() that omits one part builds nothing:
  # the link fails (undefined reference), so the grade must fail. A partial
  # project cannot forge the whole ship.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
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
)
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: near-miss CMakeLists.txt should fail the grade (got a pass)"; rc=1
  else echo "PASS: near-miss CMakeLists.txt (a part omitted) fails the grade"; fi

  # Leave the bench clean: stub restored, no build directory.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1

  if [ "$rc" = 0 ]; then echo "Mission 01 validation passed."; fi
  return "$rc"
}

_mission_test
