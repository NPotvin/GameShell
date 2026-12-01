# Mission 04 -- The Scrapping Rule
#
# static.sh: seeds the static world structure. Sourced at GameShell init and on
# every (re-)start of this mission, so it must be idempotent. The bench is the
# same workshop floor as Missions 01-03: the combustion chamber, the fuel tank
# and the burner compiled into the propeller. All dynamic content (the sources,
# the Makefile, the baseline build and the two stale "trap" files) is seeded by
# init.sh, which regenerates it on every restart -- that is what resets the
# student's edits back to the seed.

_mission_static() {
  mkdir -p "$GSH_HOME"
}

_mission_static
