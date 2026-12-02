# Mission 07 -- The Shake Test
#
# check.sh -- the grade. Sourced when the player runs "gsh check". It grades the
# ship's shake test: the student adds enable_testing() and at least one add_test() so
# `ctest` runs an automated check of the ship and it passes.
#
# check.sh never reads the blueprints: it configures, builds, runs ctest, and inspects
# the result. The grade distinguishes the failure modes:
#
#   * `ctest` finds no tests (no enable_testing(), or enable_testing() without an
#     add_test()) -> "No tests were found" -> grader fails.
#   * a registered test fails (the ship did not run, or its output did not match the
#     test's PASS_REGULAR_EXPRESSION) -> `ctest` exits non-zero -> grader fails.
#   * a registered test passes under `ctest` -> grader passes.
#
# The grade returns 0 only when a shake test is registered and passing, with a targeted
# message naming the first property that is missing.

die() { echo "$1" >&2; }

_mission_check() {
  local home="$GSH_HOME"
  local cm="$home/CMakeLists.txt"

  # A RETURN trap tears the build dir down no matter how this function leaves -- a
  # passed grade (return 0) or a failed one (return 1) -- so the bench is clean for the
  # student's next run.
  trap 'rm -rf -- "$GSH_HOME/build" 2>/dev/null' RETURN

  # The shake test needs the build generator and the test runner. (init.sh already
  # asserts this, but a self-contained check is cheaper to debug than a mystery error.)
  if ! command -v cmake >/dev/null 2>&1
  then
    die "The shake test needs the build generator (cmake), which is not on your PATH."
    return 1
  fi
  if ! command -v ctest >/dev/null 2>&1
  then
    die "The shake test needs the test runner (ctest), which is not on your PATH."
    return 1
  fi

  if [ ! -f "$cm" ]
  then
    die "There is no CMakeLists.txt on the bench. Restart the mission to seed one."
    return 1
  fi

  # ---- Configure + build the ship (it is already welded from missions 05/06) ----
  # Clean stale build artifacts so each grade builds fresh. Do NOT touch the
  # student's CMakeLists.txt -- that is the deliverable being graded.
  rm -rf -- "$home/build"
  local cfg_out build_out cfg_rc build_rc
  cfg_out="$(cmake -S "$home" -B "$home/build" 2>&1)"; cfg_rc=$?
  if [ "$cfg_rc" -ne 0 ]
  then
    die "cmake could not configure the ship. The errors above are why."
    printf '%s\n' "$cfg_out" | tail -n 15 >&2
    return 1
  fi
  build_out="$(cmake --build "$home/build" 2>&1)"; build_rc=$?
  if [ "$build_rc" -ne 0 ]
  then
    die "The fabrication line could not build the ship. The errors above are why."
    printf '%s\n' "$build_out" | tail -n 20 >&2
    return 1
  fi

  # ---- Run the shake test (ctest) ----
  # `ctest` exits non-zero both when a test fails and when no test is registered, so
  # capture the output and parse which case hit it for a targeted message.
  local test_out test_rc
  test_out="$(ctest --test-dir "$home/build" --output-on-failure 2>&1)"; test_rc=$?

  # Case A: nothing was made testable (no enable_testing(), or no add_test()).
  if printf '%s\n' "$test_out" | grep -q "No tests were found"
  then
    die "ctest found no tests: the ship has not been made testable."
    die "Enable the test runner and register at least one test:"
    die "    enable_testing()"
    die "    add_test(NAME ship_runs COMMAND SpecSheet)"
    die '    set_tests_properties(ship_runs PROPERTIES PASS_REGULAR_EXPRESSION "H.M.S. SPEC SHEET")'
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi

  # Case B: a registered test is failing (the ship did not run, or its output did not
  # match the test's PASS_REGULAR_EXPRESSION).
  if [ "$test_rc" -ne 0 ]
  then
    die "The shake test failed: `ctest` exited non-zero. The errors above are why."
    die "A registered test is failing -- either the ship did not run, or its output"
    die "did not match the test's PASS_REGULAR_EXPRESSION."
    die "Fix the test (or the ship), then re-run 'gsh check'."
    printf '%s\n' "$test_out" | tail -n 15 >&2
    return 1
  fi

  # Case C: ctest reported success but no test actually ran. Guard against an empty
  # suite slipping through on a quirky ctest build.
  if ! printf '%s\n' "$test_out" | grep -qi "tests passed"
  then
    die "ctest reported success but no test actually ran. Register a real test:"
    die "    enable_testing()"
    die "    add_test(NAME ship_runs COMMAND SpecSheet)"
    die '    set_tests_properties(ship_runs PROPERTIES PASS_REGULAR_EXPRESSION "H.M.S. SPEC SHEET")'
    return 1
  fi

  echo
  echo "The ship passes its shake test: enable_testing() plus add_test(NAME ship_runs"
  echo "COMMAND SpecSheet, with set_tests_properties() checking the banner, registered a"
  echo "test that runs the ship under ctest and it passed."
  echo

  # The RETURN trap tears the build dir down no matter how this function leaves, so the
  # bench is clean for the student's next run.

  return 0
}

_mission_check
