# Mission 06 -- The Chain Reaction
#
# static.sh: seeds the static world structure. Sourced at GameShell init and on
# every (re-)start of this mission, so it must be idempotent. It only creates the
# student's bench; the parts, the entry program, and the instruction sheet are the
# dynamic content that init.sh regenerates.

_mission_static() {
  # The fabrication floor is the student's bench.
  mkdir -p "$GSH_HOME"
}

_mission_static
