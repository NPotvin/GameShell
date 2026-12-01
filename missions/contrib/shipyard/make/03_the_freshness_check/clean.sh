# Mission 03 -- The Freshness Check
#
# clean.sh: wipes the dynamic content, restoring the bench to its pre-mission
# state. Sourced when the mission is left, and by the progression system between
# missions. Safe to run at any time -- it only removes the files this mission
# seeds. The paths are explicit and unique to this mission.

_mission_clean() {
  # Safety: never touch any file unless GSH_HOME is set and non-empty.
  [ -n "$GSH_HOME" ] || return 0

  rm -f -- \
    "$GSH_HOME/CombustionChamber.h" \
    "$GSH_HOME/CombustionChamber.cxx" \
    "$GSH_HOME/CombustionChamber_new.cxx" \
    "$GSH_HOME/FuelTank.h" \
    "$GSH_HOME/FuelTank.cxx" \
    "$GSH_HOME/Burner.h" \
    "$GSH_HOME/Burner.cxx" \
    "$GSH_HOME/Burner_new.cxx" \
    "$GSH_HOME/Propeller.cxx" \
    "$GSH_HOME/Makefile" \
    "$GSH_HOME/CombustionChamber.o" \
    "$GSH_HOME/FuelTank.o" \
    "$GSH_HOME/Burner.o" \
    "$GSH_HOME/Propeller"
}

_mission_clean
