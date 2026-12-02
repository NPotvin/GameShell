# Mission 00 -- The Fabrication Rig
#
# static.sh -- seeds the *static* structure of the mission. Sourced at GameShell
# init and on every (re-)start of this mission, so it must be idempotent: it only
# creates the working directory ($GSH_HOME). The dynamic content -- the ship
# sources and the hand-written Makefile -- is seeded by init.sh on every restart.

_mission_static() {
  mkdir -p "$GSH_HOME"
}

_mission_static
