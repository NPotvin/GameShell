# Mission 02 -- The Many Work Orders
#
# auto.sh: auto-completes the mission and then grades it. Sourced by
# "gsh auto". Mainly a development aid; not shipped in distribution archives.
#
# The student's only deliverable is the Makefile, so auto.sh writes the full
# worked Makefile: the seeded chamber compile rule plus rules to compile the
# fuel tank and the burner, to link the propeller from the three components, and
# the `all:` target.

_mission_auto() {
  {
    printf '# Base rocket work order -- Mission 02.\n'
    printf '#\n'
    printf '# The fuel tank, the burner and the propeller are all provided on the\n'
    printf '# bench; this Makefile is the whole instruction sheet.\n'
    printf '\n'
    printf '# ---- already forged (Mission 01) ----\n'
    printf 'CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\n'
    printf '# ---- [1] the fuel tank ----\n'
    printf 'FuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\n'
    printf '# ---- [2] the burner ----\n'
    printf 'Burner.o: Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -c Burner.cxx\n'
    printf '\n'
    printf '# ---- [3] assemble the propeller ----\n'
    printf 'Propeller: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\tg++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\n'
    printf 'all: Propeller\n'
  } > "$GSH_HOME/Makefile"

  # Forge the whole base rocket.
  make -C "$GSH_HOME" all >/dev/null 2>&1

  # Grade.
  gsh check
}

_mission_auto
