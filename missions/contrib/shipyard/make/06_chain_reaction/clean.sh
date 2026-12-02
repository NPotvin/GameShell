# Mission 06 -- The Chain Reaction
#
# clean.sh -- remove the fabrication outputs. Sourced by the fabricator (gsh
# clean) and by the grader between runs. It must be re-runnable: it removes what
# is there without failing if it is already gone.

_mission_clean() {
  # The outputs are the compiled objects, their dependency ledgers, and the forged
  # ship. (Any grader baseline ledger too.)
  rm -f -- "$GSH_HOME"/*.o "$GSH_HOME"/*.d "$GSH_HOME/Propeller" "$GSH_HOME/.before_log"
}

_mission_clean
