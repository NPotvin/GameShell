# Mission 07 -- The Shake Test
#
# test.sh -- self-verifying grader. Sourced by "gsh test" (debug mode only). It proves
# its own check.sh: the grade fails when testing is not wired up and passes when a shake
# test is registered and passing -- and that each near-miss (forgetting enable_testing(),
# forgetting add_test(), or a registered test that fails) also fails. A mission whose
# test.sh cannot show all directions is not done.
#
# It drives the grade by sourcing check.sh into a freshly seeded bench (no interactive
# gsh: gsh is interactive and cannot be driven in a headless harness). Each assertion
# runs against its own clean bench and restores the seed after.

_mission_test() {
  export GSH_HOME="$(dirname "${BASH_SOURCE[0]}")"
  local home="$GSH_HOME"
  local rc=0
  local s

  # Run the grade and capture its exit status (0 = pass, non-zero = fail).
  grade() { source "$home/check.sh" >/dev/null 2>&1; echo $?; }

  # --- 1. Seed-fail: the seeded ship has no enable_testing() and no add_test() ->
  # `ctest` finds no tests -> the grade must fail.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: no testing should fail the grade (got a pass)"; rc=1
  else echo "PASS: the seeded ship with no enable_testing()/add_test() fails the grade"; fi

  # --- 2. Solution-pass: seed the welded ship, then the worked reference (enable
  # testing + a passing add_test with a banner check) must pass the grade. auto.sh
  # appends the test, so re-seed first.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "PASS: worked reference (enable_testing + add_test + banner check) passes the grade"
  else echo "FAIL: worked reference should pass the grade (got $s)"; rc=1; fi

  # --- 3. Near-miss-fail: enable_testing() but no add_test() -> `ctest` finds no tests
  # -> the grade must fail.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  printf 'enable_testing()\n' >> "$home/CMakeLists.txt"
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: enable_testing() without add_test() should fail the grade (got a pass)"; rc=1
  else echo "PASS: enable_testing() without add_test() fails the grade"; fi

  # --- 4. Near-miss-fail: add_test() but no enable_testing() -> `ctest` finds no tests
  # -> the grade must fail.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  cat >> "$home/CMakeLists.txt" <<'EOF'
add_test(NAME ship_runs
  COMMAND SpecSheet
)
set_tests_properties(ship_runs PROPERTIES
  PASS_REGULAR_EXPRESSION "H.M.S. SPEC SHEET"
)
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: add_test() without enable_testing() should fail the grade (got a pass)"; rc=1
  else echo "PASS: add_test() without enable_testing() fails the grade"; fi

  # --- 5. Near-miss-fail: a registered test whose expectation is wrong (a
  # PASS_REGULAR_EXPRESSION the ship's output cannot match) -> `ctest` exits non-zero
  # -> the grade must fail.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  cat >> "$home/CMakeLists.txt" <<'EOF'
enable_testing()
add_test(NAME ship_runs COMMAND SpecSheet)
set_tests_properties(ship_runs PROPERTIES PASS_REGULAR_EXPRESSION "nevermatchxyz")
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: a test with an impossible banner check should fail the grade (got a pass)"; rc=1
  else echo "PASS: a registered test with a failing banner check is caught by ctest"; fi

  # Leave the bench clean: seed restored, no build directory.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1

  if [ "$rc" = 0 ]; then echo "Mission 07 validation passed."; fi
  return "$rc"
}

_mission_test
