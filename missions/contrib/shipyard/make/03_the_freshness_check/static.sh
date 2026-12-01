# Mission 03 -- The Freshness Check
#
# static.sh: seeds the static world structure. Sourced at GameShell init and on
# every (re-)start of this mission, so it must be idempotent. The bench is the
# same workshop floor as Missions 01 and 02. All dynamic content (the sources,
# the Makefile, the bench parts, the baseline build) is seeded by init.sh, which
# regenerates it on every restart -- that is what resets the student's edits back
# to the broken seed.

_mission_static() {
  mkdir -p "$GSH_HOME"
}

_mission_static
