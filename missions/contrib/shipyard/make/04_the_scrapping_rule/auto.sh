# Mission 04 -- The Scrapping Rule
#
# auto.sh: auto-completes the mission and then grades it. Sourced by "gsh auto".
# Mainly a development aid; not shipped in distribution archives.
#
# The student's only deliverable is the Makefile, so auto.sh writes the worked
# reference Makefile -- the seeded propeller build with the two additions the
# mission asks for: a `.PHONY: clean all` declaration and a re-runnable `clean`
# rule that removes every artifact.

_mission_auto() {
  {
    printf '# Base rocket work order -- Mission 04: The Scrapping Rule.\n'
    printf '#\n'
    printf '# Solved reference: every compile rule declares its prerequisites (mission\n'
    printf '# 03), plus the two additions this mission asks for -- a .PHONY declaration\n'
    printf '# covering both meta-targets, and a re-runnable clean rule.\n'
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

  # Forge the whole base rocket.
  make -C "$GSH_HOME" all >/dev/null 2>&1

  # Grade.
  gsh check
}

_mission_auto
