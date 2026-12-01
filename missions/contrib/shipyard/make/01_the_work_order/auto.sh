# Mission 01 -- The Work Order
#
# auto.sh: auto-completes the mission and then grades it. Sourced by
# "gsh auto". Mainly a development aid; not shipped in distribution archives.

_mission_auto() {
  # A correct single-rule Makefile for the fabricator. The recipe line is
  # emitted with a real TAB (printf '\t') so make accepts it.
  printf 'CombustionChamber: main.cxx CombustionChamber.cxx CombustionChamber.h\n\tg++ -std=c++17 -o CombustionChamber main.cxx CombustionChamber.cxx\n' > "$GSH_HOME/Makefile"

  # Build it.
  make -C "$GSH_HOME" >/dev/null 2>&1

  # Grade.
  gsh check
}

_mission_auto
