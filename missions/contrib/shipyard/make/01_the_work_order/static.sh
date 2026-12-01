# Mission 01 -- The Work Order
#
# static.sh: seeds the static world structure. Sourced at GameShell init and on
# every (re-)start of this mission, so it must be idempotent.

_mission_static() {
  # For this first order the whole workshop floor is the student's bench.
  mkdir -p "$GSH_HOME"
}

_mission_static
