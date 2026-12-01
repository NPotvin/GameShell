# Mission 02 -- The Many Work Orders
#
# static.sh: seeds the static world structure. Sourced at GameShell init and on
# every (re-)start of this mission, so it must be idempotent.

_mission_static() {
  # The whole workshop floor is the student's bench (same bench as Mission 01).
  mkdir -p "$GSH_HOME"
}

_mission_static
