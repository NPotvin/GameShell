# Mission 07 -- The Shake Test
#
# auto.sh -- the worked solution. On top of the seeded (welded) ship it enables CMake's
# test runner and registers a shake test that runs the ship and checks its banner via
# PASS_REGULAR_EXPRESSION. It then grades via check.sh to prove the reference passes.
#
# Sourced by "gsh auto" as the reference solution; not part of the student play
# path and not shipped in distribution archives.

_mission_auto() {
  local home="$GSH_HOME"

  # Safety: never touch any file unless GSH_HOME is set and non-empty.
  if [ -z "$home" ]
  then
    echo "Auto failed: GSH_HOME is not set." >&2
    return 1
  fi

  # Enable the test runner and register the shake test. enable_testing() makes ctest
  # active for the project; add_test() runs the built SpecSheet (the target name
  # resolves to its built path); set_tests_properties() makes the test pass only if the
  # ship's output contains the banner. PASS_REGULAR_EXPRESSION is a test property, set
  # here -- it is not a keyword argument of add_test().
  cat >> "$home/CMakeLists.txt" <<'EOF'

# Shake test: enable the test runner and register a test that runs the ship and checks
# its banner.
enable_testing()
add_test(NAME ship_runs
  COMMAND SpecSheet
)
set_tests_properties(ship_runs PROPERTIES
  PASS_REGULAR_EXPRESSION "H.M.S. SPEC SHEET"
)
EOF

  # Grade the worked solution (the same grade the student runs).
  echo
  echo "Shake test added; running the grade..."
  echo
  source "$(dirname "${BASH_SOURCE[0]}")/check.sh"
  local grade_rc=$?

  if [ "$grade_rc" -eq 0 ]
  then
    echo
    echo "Reference solution passes the grade: enable_testing() plus add_test(NAME"
    echo "ship_runs COMMAND SpecSheet) with set_tests_properties() checking the banner"
    echo "registers a test that runs the ship under ctest and it passes."
  else
    echo
    echo "ERROR: the reference solution FAILED the grade (exit $grade_rc)."
  fi
  return "$grade_rc"
}

_mission_auto
