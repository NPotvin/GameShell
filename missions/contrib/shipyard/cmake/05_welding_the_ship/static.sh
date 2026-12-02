# Mission 05 -- Welding the Ship
#
# static.sh -- seeds the *static* structure of the mission. Sourced at GameShell
# init and on every (re-)start of this mission, so it must be idempotent: it only
# creates the working directory ($GSH_HOME). The dynamic content -- the decomposed
# ship and the blueprints -- is seeded/reset by init.sh.
#
# The whole Fabrication Bay bench is the student's workspace.
_mission_static() {
  mkdir -p "$GSH_HOME"
}

_mission_static
