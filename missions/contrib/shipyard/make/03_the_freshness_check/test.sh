# Mission 03 -- The Freshness Check
#
# test.sh: self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails on the seeded, broken
# Makefile and passes once the broken rule is fixed. A mission whose test.sh
# cannot show both directions is not done.
#
# The grader intentionally mutates the bench (it swaps a source and deletes an
# artifact while it grades), so the bench is re-seeded before each assertion:
# the grader's mutations must not bleed from the "fails" phase into the "passes"
# phase.

_mission_test() {
  # Test 1: the seeded Makefile has the broken CombustionChamber.o rule (no
  # prerequisites). The grader must FAIL.
  . "$MISSION_DIR/init.sh"
  gsh assert check false

  # Test 2: fix the one broken rule -- CombustionChamber.o now declares its real
  # prerequisites. The grader must PASS. Re-seed first: the grader above left the
  # bench in a mutated state (it swapped a source), which would make this phase's
  # freshness checks meaningless.
  . "$MISSION_DIR/init.sh"
  {
    printf 'all: Propeller\n'
    printf 'Propeller: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\tg++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\nCombustionChamber.o: CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\nFuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\nBurner.o: Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -c Burner.cxx\n'
  } > "$GSH_HOME/Makefile"
  make -C "$GSH_HOME" all >/dev/null 2>&1
  gsh assert check true
}

_mission_test
