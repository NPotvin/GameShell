# Mission 02 -- The Production Standard
#
# static.sh -- seeds the *static* structure of the mission. Sourced at GameShell
# init and on every (re-)start of this mission, so it must be idempotent: it only
# creates the working directory ($GSH_HOME). The dynamic content -- the ship's
# sources and the stub CMakeLists.txt -- is seeded/reset by init.sh.

_mission_static() {
  # The whole Fabrication Bay bench is the student's workspace.
  mkdir -p "$GSH_HOME"
}

_mission_static
