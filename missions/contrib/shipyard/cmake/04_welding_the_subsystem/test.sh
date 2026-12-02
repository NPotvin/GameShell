# Mission 04 -- Welding the Subsystem
#
# test.sh -- self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails without a solution and passes
# with one -- and that each near-miss (propulsion not a library, or welded but not
# linked) also fails. A mission whose test.sh cannot show all directions is not
# done.
#
# It drives the grade by sourcing check.sh into a freshly seeded bench (no
# interactive gsh: gsh is interactive and cannot be driven in a headless harness).
# Each assertion runs against its own clean bench and restores the seed after.

_mission_test() {
  export GSH_HOME="$(dirname "${BASH_SOURCE[0]}")"
  local home="$GSH_HOME"
  local rc=0
  local s

  # Run the grade and capture its exit status (0 = pass, non-zero = fail).
  grade() { source "$home/check.sh" >/dev/null 2>&1; echo $?; }

  # --- 1. Seed-fail: propulsion still contributes its sources to the root build,
  # so there is no library artifact -> the grade must fail (Test 1).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: seeded propulsion (no library) should fail the grade (got a pass)"; rc=1
  else echo "PASS: propulsion as plain sources (no library) fails the grade"; fi

  # --- 2. Solution-pass: seed the bench, then the worked reference (propulsion a
  # STATIC library welded in by namespaced target) must pass the grade (Tests 2
  # and 4). auto.sh welds on top of the seeded bench, so re-seed first.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "PASS: worked reference (propulsion library, linked) passes the grade"
  else echo "FAIL: worked reference should pass the grade (got $s)"; rc=1; fi

  # --- 3. Near-miss-fail: the reference, but the target_link_libraries call is
  # deleted -> the ship no longer links (an unresolved propulsion symbol) -> the
  # grade must fail (Test 3: the dependency must be real, not coincidental).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  sed -i '/target_link_libraries/d' "$home/CMakeLists.txt"
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: link removed should fail the grade (got a pass)"; rc=1
  else echo "PASS: deleting the weld (target_link_libraries) fails the grade"; fi

  # --- 4. Near-miss-fail: propulsion is made a library, but the root never links
  # it -> the ship does not link (undefined propulsion symbols) -> the grade must
  # fail. Making the library without welding it is not enough.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  cat > "$home/propulsion/CMakeLists.txt" <<'EOF'
add_library(propulsion STATIC
  combustion/CombustionChamber.cxx
  combustion/Burner.cxx
  propellant/FuelTank.cxx
  thrust/Booster.cxx
)
add_library(propulsion::propulsion ALIAS propulsion)
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: library not linked should fail the grade (got a pass)"; rc=1
  else echo "PASS: a library that is not linked fails the grade"; fi

  # Leave the bench clean: seed restored, no build directory.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1

  if [ "$rc" = 0 ]; then echo "Mission 04 validation passed."; fi
  return "$rc"
}

_mission_test
