# Mission 03 -- The Subsystem Workshop
#
# test.sh -- self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails without a solution and passes
# with one -- and that each near-miss (a missing or broken piece of decomposition)
# also fails. A mission whose test.sh cannot show all directions is not done.
#
# It drives the grade by sourcing check.sh into a freshly seeded bench (no
# interactive gsh: gsh is interactive and cannot be driven in a headless harness).
# Each assertion runs against its own clean bench and restores the seed before the
# next one.

_mission_test() {
  export GSH_HOME="$(dirname "${BASH_SOURCE[0]}")"
  local home="$GSH_HOME"
  local rc=0
  local s

  # Run the grade and capture its exit status (0 = pass, non-zero = fail).
  grade() { source "$home/check.sh" >/dev/null 2>&1; echo $?; }

  # --- 1. Seed-fail: the seed leaves every part loose on one flat bench, so the
  # ship is not decomposed -> the grade must fail (Test 1, and the build).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: seed should fail the grade (got a pass)"; rc=1
  else echo "PASS: seed (nothing decomposed) fails the grade"; fi

  # --- 2. Solution-pass: the worked reference decomposition must pass the grade.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/auto.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "PASS: worked reference decomposition passes the grade"
  else echo "FAIL: worked reference should pass the grade (got $s)"; rc=1; fi

  # --- 3. Near-miss-fail: a bought subsystem left un-extended (the parachute
  # removed) -> the grade must fail (Test 2).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  rm -f -- "$home/landing/Parachute.cxx"
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: incomplete bought subsystem should fail (got a pass)"; rc=1
  else echo "PASS: incomplete bought subsystem fails the grade"; fi

  # --- 4. Near-miss-fail: propulsion not nested (combustion/ removed) -> the
  # grade must fail (Test 3).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  rm -rf -- "$home/propulsion/combustion"
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: flat propulsion should fail (got a pass)"; rc=1
  else echo "PASS: propulsion not nested fails the grade"; fi

  # --- 5. Near-miss-fail: a part left loose on the root bench (FuelTank.cxx
  # copied back to the root) -> the grade must fail (Test 4).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  cp -f -- "$home/propulsion/propellant/FuelTank.cxx" "$home/FuelTank.cxx"
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: part on the root bench should fail (got a pass)"; rc=1
  else echo "PASS: part loose on the root bench fails the grade"; fi

  # --- 6. Near-miss-fail: a subsystem wired but a part not contributed (the
  # medbay line stripped from crew/) -> the build fails (Test 5).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  # Drop the medbay contribution from the crew subsystem's blueprint.
  local crew_mk="$home/crew/CMakeLists.txt"
  sed -i '/Medbay.cxx/d' "$crew_mk"
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: un-wired part should fail the build (got a pass)"; rc=1
  else echo "PASS: un-contributed part fails the grade"; fi

  # Leave the bench clean: stub restored, no build directory.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1

  if [ "$rc" = 0 ]; then echo "Mission 03 validation passed."; fi
  return "$rc"
}

_mission_test
