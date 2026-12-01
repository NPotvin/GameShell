# Mission 02 -- The Many Work Orders
#
# test.sh: self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails while the bench is seeded
# (only the chamber compile rule and the propeller's code, no `all:`) and passes
# once the fuel tank, the burner, and the propeller are linked into one `all:`
# target. The components are provided by init.sh; the student's only deliverable
# is the Makefile, so test.sh writes only Makefile rules. A mission whose test.sh
# cannot show both directions is not done.

_mission_test() {
  # Test 1: the seeded Makefile holds only the combustion chamber compile rule
  # and TODO notes -- there is no `all:` rule, and the fuel tank and burner rules
  # are missing. "make all" builds nothing, so no base rocket is forged, and the
  # check must FAIL.
  gsh assert check false

  # Test 2: the worked solution compiles the fuel tank and the burner, links the
  # propeller (which depends on the three compiled components -- an inter-target
  # dependency), and adds the `all:` target. "make all" compiles every component
  # and links the propeller, which forges the base rocket, so the check must PASS.
  {
    printf 'FuelTank.o: FuelTank.cxx FuelTank.h\n\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf 'Burner.o: Burner.cxx Burner.h\n\tg++ -std=c++17 -c Burner.cxx\n'
    printf 'Propeller: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\tg++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf 'all: Propeller\n'
  } >> "$GSH_HOME/Makefile"

  gsh assert check true
}

_mission_test
