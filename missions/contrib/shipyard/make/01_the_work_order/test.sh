# Mission 01 -- The Work Order
#
# test.sh: self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails without a solution and
# passes with one. A mission whose test.sh cannot show both directions is not
# done.

_mission_test() {
  # Test 1: the seeded Makefile holds only a TODO comment -- no rule. "make"
  # builds nothing, so there is no artifact, and the check must FAIL.
  rm -f -- "$GSH_HOME/CombustionChamber"
  gsh assert check false

  # Test 2: a correct single-rule Makefile. "make" builds the artifact, which
  # genuinely runs, so the check must PASS.
  printf 'CombustionChamber: main.cxx CombustionChamber.cxx CombustionChamber.h\n\tg++ -std=c++17 -o CombustionChamber main.cxx CombustionChamber.cxx\n' > "$GSH_HOME/Makefile"
  gsh assert check true
}

_mission_test
