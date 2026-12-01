# Mission 01 -- The Work Order
#
# check.sh -- the grade. Sourced when the player runs "gsh check". It returns 0
# when the artifact was really built, and non-zero otherwise.

_mission_check() {
  local artifact="$GSH_HOME/CombustionChamber"

  # 1. Invoke the fabricator (make). It must complete.
  if ! make -C "$GSH_HOME" >/dev/null 2>&1
  then
    echo "The fabricator stopped without building anything (make failed)." >&2
    return 1
  fi

  # 2. The promised artifact must exist and be executable.
  if [ ! -x "$artifact" ]
  then
    echo "The fabricator produced no artifact: there is no 'CombustionChamber' here." >&2
    return 1
  fi

  # 3. The artifact must actually run and print something. A bare "touch
  #    CombustionChamber" would pass the first two tests but not this one.
  local output
  output="$("$artifact" 2>/dev/null)"
  if [ -z "$output" ]
  then
    echo "The artifact ran but produced no output." >&2
    return 1
  fi

  return 0
}

_mission_check
