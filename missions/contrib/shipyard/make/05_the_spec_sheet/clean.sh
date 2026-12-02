# Mission 05 -- The Spec Sheet
#
# clean.sh -- remove the fabrication outputs. Sourced by the fabricator (gsh
# clean) and by the grader between runs. It must be re-runnable: it removes what
# is there without failing if it is already gone.

_mission_clean() {
  # The outputs are the compiled objects and the forged ship.
  rm -f -- "$GSH_HOME"/*.o "$GSH_HOME/SpecSheet"
}

_mission_clean
