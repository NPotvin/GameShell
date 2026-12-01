# Mission 04 -- The Scrapping Rule
#
# test.sh: self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails on the seeded Makefile (no
# .PHONY, no clean rule) and passes once the two additions the mission asks for
# are in place. A mission whose test.sh cannot show both directions is not done.
#
# The grader mutates the bench (it drops trap files and rebuilds while it grades),
# so the bench is re-seeded before each assertion: the grader's mutations must
# not bleed from the "fails" phase into the "passes" phase.

_mission_test() {
  # Test 1: the seeded Makefile has no .PHONY and no clean rule. The grader must
  # FAIL -- a `make clean` against the stale `clean` file does nothing.
  . "$MISSION_DIR/init.sh"
  gsh assert check false

  # Test 2: add the two things the mission asks for -- a `.PHONY: clean all`
  # declaration and a re-runnable `clean` rule that removes every artifact. The
  # grader must PASS. Re-seed first: the grader above left the bench in a
  # mutated state.
  . "$MISSION_DIR/init.sh"
  {
    printf '# Base rocket work order -- Mission 04: The Scrapping Rule.\n'
    printf '#\n'
    printf '# Solved: compile rules declare their prerequisites, plus\n'
    printf '.PHONY: clean all and a re-runnable clean rule.\n'
    printf '\n'
    printf 'all: Propeller\n'
    printf '\n'
    printf 'Propeller: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\tg++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\n'
    printf 'CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\n'
    printf 'FuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\n'
    printf 'Burner.o: Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -c Burner.cxx\n'
    printf '\n'
    printf '.PHONY: clean all\n'
    printf '\n'
    printf 'clean:\n'
    printf '\trm -f Propeller CombustionChamber.o FuelTank.o Burner.o\n'
  } > "$GSH_HOME/Makefile"

  # Forge the whole base rocket before grading.
  make -C "$GSH_HOME" all >/dev/null 2>&1
  gsh assert check true
}

_mission_test
