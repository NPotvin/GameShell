# Mission 03 -- The Freshness Check
#
# auto.sh: auto-completes the mission and then grades it. Sourced by "gsh auto".
# Mainly a development aid; not shipped in distribution archives.
#
# The student's only deliverable is the Makefile, so auto.sh writes the worked
# Makefile -- the Mission-02 propeller build with the one break fixed: the
# CombustionChamber.o rule now declares its real prerequisites.

_mission_auto() {
  {
    printf '# Base rocket work order -- Mission 03.\n'
    printf '#\n'
    printf '# Fixed: the CombustionChamber.o rule now declares its real\n'
    printf '# prerequisites, so make tracks the combustion chamber and rebuilds\n'
    printf '# it only when its source or header changes.\n'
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
  } > "$GSH_HOME/Makefile"

  # Forge the whole base rocket.
  make -C "$GSH_HOME" all >/dev/null 2>&1

  # Grade.
  gsh check
}

_mission_auto
